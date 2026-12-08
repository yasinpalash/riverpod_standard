import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:riverpod_standard/features/authentication/data/repositories/authentication_repository_impl.dart';

class _MockDataSource extends Mock implements LoginUserDataSource {}

void main() {
  late _MockDataSource dataSource;
  late AuthenticationRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    repository = AuthenticationRepositoryImpl(dataSource);
  });

  Future<Failure?> loginFailing(AppException error) async {
    when(
      () => dataSource.loginUser(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenThrow(error);
    final result = await repository.loginUser(username: 'a', password: 'b');
    return result.fold((f) => f, (_) => null);
  }

  test('a rejected login (400) becomes invalidCredentials', () async {
    final failure = await loginFailing(
      AppException(message: 'Invalid credentials', statusCode: 400),
    );
    expect(failure?.code, FailureCode.invalidCredentials);
    expect(failure?.serverMessage, isNull);
  });

  test('a rejected login (401) is not a session expiry', () async {
    final failure = await loginFailing(AppException(statusCode: 401));
    expect(failure?.code, FailureCode.invalidCredentials);
  });

  test('other failures keep their code', () async {
    final failure = await loginFailing(AppException(statusCode: 503));
    expect(failure?.code, FailureCode.server);
  });
}
