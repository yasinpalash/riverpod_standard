import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/core/widgets/app_bottom_nav.dart';
import 'package:neos_finance/features/approvals/presentation/screens/inbox_screen.dart';
import 'package:neos_finance/features/home/di/home_di.dart';
import 'package:neos_finance/features/home/domain/entities/product_page.dart';
import 'package:neos_finance/features/home/domain/repositories/home_repository.dart';
import 'package:neos_finance/features/home/presentation/providers/home_tab_provider.dart';
import 'package:neos_finance/features/home/presentation/screens/home_shell_screen.dart';
import 'package:neos_finance/l10n/app_localizations.dart';
import 'package:neos_finance/shared/providers/storage_providers.dart';

import '../../support/fakes.dart';

class _MockRepository extends Mock implements HomeRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.fetchProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer(
      (_) async => const Right(ProductPage(products: [], total: 0, skip: 0)),
    );
  });

  Future<ProviderContainer> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        homeRepositoryProvider.overrideWithValue(repository),
        storageServiceProvider.overrideWithValue(FakeLocalStorage()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShellScreen(),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  testWidgets('shows the five handoff tabs on a phone', (tester) async {
    await pumpShell(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
    for (final label in ['Home', 'Inbox', 'My docs', 'Lookup', 'More']) {
      expect(
        find.descendant(
          of: find.byType(AppBottomNav),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('tapping a tab switches to it; back returns to Home', (
    tester,
  ) async {
    final container = await pumpShell(tester);
    expect(container.read(homeTabProvider), HomeTab.home);

    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text('Inbox'),
      ),
    );
    await tester.pump();
    expect(container.read(homeTabProvider), HomeTab.inbox);
    expect(find.byType(InboxScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(container.read(homeTabProvider), HomeTab.home);
  });

  testWidgets('More tab offers theme switch and log out', (tester) async {
    final container = await pumpShell(tester);
    container.read(homeTabProvider.notifier).select(HomeTab.more);
    await tester.pump();
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('tablet uses a rail instead of the bottom bar', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repository),
          storageServiceProvider.overrideWithValue(FakeLocalStorage()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShellScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);
  });
}
