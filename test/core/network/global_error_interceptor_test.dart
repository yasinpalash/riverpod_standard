import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';
import 'package:riverpod_standard/core/network/interceptors/global_error_interceptor.dart';

/// Dio completes the handler with the error; consume it so it is not reported
/// as unhandled.
class _Handler extends ErrorInterceptorHandler {
  _Handler() {
    unawaited(future.then<void>((_) {}, onError: (Object _) {}));
  }
}

class _ThrowingReporter implements ErrorReporter {
  @override
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) => throw StateError('reporter down');
}

void main() {
  late NetworkEventBus bus;
  late List<NetworkEvent> events;
  late StreamSubscription<NetworkEvent> subscription;

  setUp(() {
    bus = NetworkEventBus();
    events = [];
    subscription = bus.stream.listen(events.add);
  });

  tearDown(() async {
    await subscription.cancel();
    bus.dispose();
  });

  DioException error(int status, {Map<String, dynamic>? headers}) {
    final options = RequestOptions(path: '/x', headers: headers);
    return DioException(
      requestOptions: options,
      response: Response<dynamic>(requestOptions: options, statusCode: status),
      type: DioExceptionType.badResponse,
    );
  }

  Future<void> run(GlobalErrorInterceptor interceptor, DioException err) async {
    interceptor.onError(err, _Handler());
    await Future<void>.delayed(Duration.zero);
  }

  GlobalErrorInterceptor build([ErrorReporter? reporter]) =>
      GlobalErrorInterceptor(
        eventBus: bus,
        errorReporter: reporter ?? const NoopErrorReporter(),
      );

  test('401 on a request that sent a token publishes unauthorized', () async {
    await run(build(), error(401, headers: {'Authorization': 'Bearer t'}));
    expect(events.single.type, NetworkEventType.unauthorized);
  });

  test(
    '401 without a token (e.g. wrong password) is not a session expiry',
    () async {
      await run(build(), error(401));
      expect(events, isEmpty);
    },
  );

  test('5xx publishes a generic server error', () async {
    await run(build(), error(503));
    expect(events.single.type, NetworkEventType.serverError);
  });

  test('a failing reporter does not break the error path', () async {
    await run(
      build(_ThrowingReporter()),
      error(401, headers: {'authorization': 'Bearer t'}),
    );
    expect(events.single.type, NetworkEventType.unauthorized);
  });
}
