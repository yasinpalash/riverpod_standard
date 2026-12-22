import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/app/router/app_router.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';
import 'package:riverpod_standard/l10n/app_localizations_en.dart';
import 'package:riverpod_standard/l10n/l10n.dart';

/// Session starts in a state the test chooses (no storage involved).
class _FakeSession extends SessionStatusNotifier {
  _FakeSession(this.initial);
  final SessionStatus initial;

  @override
  SessionStatus build() => initial;
}

/// Plain stub pages: these tests check where the guard sends the user, not
/// what the real screens look like.
final _stubRoutes = <RouteBase>[
  for (final path in [
    RouteConstants.splash,
    RouteConstants.login,
    RouteConstants.home,
  ])
    GoRoute(path: path, builder: (_, _) => const SizedBox()),
];

void main() {
  late ProviderContainer container;
  late GoRouter router;

  String location() => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> start(WidgetTester tester, SessionStatus status) async {
    container = ProviderContainer(
      overrides: [
        sessionStatusProvider.overrideWith(() => _FakeSession(status)),
        appRoutesProvider.overrideWithValue(_stubRoutes),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> goTo(WidgetTester tester, String path) async {
    router.go(path);
    await tester.pumpAndSettle();
  }

  testWidgets('starts on splash while the session is unknown', (t) async {
    await start(t, SessionStatus.unknown);
    expect(location(), RouteConstants.splash);
  });

  testWidgets('a deep link is held on splash while the session is unknown', (
    t,
  ) async {
    await start(t, SessionStatus.unknown);
    await goTo(t, RouteConstants.home);
    expect(location(), RouteConstants.splash);
  });

  testWidgets('signed-out users cannot open home by deep link', (t) async {
    await start(t, SessionStatus.unauthenticated);
    await goTo(t, RouteConstants.home);
    expect(location(), RouteConstants.login);
  });

  testWidgets('signed-in users skip splash and login', (t) async {
    await start(t, SessionStatus.authenticated);
    expect(location(), RouteConstants.home);
    await goTo(t, RouteConstants.login);
    expect(location(), RouteConstants.home);
  });

  testWidgets('login success moves the user to home by itself', (t) async {
    await start(t, SessionStatus.unauthenticated);
    expect(location(), RouteConstants.login);
    container.read(sessionStatusProvider.notifier).signedIn();
    await t.pumpAndSettle();
    expect(location(), RouteConstants.home);
  });

  testWidgets('logout or an expired token moves the user to login by itself', (
    t,
  ) async {
    await start(t, SessionStatus.authenticated);
    container.read(sessionStatusProvider.notifier).signedOut();
    await t.pumpAndSettle();
    expect(location(), RouteConstants.login);
  });

  testWidgets('an unknown path shows the not-found screen', (tester) async {
    final router = createAppRouter(initialLocation: '/does-not-exist');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().pageNotFound), findsOneWidget);
  });
}
