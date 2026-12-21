@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_standard/l10n/l10n.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/core/theme/app_theme.dart';
import 'package:riverpod_standard/core/utils/responsive/responsive.dart';
import 'package:riverpod_standard/features/authentication/presentation/screens/login_screen.dart';
import 'package:riverpod_standard/features/home/di/home_di.dart';
import 'package:riverpod_standard/features/home/domain/entities/product.dart';
import 'package:riverpod_standard/features/home/domain/entities/product_page.dart';
import 'package:riverpod_standard/features/home/domain/repositories/home_repository.dart';
import 'package:riverpod_standard/features/home/presentation/screens/home_screen.dart';

import '../support/fakes.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';

class _MockRepository extends Mock implements HomeRepository {}

/// Visual regression: Home and Login at phone / tablet / landscape sizes.
/// Regenerate after intentional UI changes:
///   flutter test --update-goldens test/app/responsive_golden_test.dart
/// Goldens are rendered with the test font (blocks), so they lock layout
/// (columns, panels, spacing), not typography. Generate and compare on the
/// same OS (CI should use the same runner OS that generated them).
void main() {
  const sizes = <String, Size>{
    'phone': Size(390, 844),
    'landscape': Size(844, 390),
    'tablet': Size(834, 1194),
    'desktop': Size(1440, 900),
  };

  late _MockRepository repo;
  setUp(() {
    repo = _MockRepository();
    when(
      () => repo.fetchProducts(
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => Right(
        ProductPage(
          products: [
            for (var i = 1; i <= 8; i++)
              Product(
                id: i,
                title: 'Product $i',
                price: 10.0 * i,
                description: 'Description $i',
              ),
          ],
          total: 8,
          skip: 0,
        ),
      ),
    );
  });

  Future<void> pump(WidgetTester t, Size size, Widget screen) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repo),
          storageServiceProvider.overrideWithValue(FakeLocalStorage()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          builder: (context, child) => ResponsiveTextScope(child: child!),
          home: screen,
        ),
      ),
    );
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  for (final s in sizes.entries) {
    testWidgets('home golden: ${s.key}', (t) async {
      await pump(t, s.value, const HomeScreen());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../goldens/home_${s.key}.png'),
      );
    });
    testWidgets('login golden: ${s.key}', (t) async {
      await pump(t, s.value, const LoginScreen());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../goldens/login_${s.key}.png'),
      );
    });
  }
}
