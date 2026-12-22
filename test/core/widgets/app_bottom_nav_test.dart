import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/adaptive_destination.dart';
import 'package:neos_finance/core/widgets/app_bottom_nav.dart';

void main() {
  const tabs = [
    AdaptiveDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
    AdaptiveDestination(
      icon: Icon(Icons.inbox_outlined),
      label: 'Inbox',
      badgeCount: 120,
    ),
    AdaptiveDestination(icon: Icon(Icons.menu), label: 'More'),
  ];

  Future<void> pump(
    WidgetTester tester, {
    int selected = 0,
    ValueChanged<int>? onSelected,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(
            destinations: tabs,
            selectedIndex: selected,
            onSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('reports the tapped tab', (tester) async {
    var picked = -1;
    await pump(tester, onSelected: (i) => picked = i);
    await tester.tap(find.text('More'));
    expect(picked, 2);
  });

  testWidgets('active tab is primary, others are muted', (tester) async {
    await pump(tester, selected: 1);
    final scheme = AppTheme.lightTheme.colorScheme;
    Color? labelColor(String t) =>
        tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text(t),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style
            .color;
    expect(labelColor('Inbox'), scheme.primary);
    expect(labelColor('Home'), isNot(scheme.primary));
  });

  testWidgets('badge caps at 99+ and every tab is at least 44 high', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('99+'), findsOneWidget);
    for (final t in tabs) {
      final box = find.ancestor(
        of: find.text(t.label),
        matching: find.byType(InkResponse),
      );
      expect(tester.getSize(box.first).height, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('selected tab is exposed to accessibility', (tester) async {
    await pump(tester, selected: 2);
    expect(
      tester.getSemantics(find.bySemanticsLabel('More')),
      isSemantics(isButton: true, isSelected: true, hasSelectedState: true),
    );
  });
}
