import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/auth/token_store.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/network/interceptors/auth_interceptor.dart';
import 'package:riverpod_standard/core/network/token_refresher.dart';

import '../../support/fakes.dart';

/// Answers from a script: protected paths accept only [validToken].
class _Adapter implements HttpClientAdapter {
  String validToken = 'new';
  bool refreshOk = true;
  final seenAuth = <String?>[];
  int refreshCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    ResponseBody json(int status, Object body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
    if (options.path == '/auth/refresh') {
      refreshCalls++;
      return refreshOk
          ? json(200, {'accessToken': 'new', 'refreshToken': 'r2'})
          : json(401, {'message': 'bad refresh'});
    }
    final auth = options.headers[ApiConstants.authorizationHeader] as String?;
    seenAuth.add(auth);
    return auth == 'Bearer $validToken'
        ? json(200, {'ok': true})
        : json(401, {});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeSecureStorage storage;
  late TokenStore tokens;
  late _Adapter adapter;
  late Dio dio;

  setUp(() {
    storage = FakeSecureStorage();
    tokens = TokenStore(storage);
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    final refresher = TokenRefresher(
      tokenStore: tokens,
      dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );
    dio.interceptors.add(
      AuthInterceptor(tokenStore: tokens, dio: dio, refresher: refresher),
    );
  });

  test('adds the Bearer header while a token is stored', () async {
    await tokens.save(accessToken: 'new');
    await dio.get<dynamic>('/x');
    expect(adapter.seenAuth, ['Bearer new']);
  });

  test('login -> logout -> next request has no Authorization', () async {
    await tokens.save(accessToken: 'new');
    await dio.get<dynamic>('/x');
    await tokens.clear();
    await expectLater(dio.get<dynamic>('/x'), throwsA(isA<DioException>()));
    expect(adapter.seenAuth, ['Bearer new', null]);
  });

  test('reads storage once, then serves the token from memory', () async {
    storage.values[StorageKeys.accessToken] = 'new';
    await dio.get<dynamic>('/x');
    storage.values.clear(); // would be seen if every request re-read storage
    await dio.get<dynamic>('/x');
    expect(adapter.seenAuth, ['Bearer new', 'Bearer new']);
  });

  test('a 401 refreshes the token once and replays the request', () async {
    await tokens.save(accessToken: 'expired', refreshToken: 'r1');
    final res = await dio.get<dynamic>('/x');

    expect(res.statusCode, 200);
    expect(adapter.refreshCalls, 1);
    expect(adapter.seenAuth, ['Bearer expired', 'Bearer new']);
    expect(await tokens.readRefreshToken(), 'r2');
  });

  test('concurrent 401s share one refresh', () async {
    await tokens.save(accessToken: 'expired', refreshToken: 'r1');
    await Future.wait([dio.get<dynamic>('/a'), dio.get<dynamic>('/b')]);
    expect(adapter.refreshCalls, 1);
  });

  test('a failed refresh surfaces the original 401', () async {
    adapter.refreshOk = false;
    await tokens.save(accessToken: 'expired', refreshToken: 'r1');
    await expectLater(
      dio.get<dynamic>('/x'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(adapter.refreshCalls, 1);
  });

  test('no refresh without a refresh token or a sent token', () async {
    await tokens.save(accessToken: 'expired');
    await expectLater(dio.get<dynamic>('/x'), throwsA(isA<DioException>()));
    await tokens.clear();
    await expectLater(dio.get<dynamic>('/x'), throwsA(isA<DioException>()));
    expect(adapter.refreshCalls, 0);
  });

  test('a replayed request that 401s again is not refreshed again', () async {
    adapter.validToken = 'never';
    await tokens.save(accessToken: 'expired', refreshToken: 'r1');
    await expectLater(dio.get<dynamic>('/x'), throwsA(isA<DioException>()));
    expect(adapter.refreshCalls, 1);
  });
}
