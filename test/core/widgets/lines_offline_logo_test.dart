import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/app_logo.dart';
import 'package:neos_finance/core/widgets/line_list.dart';
import 'package:neos_finance/core/widgets/offline_banner.dart';

Future<void> pump(WidgetTester tester, Widget child) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

List<LineItem> items(int n) => [
  for (var i = 1; i <= n; i++)
    LineItem(
      title: 'Item $i',
      subtitle: 'ITM-0000$i',
      trailing: '$i PCS',
      trailingSubtitle: '$i,000.00',
    ),
];

void main() {
  group('LineList', () {
    testWidgets('row is 56 high with dividers between rows', (tester) async {
      await pump(tester, LineList(lines: items(2)));
      final row = find.ancestor(
        of: find.text('Item 1'),
        matching: find.byType(MergeSemantics),
      );
      expect(tester.getSize(row).height, closeTo(56, 1));
      expect(find.byType(Divider), findsOneWidget);
      expect(find.text('2,000.00'), findsOneWidget);
    });

    testWidgets('collapses after N and expands on "Show more"', (tester) async {
      await pump(
        tester,
        LineList(
          lines: items(5),
          collapseAfter: 3,
          showMoreLabel: (n) => 'Show $n more items',
        ),
      );
      expect(find.text('Item 4'), findsNothing);
      await tester.tap(find.text('Show 2 more items'));
      await tester.pumpAndSettle();
      expect(find.text('Item 5'), findsOneWidget);
      expect(find.text('Show 2 more items'), findsNothing);
    });

    testWidgets('no link when the list fits', (tester) async {
      await pump(
        tester,
        LineList(
          lines: items(3),
          collapseAfter: 3,
          showMoreLabel: (n) => 'Show $n more',
        ),
      );
      expect(find.textContaining('Show'), findsNothing);
    });
  });

  testWidgets('OfflineBanner is an amber live region', (tester) async {
    await pump(
      tester,
      const OfflineBanner(
        title: "You're offline.",
        message: 'Decisions need a connection.',
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(OfflineBanner),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, const Color(0xFFFFFBEB));
    expect(
      tester.getSemantics(find.byType(OfflineBanner)),
      isSemantics(isLiveRegion: true),
    );
  });

  testWidgets('AppLogo paints every tile shape and hides from a11y', (
    tester,
  ) async {
    await pump(
      tester,
      const Column(
        children: [
          AppLogo(),
          AppLogo(size: 48, tile: AppLogoTile.circle),
          AppLogo(size: 48, tile: AppLogoTile.square),
          AppLogo(size: 48, tile: AppLogoTile.none, semanticsLabel: 'Logo'),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AppLogo).first), const Size(96, 96));
    expect(find.bySemanticsLabel('Logo'), findsOneWidget);
  });
}
