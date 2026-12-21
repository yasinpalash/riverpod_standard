import 'package:shared_preferences/shared_preferences.dart';

/// Typed, synchronous-read key/value store for non-sensitive settings.
///
/// Reads are synchronous because the implementation is created and loaded
/// once in `bootstrap` (before `runApp`); writes are async. Secrets (tokens)
/// belong in `SecureStorageService`, never here.
abstract class LocalStorageService {
  String? getString(String key);
  bool? getBool(String key);
  int? getInt(String key);

  Future<bool> setString(String key, String value);
  Future<bool> setBool(String key, bool value);
  Future<bool> setInt(String key, int value);

  bool has(String key);
  Future<bool> remove(String key);
  Future<void> clear();
}

/// `SharedPreferencesWithCache`-backed implementation. Build it with
/// [SharedPrefsLocalStorageService.create] and await it before `runApp`.
class SharedPrefsLocalStorageService implements LocalStorageService {
  const SharedPrefsLocalStorageService(this._prefs);

  static Future<SharedPrefsLocalStorageService> create() async =>
      SharedPrefsLocalStorageService(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(),
        ),
      );

  final SharedPreferencesWithCache _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value).then((_) => true);

  @override
  Future<bool> setBool(String key, bool value) =>
      _prefs.setBool(key, value).then((_) => true);

  @override
  Future<bool> setInt(String key, int value) =>
      _prefs.setInt(key, value).then((_) => true);

  @override
  bool has(String key) => _prefs.containsKey(key);

  @override
  Future<bool> remove(String key) => _prefs.remove(key).then((_) => true);

  @override
  Future<void> clear() => _prefs.clear();
}
