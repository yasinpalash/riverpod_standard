import 'package:riverpod_standard/core/services/connectivity_service.dart';
import 'package:riverpod_standard/core/storage/local_storage_service.dart';
import 'package:riverpod_standard/core/storage/secure_storage_service.dart';

/// In-memory secure storage for tests.
class FakeSecureStorage implements SecureStorageService {
  final Map<String, String> values = {};

  @override
  Future<void> clear() async => values.clear();

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async =>
      values[key] = value;
}

/// In-memory preferences for tests.
class FakeLocalStorage implements LocalStorageService {
  final Map<String, Object> values = {};

  @override
  bool get hasInitialized => true;

  @override
  void init() {}

  @override
  Future<void> clear() async => values.clear();

  @override
  Future<Object?> get(String key) async => values[key];

  @override
  Future<bool> has(String key) async => values.containsKey(key);

  @override
  Future<bool> remove(String key) async => values.remove(key) != null;

  @override
  Future<bool> set(String key, String data) async {
    values[key] = data;
    return true;
  }
}

class FakeConnectivity implements ConnectivityService {
  @override
  Future<bool> get hasConnection async => true;

  @override
  Stream<bool> get onConnectivityChanged => Stream<bool>.value(true);
}
