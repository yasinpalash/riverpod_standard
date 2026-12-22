import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:neos_finance/core/errors/failure_code.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/features/authentication/di/auth_di.dart';
import 'package:neos_finance/features/authentication/domain/repositories/auth_repository.dart';
import 'package:neos_finance/features/authentication/presentation/screens/login_screen.dart';
import 'package:neos_finance/l10n/app_localizations.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

class _MockAuthRepository extends Mock implements AuthenticationRepository {}

void main() {
  late _MockAuthRepository auth;

  setUp(() => auth = _MockAuthRepository());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          appVersionProvider.overrideWith((ref) async => '1.0.0'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('A01 without SSO: labels, sign in, version; no app bar', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Sign in'), findsNWidgets(2)); // title + button
    expect(find.text('Work email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.textContaining('Microsoft'), findsNothing);
    expect(find.textContaining('Forgot'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rejected login shows the message under the password', (
    tester,
  ) async {
    when(
      () => auth.loginUser(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Left(
        Failure(code: FailureCode.invalidCredentials, identifier: 'auth'),
      ),
    );
    await pump(tester);
    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, 'wrongpass');
    await tester.tap(find.text('Sign in').last);
    await tester.pump();
    await tester.pump();
    final error = find.text('Email or password is incorrect.');
    expect(error, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      tester.getTopLeft(error).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextFormField).last).dy),
    );
  });
}
