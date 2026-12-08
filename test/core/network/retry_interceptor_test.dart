import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';
import 'package:riverpod_standard/core/network/interceptors/global_error_interceptor.dart';
import 'package:riverpod_standard/core/network/interceptors/retry_interceptor.dart';
import 'package:riverpod_standard/core/network/request_extras.dart';

/// Answers from a script: an int is an HTTP status, a [DioExceptionType] is a
/// transport failure.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.script);

  final List<Object> script;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final step = script[calls < script.length ? calls : script.length - 1];
    calls++;
    if (step is DioExceptionType) {
      throw DioException(requestOptions: options, type: step);
    }
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      step as int,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late NetworkEventBus bus;
  late List<NetworkEvent> events;
  late List<Duration> sleeps;

  setUp(() {
    bus = NetworkEventBus();
    events = [];
    sleeps = [];
    bus.stream.listen(events.add);
  });

  tearDown(() => bus.dispose());

  Dio buildDio(_ScriptedAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..httpClientAdapter = adapter;
    dio.interceptors
      ..add(RetryInterceptor(dio: dio, sleep: (d) async => sleeps.add(d)))
      ..add(
        GlobalErrorInterceptor(
          eventBus: bus,
          errorReporter: const NoopErrorReporter(),
        ),
      );
    return dio;
  }

  test(
    'retries a GET after 503 and succeeds, without an error event',
    () async {
      final adapter = _ScriptedAdapter([503, 200]);
      final res = await buildDio(adapter).get<dynamic>('/x');
      await Future<void>.delayed(Duration.zero);

      expect(res.statusCode, 200);
      expect(adapter.calls, 2);
      expect(events, isEmpty);
    },
  );

  test('gives up after maxRetries and reports once', () async {
    final adapter = _ScriptedAdapter([503]);
    await expectLater(
      buildDio(adapter).get<dynamic>('/x'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(adapter.calls, 3); // first try + 2 retries
    expect(events.single.type, NetworkEventType.serverError);
  });

  test('retries timeouts', () async {
    final adapter = _ScriptedAdapter([DioExceptionType.receiveTimeout, 200]);
    final res = await buildDio(adapter).get<dynamic>('/x');
    expect(res.statusCode, 200);
    expect(adapter.calls, 2);
  });

  test('never retries POST', () async {
    final adapter = _ScriptedAdapter([503, 200]);
    await expectLater(
      buildDio(adapter).post<dynamic>('/x'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('does not retry client errors', () async {
    final adapter = _ScriptedAdapter([404, 200]);
    await expectLater(
      buildDio(adapter).get<dynamic>('/x'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('a request can opt out of retry', () async {
    final adapter = _ScriptedAdapter([503, 200]);
    await expectLater(
      buildDio(adapter).get<dynamic>(
        '/x',
        options: Options(extra: {RequestExtras.disableRetry: true}),
      ),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('does not retry when the device is offline', () async {
    final adapter = _ScriptedAdapter([200]);
    final dio = buildDio(adapter);
    dio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest:
            (o, h) => h.reject(
              DioException(
                requestOptions: o,
                error: NoInternetException(),
                type: DioExceptionType.connectionError,
              ),
            ),
      ),
    );
    await expectLater(dio.get<dynamic>('/x'), throwsA(isA<DioException>()));
    expect(sleeps, isEmpty);
    expect(adapter.calls, 0);
  });

  test('backs off exponentially with bounded jitter', () async {
    final adapter = _ScriptedAdapter([503]);
    await expectLater(
      buildDio(adapter).get<dynamic>('/x'),
      throwsA(isA<DioException>()),
    );

    expect(sleeps, hasLength(2));
    expect(sleeps[0].inMilliseconds, inInclusiveRange(500, 750));
    expect(sleeps[1].inMilliseconds, inInclusiveRange(1000, 1500));
  });
}
