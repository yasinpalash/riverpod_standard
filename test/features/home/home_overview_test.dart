import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/errors/failure_code.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/approvals/presentation/providers/inbox_provider.dart';
import 'package:neos_finance/features/home/data/datasources/home_overview_datasource.dart';
import 'package:neos_finance/features/home/data/repositories/home_overview_repository_impl.dart';
import 'package:neos_finance/features/home/di/home_di.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';
import 'package:neos_finance/features/home/domain/usecases/get_home_overview.dart';
import 'package:neos_finance/features/home/presentation/providers/home_tab_provider.dart';
import 'package:neos_finance/features/home/presentation/screens/home_overview_screen.dart';
import 'package:neos_finance/l10n/app_localizations.dart';

final _now = DateTime(2026, 12, 23, 12);

class _Source implements HomeOverviewDatasource {
  _Source(this.overview);

  HomeOverview? overview;
  Object? error;

  @override
  Future<HomeOverview> fetchOverview() async {
    if (error != null) throw error!;
    return overview!;
  }
}

class _Throwing implements HomeOverviewDatasource {
  @override
  Future<HomeOverview> fetchOverview() async =>
      throw const Failure(code: FailureCode.server);
}

void main() {
  late HomeOverview demo;

  setUpAll(() async {
    demo = await HomeOverviewDemoDatasource(clock: () => _now).fetchOverview();
  });

  group('domain + data', () {
    test('pendingTotal sums every type', () {
      expect(demo.pendingTotal, 12);
    });

    test('use case returns the overview', () async {
      final get = GetHomeOverview(
        HomeOverviewRepositoryImpl(
          HomeOverviewDemoDatasource(clock: () => _now),
        ),
      );
      final result = await get(const NoParams());
      expect(result.fold((_) => null, (o) => o), demo);
    });

    test('repository turns a thrown error into a Failure', () async {
      final result =
          await HomeOverviewRepositoryImpl(_Throwing()).fetchOverview();
      expect(result, isA<Left<Failure, HomeOverview>>());
    });
  });

  group('H01 screen', () {
    late _Source source;

    Future<ProviderContainer> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [homeOverviewDatasourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      // Keeps the auto-disposed tab state alive between taps.
      container.listen(homeTabProvider, (_, _) {});
      container.listen(inboxQueryProvider, (_, _) {});
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeOverviewScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    setUp(() => source = _Source(demo));

    testWidgets('shows the handoff content', (tester) async {
      await pump(tester);
      expect(find.text('Neos Trading Ltd.'), findsOneWidget);
      expect(find.text('All operating units'), findsOneWidget);
      expect(find.text('Waiting for your decision'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Oldest: 4 days · BR-2026-00921'), findsOneWidget);
      expect(find.text('Purchase orders'), findsOneWidget);
      expect(find.text('Returned to you'), findsOneWidget);
      expect(
        find.text('PR-2026-00409 and 1 more need changes'),
        findsOneWidget,
      );
      expect(find.text('BR-2026-00932'), findsOneWidget);
      expect(find.textContaining('Bill · today'), findsOneWidget);
      expect(find.text('Cash voucher · yesterday'), findsOneWidget);
      expect(find.text('APPROVED'), findsOneWidget);
      expect(find.text('REJECTED'), findsOneWidget);
      expect(find.text('Stock on hand'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('banner and tiles open the inbox; returned opens My docs', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.tap(find.text('Open inbox'));
      expect(container.read(homeTabProvider), HomeTab.inbox);

      container.read(homeTabProvider.notifier).select(HomeTab.home);
      await tester.tap(find.text('Bills'));
      expect(container.read(homeTabProvider), HomeTab.inbox);
      expect(container.read(inboxQueryProvider).types, {'BILL'});

      container.read(homeTabProvider.notifier).select(HomeTab.home);
      await tester.tap(find.text('Suppliers')); // zero: not a link
      expect(container.read(homeTabProvider), HomeTab.home);

      await tester.tap(find.text('Returned to you'));
      expect(container.read(homeTabProvider), HomeTab.myDocs);

      container.read(homeTabProvider.notifier).select(HomeTab.home);
      await tester.tap(find.text('Supplier due'));
      expect(container.read(homeTabProvider), HomeTab.lookup);
    });

    testWidgets('zero pending says all caught up; optional parts hide', (
      tester,
    ) async {
      source = _Source(
        const HomeOverview(
          companyName: 'Neos Trading Ltd.',
          pendingByType: [PendingType(code: 'BILL', label: 'Bills', count: 0)],
          recentDecisions: [],
        ),
      );
      await pump(tester);
      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.textContaining('Oldest'), findsNothing);
      expect(find.text('Returned to you'), findsNothing);
      expect(find.text('Your decisions will show here.'), findsOneWidget);
      expect(find.text('Quick lookups'), findsNothing);
    });

    testWidgets('a failure shows its message and retry reloads', (
      tester,
    ) async {
      source.error = const Failure(code: FailureCode.server);
      await pump(tester);
      expect(find.text('Something went wrong'), findsOneWidget);

      source.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Neos Trading Ltd.'), findsOneWidget);
    });

    testWidgets('the bell is labelled and says it is coming', (tester) async {
      await pump(tester);
      expect(find.byTooltip('Notifications, new items'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifications, new items'));
      await tester.pump();
      expect(find.text('This section is being built.'), findsOneWidget);
    });
  });
}
