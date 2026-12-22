import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/session/domain/entities/user.dart';

abstract class SessionRepository {
  ResultFuture<User> fetchUser();
  ResultFuture<void> saveUser(User user);
  ResultFuture<void> deleteUser();
  ResultFuture<bool> hasUser();
}
