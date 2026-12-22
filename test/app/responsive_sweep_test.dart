import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/utils/responsive/responsive.dart';
import 'package:neos_finance/core/widgets/app_error_view.dart';
import 'package:neos_finance/core/widgets/app_loading.dart';
import 'package:neos_finance/shared/widgets/not_found_screen.dart';
import 'package:neos_finance/features/authentication/presentation/screens/login_screen.dart';
import 'package:neos_finance/features/home/di/home_di.dart';
import 'package:neos_finance/features/home/domain/entities/product.dart';
import 'package:neos_finance/features/home/domain/entities/product_page.dart';
import 'package:neos_finance/features/home/domain/repositories/home_repository.dart';
import 'package:neos_finance/core/widgets/app_bottom_nav.dart';
import 'package:neos_finance/features/home/presentation/screens/home_shell_screen.dart';

import '../support/fakes.dart';
import 'package:neos_finance/shared/providers/storage_providers.dart';

class _MockRepository extends Mock implements HomeRepository {}

/// Renders real screens across a device matrix and text scales and fails on
/// any layout overflow or build exception.
void main() {
  const devices = <String, Size>{
    'small phone 320x568': Size(320, 568),
    'phone 360x640': Size(360, 640),
    'phone 390x844': Size(390, 844),
    'large phone 430x932': Size(430, 932),
    'phone landscape 844x390': Size(844, 390),
    'foldable inner 673x841': Size(673, 841),
    'tablet portrait 768x1024': Size(768, 1024),
    'tablet portrait 834x1194': Size(834, 1194),
    'tablet landscape 1194x834': Size(1194, 834),
    'desktop 1440x900': Size(1440, 900),
  };
  const scales = [1.0, 1.5, 2.0];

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
            for (var i = 1; i <= 12; i++)
              Product(
                id: i,
                title: 'A fairly long product title number $i',
                price: 1234.5,
                description: 'A long description ' * 6,
              ),
          ],
          total: 12,
          skip: 0,
        ),
      ),
    );
  });

  Future<void> pump(
    WidgetTester t,
    Size size,
    double scale,
    Widget screen,
  ) async {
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

          theme: AppTheme.lightTheme,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: ResponsiveTextScope(child: child!),
              ),
          home: screen,
        ),
      ),
    );
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  testWidgets('landscape phone uses the bottom bar, not a side rail', (
    t,
  ) async {
    await pump(t, const Size(844, 390), 1.0, const HomeShellScreen());
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  for (final d in devices.entries) {
    for (final scale in scales) {
      testWidgets('home @ ${d.key} x$scale', (t) async {
        await pump(t, d.value, scale, const HomeShellScreen());
        expect(t.takeException(), isNull);
      });
      testWidgets('login @ ${d.key} x$scale', (t) async {
        await pump(t, d.value, scale, const LoginScreen());
        expect(t.takeException(), isNull);
      });
      testWidgets('not-found @ ${d.key} x$scale', (t) async {
        await pump(t, d.value, scale, const NotFoundScreen());
        expect(t.takeException(), isNull);
      });
      testWidgets('error @ ${d.key} x$scale', (t) async {
        await pump(
          t,
          d.value,
          scale,
          AppError(message: 'A long error message ' * 12, onRetry: () {}),
        );
        expect(t.takeException(), isNull);
      });
      testWidgets('loading @ ${d.key} x$scale', (t) async {
        await pump(t, d.value, scale, const AppLoading(fullScreen: true));
        expect(t.takeException(), isNull);
      });
    }
  }
}
