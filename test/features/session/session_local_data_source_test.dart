import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/storage/secure_storage_service.dart';
import 'package:riverpod_standard/features/session/data/datasources/session_local_data_source.dart';

class _MemoryStorage implements SecureStorageService {
  final Map<String, String> values = {};

  @override
  Future<void> write({required String key, required String value}) async =>
      values[key] = value;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> clear() async => values.clear();
}

void main() {
  late _MemoryStorage storage;
  late SessionLocalDataSourceImpl dataSource;

  setUp(() {
    storage = _MemoryStorage();
    dataSource = SessionLocalDataSourceImpl(storage);
  });

  test('hasUser is false when nothing is stored', () async {
    expect(await dataSource.hasUser(), isFalse);
  });

  test('hasUser is true for a valid stored user', () async {
    storage.values[StorageKeys.user] = '{"id":1,"username":"emily"}';
    expect(await dataSource.hasUser(), isTrue);
    expect((await dataSource.fetchUser()).username, 'emily');
  });

  test('a corrupt stored user is removed and treated as logged out', () async {
    storage.values[StorageKeys.user] = 'not json';

    expect(await dataSource.hasUser(), isFalse);
    expect(storage.values.containsKey(StorageKeys.user), isFalse);
  });

  test('fetchUser throws AppException for a corrupt value', () async {
    storage.values[StorageKeys.user] = '[1,2]';
    expect(dataSource.fetchUser(), throwsA(isA<AppException>()));
  });
}
