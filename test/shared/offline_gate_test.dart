import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/app_button.dart';
import 'package:neos_finance/core/widgets/offline_view.dart';
import 'package:neos_finance/l10n/app_localizations.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';
import 'package:neos_finance/shared/widgets/offline_gate.dart';

import '../support/fakes.dart';

Future<FakeConnectivity> pumpGate(
  WidgetTester tester, {
  required bool online,
  bool cached = false,
  VoidCallback? onViewCached,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fake = FakeConnectivity(online: online);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [connectivityServiceProvider.overrideWithValue(fake)],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OfflineGate(
            hasCachedData: cached,
            onViewCached: onViewCached,
            child: const Text('content'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  testWidgets('online: shows the screen', (tester) async {
    await pumpGate(tester, online: true);
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(OfflineView), findsNothing);
  });

  testWidgets('offline with cache: screen stays (banner handles it)', (
    tester,
  ) async {
    await pumpGate(tester, online: false, cached: true);
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('offline, nothing cached: X01 with both actions', (tester) async {
    var cachedTaps = 0;
    final fake = await pumpGate(
      tester,
      online: false,
      onViewCached: () => cachedTaps++,
    );
    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Nothing is sent while you are offline.'), findsOneWidget);
    expect(tester.getSize(find.byType(AppButton)).height, 52);

    await tester.tap(find.text('View cached inbox (read-only)'));
    expect(cachedTaps, 1);

    fake.online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(fake.checks, greaterThanOrEqualTo(1));
    expect(find.text('content'), findsOneWidget, reason: 'back online');
  });

  testWidgets('no cache handler: the second button is hidden', (tester) async {
    await pumpGate(tester, online: false);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
