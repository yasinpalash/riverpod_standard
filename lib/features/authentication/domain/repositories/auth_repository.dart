import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/session/domain/entities/user.dart';

abstract class AuthenticationRepository {
  ResultFuture<User> loginUser({
    required String username,
    required String password,
  });
}
