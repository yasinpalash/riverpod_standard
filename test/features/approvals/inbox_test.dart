import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/errors/failure_code.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/core/utils/responsive/responsive.dart';
import 'package:neos_finance/core/widgets/doc_card.dart';
import 'package:neos_finance/features/approvals/data/datasources/inbox_datasource.dart';
import 'package:neos_finance/features/approvals/data/repositories/inbox_repository_impl.dart';
import 'package:neos_finance/features/approvals/di/approvals_di.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';
import 'package:neos_finance/features/approvals/domain/usecases/get_inbox.dart';
import 'package:neos_finance/features/approvals/presentation/providers/inbox_provider.dart';
import 'package:neos_finance/features/approvals/presentation/screens/inbox_screen.dart';
import 'package:neos_finance/features/home/data/datasources/home_overview_datasource.dart';
import 'package:neos_finance/l10n/app_localizations.dart';

final _now = DateTime(2026, 12, 17, 9, 14);

class _Source implements InboxDatasource {
  _Source(this.inbox);

  Inbox inbox;
  Object? error;

  @override
  Future<Inbox> fetchInbox() async {
    if (error != null) throw error!;
    return inbox;
  }
}

void main() {
  late Inbox demo;

  setUpAll(() async {
    demo = await InboxDemoDatasource(clock: () => _now).fetchInbox();
  });

  List<String> numbers(InboxQuery q) =>
      demo.apply(q).map((i) => i.documentNo).toList();

  group('domain + data', () {
    test('use case returns the inbox', () async {
      final get = GetInbox(
        InboxRepositoryImpl(InboxDemoDatasource(clock: () => _now)),
      );
      final result = await get(const NoParams());
      expect(result.fold((_) => null, (i) => i), demo);
    });

    test('demo counts agree with the Home demo', () async {
      final home =
          await HomeOverviewDemoDatasource(clock: () => _now).fetchOverview();
      final counts = demo.countsByType(const InboxQuery());
      for (final t in home.pendingByType) {
        expect(counts[t.code] ?? 0, t.count, reason: t.code);
      }
      final oldest = demo.apply(const InboxQuery()).first;
      expect(oldest.documentNo, home.oldestPending!.documentNo);
      expect(oldest.ageDays(_now), home.oldestPending!.ageDays);
    });

    test('sorts oldest, newest and highest amount (no amount last)', () {
      expect(numbers(const InboxQuery()).first, 'BR-2026-00921');
      expect(
        numbers(const InboxQuery(sort: InboxSort.newest)).last,
        'BR-2026-00921',
      );
      final byAmount = numbers(const InboxQuery(sort: InboxSort.highestAmount));
      expect(byAmount.first, 'BR-2026-00934');
      expect(byAmount.last, 'ST-2026-00207');
    });

    test('filters by type, unit and an inclusive date range', () {
      expect(numbers(const InboxQuery(types: {'BILL', 'PR'})), hasLength(8));
      expect(
        numbers(const InboxQuery(operatingUnit: 'Gulshan Outlet')),
        unorderedEquals(['BR-2026-00927', 'PR-2026-00415']),
      );
      final day = DateTime(2026, 12, 14);
      expect(numbers(InboxQuery(from: day, to: day)), ['PR-2026-00412']);
    });

    test('type counts ignore the type selection but not the unit', () {
      final counts = demo.countsByType(
        const InboxQuery(types: {'PO'}, operatingUnit: 'Gulshan Outlet'),
      );
      expect(counts, {'BILL': 1, 'PR': 1});
    });

    test('copyWith can clear nullable fields', () {
      final q = InboxQuery(operatingUnit: 'x', from: _now, to: _now);
      expect(
        q
            .copyWith(
              operatingUnit: () => null,
              from: () => null,
              to: () => null,
            )
            .isDefault,
        isTrue,
      );
    });
  });

  group('screens', () {
    late _Source source;
    setUp(() => source = _Source(demo));

    Future<ProviderContainer> pump(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      double scale = 1,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [inboxDatasourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            builder: (_, child) => ResponsiveTextScope(child: child!),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const InboxScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('P01 shows the handoff content', (tester) async {
      await pump(tester);
      expect(find.text('Inbox 12', findRichText: true), findsOneWidget);
      for (final chip in ['All 12', 'Bills 5', 'Requisitions 3', 'POs 2']) {
        expect(find.text(chip), findsOneWidget, reason: chip);
      }
      expect(find.text('Suppliers 0'), findsNothing);
      expect(find.text('Oldest first · All operating units'), findsOneWidget);
      expect(find.textContaining('Updated 9:14'), findsOneWidget);
      expect(find.text('BILL · 4 days'), findsOneWidget);
      expect(find.text('L2 of 3'), findsWidgets);
      expect(find.text('BDT 3,46,200.00'), findsOneWidget);
      expect(find.text('Nusrat K. · submitted 13 Dec'), findsOneWidget);
    });

    testWidgets('a type chip filters the list, All restores it', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.ensureVisible(find.text('POs 2'));
      await tester.tap(find.text('POs 2'));
      await tester.pumpAndSettle();
      expect(find.byType(DocCard), findsNWidgets(2));
      expect(find.byTooltip('Filter, on'), findsOneWidget);
      await tester.ensureVisible(find.text('All 12'));
      await tester.tap(find.text('All 12'));
      await tester.pumpAndSettle();
      expect(container.read(inboxQueryProvider).isDefault, isTrue);
    });

    testWidgets('P02 counts live, applies on Show, Reset clears', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.tap(find.byTooltip('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Show 12 documents'), findsOneWidget);
      // The label must be readable: theme font and ink, not the chip default.
      final chip = tester.widget<RichText>(
        find
            .descendant(
              of: find.widgetWithText(FilterChip, 'Bills'),
              matching: find.byType(RichText),
            )
            .last,
      );
      expect(chip.text.style!.fontFamily, 'Nunito');
      expect(
        chip.text.style!.color!.toARGB32(),
        AppTheme.lightTheme.colorScheme.onSurface.toARGB32(),
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Bills'));
      await tester.tap(find.widgetWithText(FilterChip, 'Requisitions'));
      await tester.pumpAndSettle();
      expect(container.read(inboxQueryProvider).isDefault, isTrue);
      await tester.tap(find.text('Show 8 documents'));
      await tester.pumpAndSettle();
      expect(container.read(inboxQueryProvider).types, {'BILL', 'PR'});

      await tester.tap(find.byTooltip('Filter, on'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show 12 documents'));
      await tester.pumpAndSettle();
      expect(container.read(inboxQueryProvider).isDefault, isTrue);
    });

    testWidgets('P02 picks a unit and a from date', (tester) async {
      final container = await pump(tester);
      await tester.tap(find.byTooltip('Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All operating units').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Head Office').last);
      await tester.pumpAndSettle();
      expect(find.text('Show 3 documents'), findsOneWidget);
      await tester.tap(find.text('Any date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('17'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('17 Dec 2026'), findsOneWidget);
      await tester.tap(find.text('Show 1 document'));
      await tester.pumpAndSettle();
      final q = container.read(inboxQueryProvider);
      expect(q.operatingUnit, 'Head Office');
      expect(q.from, DateTime(2026, 12, 17));
      expect(find.byType(DocCard), findsOneWidget);
    });

    testWidgets('no match offers a reset; an empty inbox says so', (
      tester,
    ) async {
      final container = await pump(tester);
      container.read(inboxQueryProvider.notifier).showType('SUPPLIER');
      await tester.pumpAndSettle();
      expect(find.text('No documents match'), findsOneWidget);
      await tester.tap(find.text('Reset filter'));
      await tester.pumpAndSettle();
      expect(find.byType(DocCard), findsWidgets);

      source.inbox = Inbox(types: demo.types, items: const [], fetchedAt: _now);
      container.invalidate(inboxProvider);
      await tester.pumpAndSettle();
      expect(find.text('Nothing waiting for you.'), findsOneWidget);
    });

    testWidgets('first load failure retries', (tester) async {
      source.error = const Failure(code: FailureCode.server);
      await pump(tester);
      expect(find.text('Something went wrong'), findsOneWidget);
      source.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(DocCard), findsWidgets);
    });

    testWidgets('a failed refresh keeps the list and says why', (tester) async {
      await pump(tester);
      source.error = const Failure(code: FailureCode.server);
      await tester.fling(find.byType(DocCard).first, const Offset(0, 400), 900);
      await tester.pumpAndSettle();
      expect(find.byType(DocCard), findsWidgets);
      expect(
        find.text('Server error. Please try again later.'),
        findsOneWidget,
      );
    });

    for (final size in const [
      Size(320, 568),
      Size(844, 390),
      Size(834, 1194),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('no overflow @ ${size.width}x${size.height} x$scale', (
          tester,
        ) async {
          await pump(tester, size: size, scale: scale);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byTooltip('Filter'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
