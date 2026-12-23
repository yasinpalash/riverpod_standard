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

  testWidgets('tab change animates, then schedules no more frames', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await pump(tester, selected: 2);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    // Interrupted half-way: must retarget without errors.
    await pump(tester, selected: 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the orb lifts and tints only the active icon', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    final scheme = AppTheme.lightTheme.colorScheme;
    Color? tint(IconData i) =>
        IconTheme.of(tester.element(find.byIcon(i))).color;
    double y(IconData i) => tester.getCenter(find.byIcon(i)).dy;

    final rest = y(Icons.menu);
    expect(y(Icons.home_outlined), rest - AppBottomNav.lift);
    expect(tint(Icons.home_outlined), scheme.onPrimary);

    // Early in the change the orb is still away: the target must stay visible.
    await pump(tester, selected: 2);
    await tester.pump(const Duration(milliseconds: 16));
    expect(tint(Icons.menu), isNot(scheme.onPrimary));

    await tester.pumpAndSettle();
    expect(y(Icons.menu), rest - AppBottomNav.lift);
    expect(y(Icons.home_outlined), rest);
    expect(tint(Icons.menu), scheme.onPrimary);
    expect(tint(Icons.home_outlined), isNot(scheme.onPrimary));
  });

  testWidgets('reduced motion: the icon does not bounce', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester);
    await pump(tester, selected: 2);
    await tester.pump(const Duration(milliseconds: 60));
    final scale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.byIcon(Icons.menu),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(scale.scale.value, 1);
  });
}
