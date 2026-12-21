import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/storage/secure_storage_service.dart';

/// The single source of truth for auth tokens. Reads hit secure storage once
/// and are then served from memory; writes go to both.
class TokenStore {
  TokenStore(this._storage);

  final SecureStorageService _storage;

  String? _accessToken;
  String? _refreshToken;
  bool _loaded = false;

  Future<String?> readAccessToken() async {
    await _load();
    return _accessToken;
  }

  Future<String?> readRefreshToken() async {
    await _load();
    return _refreshToken;
  }

  /// Saves the pair. A null/empty [refreshToken] leaves no refresh token.
  Future<void> save({required String accessToken, String? refreshToken}) async {
    _accessToken = accessToken.isEmpty ? null : accessToken;
    _refreshToken =
        (refreshToken == null || refreshToken.isEmpty) ? null : refreshToken;
    _loaded = true;
    await _write(StorageKeys.accessToken, _accessToken);
    await _write(StorageKeys.refreshToken, _refreshToken);
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _loaded = true;
    await _storage.delete(StorageKeys.accessToken);
    await _storage.delete(StorageKeys.refreshToken);
  }

  Future<void> _load() async {
    if (_loaded) return;
    _accessToken = await _storage.read(StorageKeys.accessToken);
    _refreshToken = await _storage.read(StorageKeys.refreshToken);
    _loaded = true;
  }

  Future<void> _write(String key, String? value) =>
      value == null
          ? _storage.delete(key)
          : _storage.write(key: key, value: value);
}
