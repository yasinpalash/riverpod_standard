import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/offline_banner.dart';
import 'package:neos_finance/l10n/app_localizations.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';
import 'package:neos_finance/shared/widgets/internet_status_banner.dart';

Future<void> pumpWith(WidgetTester tester, {required bool online}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectivityStatusProvider.overrideWith((ref) => Stream.value(online)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: const EdgeInsets.only(top: 24)),
              child: InternetStatusBanner(child: child!),
            ),
        home: Builder(
          builder:
              (context) =>
                  Text('top ${MediaQuery.paddingOf(context).top.toInt()}'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('online: no banner, screen keeps the status-bar inset', (
    tester,
  ) async {
    await pumpWith(tester, online: true);
    expect(find.byType(OfflineBanner), findsNothing);
    expect(find.text('top 24'), findsOneWidget);
  });

  testWidgets('offline: banner on top, the screen below loses the inset', (
    tester,
  ) async {
    await pumpWith(tester, online: false);
    expect(find.text("You're offline."), findsOneWidget);
    expect(find.text('Decisions need a connection.'), findsOneWidget);
    expect(find.text('top 0'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(OfflineBanner)).dy,
      lessThan(tester.getTopLeft(find.text('top 0')).dy),
    );
  });
}
