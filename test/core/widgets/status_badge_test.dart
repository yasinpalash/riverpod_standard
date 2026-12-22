import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/status_badge.dart';

void main() {
  final t = AppTheme.lightTheme;
  final c = t.extension<AppColorsExtension>()!;

  Future<void> pump(WidgetTester tester, Widget badge) => tester.pumpWidget(
    MaterialApp(theme: t, home: Scaffold(body: Center(child: badge))),
  );

  // Colors straight from the handoff's status-badge board.
  const board = {
    'DRAFT': (0xFFEEF2F7, 0xFF3A4558),
    'PENDING': (0xFFFEF5E1, 0xFFB45309),
    'PENDING APPROVAL': (0xFFFEF5E1, 0xFFB45309),
    'RETURNED': (0xFFF1EBFE, 0xFF6D28D9),
    'APPROVED': (0xFFDCFCE7, 0xFF15803D),
    'POSTED': (0xFFDCFCE7, 0xFF15803D),
    'RECEIVED': (0xFFDCFCE7, 0xFF15803D),
    'PAID': (0xFFDCFCE7, 0xFF15803D),
    'PARTIALLY RECEIVED': (0xFFEFF6FF, 0xFF1D4ED8),
    'IN TRANSIT': (0xFFEFF6FF, 0xFF1D4ED8),
    'CONFIRMED': (0xFFEFF6FF, 0xFF1D4ED8),
    'REJECTED': (0xFFFFECEF, 0xFFBE123C),
    'BLACKLISTED': (0xFFFFECEF, 0xFFBE123C),
    'CANCELLED': (0xFFE2E8F0, 0xFF3A4558),
    'CLOSED': (0xFFE2E8F0, 0xFF3A4558),
    'REVERSED': (0xFFE2E8F0, 0xFF3A4558),
  };

  test('every board status maps to the board colors', () {
    expect(StatusBadge.knownStatuses.keys.toSet(), board.keys.toSet());
    for (final e in board.entries) {
      final (bg, fg) = StatusBadge.colorsOf(
        StatusBadge.toneOf(e.key),
        t.colorScheme,
        c,
      );
      expect(bg, Color(e.value.$1), reason: '${e.key} background');
      expect(fg, Color(e.value.$2), reason: '${e.key} text');
    }
  });

  test('backend spellings are normalised; unknown is grey', () {
    expect(StatusBadge.toneOf('pending_approval'), StatusTone.warning);
    expect(StatusBadge.toneOf('In-Transit'), StatusTone.info);
    expect(StatusBadge.toneOf('SOMETHING_NEW'), StatusTone.ended);
    final b = StatusBadge.fromStatus('partially_received');
    expect(b.label, 'PARTIALLY RECEIVED');
    expect(b.tone, StatusTone.info);
  });

  testWidgets('regular is 24 high, small is 20 high, radius 6', (tester) async {
    await pump(tester, StatusBadge.fromStatus('APPROVED'));
    expect(tester.getSize(find.byType(StatusBadge)).height, 24);
    final box =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(StatusBadge),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(box.borderRadius, BorderRadius.circular(6));

    await pump(
      tester,
      const StatusBadge(
        label: 'L2 of 3',
        tone: StatusTone.warning,
        size: StatusBadgeSize.small,
      ),
    );
    expect(tester.getSize(find.byType(StatusBadge)).height, 20);
  });

  testWidgets('screen readers hear the status word', (tester) async {
    await pump(tester, StatusBadge.fromStatus('REJECTED'));
    expect(find.bySemanticsLabel('REJECTED'), findsOneWidget);
  });
}
