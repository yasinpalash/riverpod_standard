import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/widgets/approval_timeline.dart';
import 'package:neos_finance/core/widgets/key_value_list.dart';
import 'package:neos_finance/core/widgets/search_field.dart';
import 'package:neos_finance/core/widgets/section_card.dart';

Future<void> pump(WidgetTester tester, Widget child) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  final scheme = AppTheme.lightTheme.colorScheme;

  group('KeyValueList', () {
    testWidgets('rows are 26 high; links are primary and tappable', (
      tester,
    ) async {
      var called = 0;
      await pump(
        tester,
        SectionCard(
          title: 'Contact',
          footnote: 'Edit appears only with the supplier manage permission.',
          child: KeyValueList(
            entries: [
              const KeyValue('Person', 'Rahim'),
              KeyValue('Phone', '01XXX', onTap: () => called++),
            ],
          ),
        ),
      );
      expect(find.text('CONTACT'), findsOneWidget);
      final row = find.ancestor(
        of: find.text('Person'),
        matching: find.byType(Padding),
      );
      expect(tester.getSize(row.first).height, 26);
      expect(
        tester.widget<Text>(find.text('01XXX')).style!.color,
        scheme.primary,
      );
      await tester.tap(find.text('01XXX'));
      expect(called, 1);
      expect(
        find.bySemanticsLabel(RegExp('Phone.*01XXX', dotAll: true)),
        findsOneWidget,
      );
    });

    testWidgets('long values wrap instead of overflowing', (tester) async {
      await pump(
        tester,
        const KeyValueList(
          entries: [
            KeyValue(
              'Address',
              'House 12, Road 5, Block C, Banani, Dhaka 1213',
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ApprovalTimeline', () {
    const entries = [
      TimelineEntry(
        state: TimelineState.submitted,
        title: 'Submitted',
        subtitle: 'Nusrat K. · 10 Dec, 11:02',
        channel: 'WEB',
      ),
      TimelineEntry(
        state: TimelineState.returned,
        title: 'Returned at level 1',
        subtitle: 'Muntasir A. · 11 Dec, 09:40',
        channel: 'MOBILE',
        remark: "Attach the supplier's challan for GRN-00715.",
      ),
      TimelineEntry(
        state: TimelineState.waiting,
        title: 'Level 2 · Finance manager',
        subtitle: 'Waiting for you · since 14 Dec',
      ),
      TimelineEntry(
        state: TimelineState.notStarted,
        title: 'Level 3 · CFO',
        subtitle: 'Not started',
      ),
    ];

    testWidgets('draws every step; the last has no line', (tester) async {
      await pump(tester, const ApprovalTimeline(entries: entries));
      expect(find.text('Returned at level 1'), findsOneWidget);
      expect(
        find.text('"Attach the supplier\'s challan for GRN-00715."'),
        findsOneWidget,
      );
      expect(find.text('MOBILE'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // 3 connecting lines for 4 steps.
      final lines = find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.maxWidth == 2,
      );
      expect(lines, findsNWidgets(3));
    });

    testWidgets('waiting subtitle is amber; each step reads as one', (
      tester,
    ) async {
      await pump(tester, const ApprovalTimeline(entries: entries));
      expect(
        tester
            .widget<Text>(find.text('Waiting for you · since 14 Dec'))
            .style!
            .color,
        const Color(0xFFB45309),
      );
      expect(
        find.bySemanticsLabel(
          RegExp('Level 3 · CFO.*Not started', dotAll: true),
        ),
        findsOneWidget,
      );
    });
  });

  group('SearchField', () {
    testWidgets('debounces typing, clears, submits at once', (tester) async {
      final changes = <String>[];
      String? submitted;
      await pump(
        tester,
        SearchField(
          hintText: 'Search',
          trailingText: '0.4 s',
          onChanged: changes.add,
          onSubmitted: (v) => submitted = v,
        ),
      );
      expect(find.text('0.4 s'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ton');
      await tester.enterText(find.byType(TextField), 'toner');
      expect(changes, isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      expect(changes, ['toner']);

      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(changes.last, '');
      expect(find.byType(IconButton), findsNothing);

      await tester.enterText(find.byType(TextField), 'paper');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'paper');
      await tester.pump(const Duration(milliseconds: 300));
      expect(changes.last, '', reason: 'submit cancels the pending change');
    });
  });
}
