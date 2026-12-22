import 'package:neos_finance/core/network/api_response_parser.dart';
import 'package:neos_finance/core/network/api_service.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/features/authentication/data/models/auth_user_model.dart';

abstract class LoginUserDataSource {
  /// Throws an [AppException] on failure.
  Future<AuthUserModel> loginUser({
    required String username,
    required String password,
  });
}

class LoginUserRemoteDataSource implements LoginUserDataSource {
  LoginUserRemoteDataSource(this.networkService);
  static const _loginPath = '/auth/login';

  final ApiService networkService;

  @override
  Future<AuthUserModel> loginUser({
    required String username,
    required String password,
  }) async {
    final user =
        (await networkService.post(
          _loginPath,
          data: {'username': username, 'password': password},
          parser: (json) => AuthUserModel.fromJson(coerceJsonMap(json)),
        )).getOrThrow();
    return user;
  }
}
