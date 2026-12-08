import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SecureStorageService {
  Future<void> write({required String key, required String value});

  Future<String?> read(String key);

  Future<void> delete(String key);

  Future<void> clear();
}

/// Keychain (iOS/macOS) / Keystore (Android) backed implementation.
class FlutterSecureStorageService implements SecureStorageService {
  const FlutterSecureStorageService([this._storage = _defaultStorage]);

  /// Explicit platform options (not package defaults):
  /// - Android: AES-GCM data + RSA-OAEP key wrapping; wipe on unreadable data.
  /// - iOS: readable only while unlocked, never migrated to another device.
  ///   Nothing here reads tokens in the background, so `first_unlock` is not
  ///   needed; revisit if background work is added.
  static const FlutterSecureStorage _defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();
}
