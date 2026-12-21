import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_standard/core/auth/token_store.dart';
import 'package:riverpod_standard/core/storage/local_storage_service.dart';
import 'package:riverpod_standard/core/storage/secure_storage_service.dart';

/// Loaded once in `bootstrap` and injected through an override, so every
/// read after startup is synchronous.
final storageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError(
    'storageServiceProvider must be overridden in bootstrap.dart',
  );
});

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => const FlutterSecureStorageService(),
);

/// Shared by the HTTP client and the session feature so both see one token.
final tokenStoreProvider = Provider<TokenStore>(
  (ref) => TokenStore(ref.watch(secureStorageProvider)),
);
