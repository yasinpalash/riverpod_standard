import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/network/interceptors/auth_interceptor.dart';

import '../../support/fakes.dart';

void main() {
  late FakeSecureStorage storage;
  late AuthInterceptor interceptor;

  setUp(() {
    storage = FakeSecureStorage();
    interceptor = AuthInterceptor(storage);
  });

  Future<RequestOptions> send() async {
    final options = RequestOptions(path: '/x');
    await interceptor.onRequest(options, RequestInterceptorHandler());
    return options;
  }

  test('adds the Bearer header while a token is stored', () async {
    storage.values[StorageKeys.accessToken] = 'abc';
    final options = await send();
    expect(options.headers[ApiConstants.authorizationHeader], 'Bearer abc');
  });

  test('login -> logout -> next request has no Authorization', () async {
    storage.values[StorageKeys.accessToken] = 'abc';
    expect(
      (await send()).headers.containsKey(ApiConstants.authorizationHeader),
      isTrue,
    );

    await storage.clear(); // logout
    final options = await send();

    expect(
      options.headers.containsKey(ApiConstants.authorizationHeader),
      isFalse,
    );
  });
}
