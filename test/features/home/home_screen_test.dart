import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/features/home/di/home_di.dart';
import 'package:riverpod_standard/features/home/domain/entities/product.dart';
import 'package:riverpod_standard/features/home/domain/entities/product_page.dart';
import 'package:riverpod_standard/features/home/domain/repositories/home_repository.dart';
import 'package:riverpod_standard/features/home/presentation/screens/home_screen.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

import '../../support/fakes.dart';

class _MockRepository extends Mock implements HomeRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeRepositoryProvider.overrideWithValue(repository),
        storageServiceProvider.overrideWithValue(FakeLocalStorage()),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ),
  );

  void stubFetch(Future<Either<Failure, ProductPage>> Function(int skip) f) {
    when(
      () => repository.fetchProducts(
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((i) => f(i.namedArguments[#skip] as int));
  }

  testWidgets('shows loading, not "No products found", before data', (
    tester,
  ) async {
    stubFetch((_) => Completer<Either<Failure, ProductPage>>().future);

    await pumpHome(tester);

    expect(find.text(AppStrings.noProductsFound), findsNothing);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('an empty result shows the empty view, not a blank list', (
    tester,
  ) async {
    stubFetch(
      (_) async => const Right(ProductPage(products: [], total: 0, skip: 0)),
    );

    await pumpHome(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text(AppStrings.noProductsFound), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('a failing next page shows a message and keeps the list', (
    tester,
  ) async {
    final products = [
      for (var i = 1; i <= 20; i++)
        Product(id: i, title: 'Item $i', price: 9.5),
    ];
    stubFetch(
      (skip) async =>
          skip == 0
              ? Right(ProductPage(products: products, total: 40, skip: 0))
              : const Left(Failure(code: FailureCode.noConnection)),
    );

    await pumpHome(tester);
    await tester.pump();
    await tester.pump();
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text(r'$9.50'), findsWidgets);

    final controller =
        tester.widget<ListView>(find.byType(ListView)).controller!;
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
