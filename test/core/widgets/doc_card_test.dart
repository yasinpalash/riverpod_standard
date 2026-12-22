import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/doc_card.dart';
import 'package:neos_finance/core/widgets/status_badge.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget card) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(alignment: Alignment.topCenter, child: card),
          ),
        ),
      ),
    );
  }

  const inbox = DocCard(
    overline: 'BILL · 4 days',
    docNo: 'BR-2026-00921',
    amount: 'BDT 3,46,200.00',
    subtitle: 'Nusrat K. · submitted 13 Dec',
    badge: StatusBadge(
      label: 'L2 of 3',
      tone: StatusTone.warning,
      size: StatusBadgeSize.small,
    ),
  );

  testWidgets('P01 card is 92 high, like the handoff', (tester) async {
    await pump(tester, inbox);
    expect(tester.getSize(find.byType(DocCard)), const Size(358, 92));
    expect(find.text('BR-2026-00921'), findsOneWidget);
    expect(find.text('BDT 3,46,200.00'), findsOneWidget);
  });

  testWidgets('tap fires and the card shrinks while pressed', (tester) async {
    var taps = 0;
    await pump(tester, DocCard(docNo: 'PR-2026-00412', onTap: () => taps++));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DocCard)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      lessThan(1),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('long text ellipsizes instead of overflowing', (tester) async {
    await pump(
      tester,
      const DocCard(
        overline: 'STOCK TRANSFER · 1 day',
        docNo: 'ST-2026-00207',
        trailing: '14 lines',
        subtitle:
            'Sajib R. · Dhaka Warehouse → Gulshan Outlet and a very long tail',
        footnote: 'Raised by Imran H. · 2 h ago',
        badge: StatusBadge(
          label: 'L1 of 1',
          tone: StatusTone.warning,
          size: StatusBadgeSize.small,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('entrance: first cards fade in, 7th appears at once', (
    tester,
  ) async {
    await pump(
      tester,
      const Column(
        children: [
          DocCard(docNo: 'A', entranceIndex: 0),
          DocCard(docNo: 'G', entranceIndex: 6),
        ],
      ),
    );
    expect(find.byType(FadeTransition), findsWidgets);
    final fades =
        tester
            .widgetList<FadeTransition>(
              find.ancestor(
                of: find.text('A'),
                matching: find.byType(FadeTransition),
              ),
            )
            .toList();
    expect(fades.any((f) => f.opacity.value < 1), isTrue);
    await tester.pumpAndSettle();
    expect(fades.every((f) => f.opacity.value == 1), isTrue);
  });
}
