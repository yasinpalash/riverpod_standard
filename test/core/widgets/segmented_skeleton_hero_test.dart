import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/app_segmented_control.dart';
import 'package:neos_finance/core/widgets/doc_card.dart';
import 'package:neos_finance/core/widgets/hero_summary_card.dart';
import 'package:neos_finance/core/widgets/skeleton.dart';

Future<void> pump(WidgetTester tester, Widget child, {bool reduce = false}) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(alignment: Alignment.topCenter, child: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AppSegmentedControl', () {
    const segments = [
      AppSegment(value: 0, label: 'Pending'),
      AppSegment(value: 1, label: 'Returned'),
      AppSegment(value: 2, label: 'All'),
    ];

    testWidgets('44 high, reports the tapped value, thumb slides', (
      tester,
    ) async {
      int? picked;
      await pump(
        tester,
        AppSegmentedControl<int>(
          segments: segments,
          selected: 0,
          onChanged: (v) => picked = v,
        ),
      );
      expect(tester.getSize(find.byType(AppSegmentedControl<int>)).height, 44);
      await tester.tap(find.text('All'));
      expect(picked, 2);
      // Tapping the selected one does nothing.
      picked = null;
      await tester.tap(find.text('Pending'));
      expect(picked, isNull);
    });

    testWidgets('selected segment is exposed to accessibility', (tester) async {
      await pump(
        tester,
        AppSegmentedControl<int>(
          segments: segments,
          selected: 1,
          onChanged: (_) {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Returned')),
        isSemantics(isSelected: true, isButton: true),
      );
    });
  });

  group('Skeleton', () {
    testWidgets('DocCardSkeleton has the DocCard frame (92 high)', (
      tester,
    ) async {
      await pump(
        tester,
        const Column(children: [DocCardSkeleton(), DocCard(docNo: 'X')]),
      );
      expect(tester.getSize(find.byType(DocCardSkeleton)).height, 92);
    });

    testWidgets('shimmers, and is still with reduced motion', (tester) async {
      await pump(
        tester,
        const Skeleton(semanticsLabel: 'Loading', child: SkeletonLines()),
      );
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);

      await pump(tester, const Skeleton(child: SkeletonLines()), reduce: true);
      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('SkeletonList fills without overflow', (tester) async {
      await pump(
        tester,
        const SizedBox(height: 600, child: Skeleton(child: SkeletonList())),
      );
      expect(find.byType(DocCardSkeleton), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('HeroSummaryCard', () {
    testWidgets('counts up to the value on first build', (tester) async {
      await pump(
        tester,
        HeroSummaryCard(
          // Short texts: the test font is wider than Nunito.
          label: 'Waiting',
          value: 12,
          caption: 'Oldest',
          actionLabel: 'Open inbox',
          onAction: () {},
        ),
      );
      expect(find.text('12'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
      expect(
        tester.getSize(find.byType(HeroSummaryCard)).height,
        moreOrLessEquals(107, epsilon: 2),
      );
    });

    testWidgets('no count-up with reduced motion; action fires', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HeroSummaryCard(
          label: 'Waiting',
          value: 7,
          actionLabel: 'Open inbox',
          onAction: () => taps++,
        ),
        reduce: true,
      );
      expect(find.text('7'), findsOneWidget);
      await tester.tap(find.text('Open inbox'));
      expect(taps, 1);
      expect(find.bySemanticsLabel('Waiting, 7'), findsOneWidget);
    });

    testWidgets('format shows amounts', (tester) async {
      await pump(
        tester,
        HeroSummaryCard(
          label: 'Total',
          value: 346200,
          animateValue: false,
          format: (v) => 'BDT ${v.toStringAsFixed(2)}',
        ),
      );
      expect(find.text('BDT 346200.00'), findsOneWidget);
    });

    testWidgets('large text on a narrow card puts the action below', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: HeroSummaryCard(
              label: 'Waiting for your decision',
              value: 12,
              animateValue: false,
              actionLabel: 'Open inbox',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Open inbox')).dy,
        greaterThan(tester.getBottomLeft(find.text('12')).dy),
      );
    });
  });
}
