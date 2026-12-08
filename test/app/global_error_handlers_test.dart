import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/app/global_error_handlers.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';

class _Capture implements ErrorReporter {
  final List<(Object, Map<String, Object?>)> seen = [];

  @override
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) async => seen.add((error, context));
}

class _Throwing implements ErrorReporter {
  @override
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) => throw StateError('reporter down');
}

void main() {
  late FlutterExceptionHandler? savedFlutter;
  late ErrorCallback? savedPlatform;

  setUp(() {
    savedFlutter = FlutterError.onError;
    savedPlatform = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    FlutterError.onError = savedFlutter;
    PlatformDispatcher.instance.onError = savedPlatform;
  });

  test('framework errors reach the reporter', () async {
    final reporter = _Capture();
    installGlobalErrorHandlers(reporter);

    FlutterError.onError!(
      FlutterErrorDetails(exception: StateError('boom'), library: 'test'),
    );
    await Future<void>.delayed(Duration.zero);

    expect(reporter.seen.single.$1, isA<StateError>());
    expect(reporter.seen.single.$2['source'], 'flutter');
  });

  test(
    'uncaught async errors reach the reporter and are marked handled',
    () async {
      final reporter = _Capture();
      installGlobalErrorHandlers(reporter);

      final handled = PlatformDispatcher.instance.onError!(
        StateError('async boom'),
        StackTrace.current,
      );
      await Future<void>.delayed(Duration.zero);

      expect(handled, isTrue);
      expect(reporter.seen.single.$2['source'], 'platform');
    },
  );

  test('a throwing reporter does not escape the handler', () async {
    installGlobalErrorHandlers(_Throwing());

    expect(
      () => PlatformDispatcher.instance.onError!(
        StateError('x'),
        StackTrace.current,
      ),
      returnsNormally,
    );
    await Future<void>.delayed(Duration.zero);
  });
}
