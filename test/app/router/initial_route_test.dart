import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/l10n/app_localizations_en.dart';
import 'package:riverpod_standard/l10n/l10n.dart';
import 'package:riverpod_standard/app/router/app_route.dart';

final _l10n = AppLocalizationsEn();

void main() {
  test('logged-in users go Home', () {
    expect(initialRouteFor(isLoggedIn: true), isA<HomeRoute>());
  });

  test('everyone else goes to Login', () {
    expect(initialRouteFor(isLoggedIn: false), isA<LoginRoute>());
  });

  testWidgets('unknown path shows the not-found screen', (tester) async {
    final router = AppRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          routerConfig: router.config(
            deepLinkBuilder: (_) => const DeepLink.path('/does-not-exist'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_l10n.pageNotFound), findsOneWidget);
  });
}
