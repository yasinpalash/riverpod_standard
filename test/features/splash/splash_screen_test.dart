import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/config/app_config.dart';
import 'package:neos_finance/config/app_config_provider.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/app_logo.dart';
import 'package:neos_finance/features/splash/presentation/screens/splash_screen.dart';
import 'package:neos_finance/l10n/app_localizations.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

Future<void> pumpSplash(WidgetTester tester, {bool reduceMotion = false}) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(devConfig),
        appVersionProvider.overrideWith((ref) async => '1.2.3'),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: reduceMotion,
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SplashScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('A00: logo, app name, tagline and versioned footer', (
    tester,
  ) async {
    await pumpSplash(tester);
    await tester.pump();
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text(devConfig.appName), findsOneWidget);
    expect(find.text('Approvals on the go'), findsOneWidget);
    expect(find.text('Neoscoder · v1.2.3'), findsOneWidget);
    // The dots loop; nothing else is pending.
    await tester.pump(const Duration(seconds: 2));
    expect(find.bySemanticsLabel('Loading...'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('logo rises from the native splash centre to 35 %', (
    tester,
  ) async {
    await pumpSplash(tester);
    final logo = find.byType(AppLogo);
    expect(tester.getTopLeft(logo).dy, (844 - 96) / 2);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(logo).dy, closeTo(844 * 0.35, 0.5));
  });

  testWidgets('reduced motion: logo already in place', (tester) async {
    await pumpSplash(tester, reduceMotion: true);
    await tester.pump();
    expect(
      tester.getTopLeft(find.byType(AppLogo)).dy,
      closeTo(844 * 0.35, 0.5),
    );
  });

  testWidgets('dots stay still with reduced motion', (tester) async {
    await pumpSplash(tester, reduceMotion: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
