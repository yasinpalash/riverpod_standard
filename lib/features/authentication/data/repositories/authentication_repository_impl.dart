import 'package:riverpod_standard/core/errors/exception_mapper.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/core/typedefs/typedefs.dart';
import 'package:riverpod_standard/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:riverpod_standard/features/authentication/domain/repositories/auth_repository.dart';
import 'package:riverpod_standard/features/session/domain/entities/user.dart';

class AuthenticationRepositoryImpl implements AuthenticationRepository {
  const AuthenticationRepositoryImpl(this._dataSource);
  final LoginUserDataSource _dataSource;

  @override
  ResultFuture<User> loginUser({
    required String username,
    required String password,
  }) async {
    final result = await ExceptionMapper.guard(() async {
      final model = await _dataSource.loginUser(
        username: username,
        password: password,
      );
      return model.toEntity();
    });
    return result.fold((failure) => Left(_asLoginFailure(failure)), Right.new);
  }

  /// A rejected login (400/401) means wrong credentials, not an expired
  /// session, so it gets its own code and message.
  Failure _asLoginFailure(Failure failure) {
    final rejected =
        failure.code == FailureCode.badRequest ||
        failure.code == FailureCode.unauthorized;
    if (!rejected) return failure;
    return Failure(
      code: FailureCode.invalidCredentials,
      statusCode: failure.statusCode,
      identifier: failure.identifier,
    );
  }
}
