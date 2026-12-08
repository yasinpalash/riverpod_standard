import 'dart:convert';
import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/storage/secure_storage_service.dart';
import 'package:riverpod_standard/features/session/data/models/user_model.dart';

abstract class SessionLocalDataSource {
  String get storageKey;

  /// Throws [AppException] when no valid user is stored.
  Future<UserModel> fetchUser();
  Future<bool> saveUser(UserModel user);
  Future<bool> deleteUser();
  Future<bool> hasUser();
}

class SessionLocalDataSourceImpl extends SessionLocalDataSource {
  SessionLocalDataSourceImpl(this.storageService);
  final SecureStorageService storageService;

  @override
  String get storageKey => StorageKeys.user;

  @override
  Future<UserModel> fetchUser() async {
    final data = await storageService.read(storageKey);
    if (data == null) {
      throw AppException(
        identifier: 'SessionLocalDataSourceImpl',
        statusCode: 404,
        message: 'User not found',
      );
    }
    try {
      return UserModel.fromJson(jsonDecode(data) as Map<String, dynamic>);
    } on Object {
      // Corrupt stored value: drop it so the user is treated as logged out
      // instead of failing on every launch.
      await storageService.delete(storageKey);
      throw AppException(
        identifier: 'SessionLocalDataSourceImpl',
        code: FailureCode.cache,
        message: 'Stored session is invalid',
      );
    }
  }

  @override
  Future<bool> deleteUser() async {
    await storageService.delete(storageKey);
    return true;
  }

  @override
  Future<bool> hasUser() async {
    try {
      await fetchUser();
      return true;
    } on AppException {
      return false;
    }
  }

  @override
  Future<bool> saveUser(UserModel user) async {
    await storageService.write(
      key: storageKey,
      value: jsonEncode(user.toJson()),
    );
    return true;
  }
}
