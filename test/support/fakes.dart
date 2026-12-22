import 'package:neos_finance/core/services/connectivity_service.dart';
import 'package:neos_finance/core/storage/local_storage_service.dart';
import 'package:neos_finance/core/storage/secure_storage_service.dart';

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
  String? getString(String key) => values[key] as String?;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  int? getInt(String key) => values[key] as int?;

  @override
  Future<bool> setString(String key, String value) async {
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    values[key] = value;
    return true;
  }

  @override
  bool has(String key) => values.containsKey(key);

  @override
  Future<bool> remove(String key) async => values.remove(key) != null;

  @override
  Future<void> clear() async => values.clear();
}

/// Online by default; set [online] for offline tests. [checks] counts
/// [hasConnection] calls ("Try again").
class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.online = true});

  bool online;
  int checks = 0;

  @override
  Future<bool> get hasConnection async {
    checks++;
    return online;
  }

  @override
  Stream<bool> get onConnectivityChanged => Stream<bool>.value(online);
}
