import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';

/// Routes errors nobody caught to [reporter]: framework (build/layout/paint)
/// errors and uncaught async errors.
void installGlobalErrorHandlers(ErrorReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // keep the console output in debug
    _report(reporter, details.exception, details.stack, {
      'source': 'flutter',
      'library': details.library,
    });
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _report(reporter, error, stack, {'source': 'platform'});
    return true; // handled: do not crash the app
  };
}

void _report(
  ErrorReporter reporter,
  Object error,
  StackTrace? stack,
  Map<String, Object?> context,
) {
  // Reporting must never throw from inside the error handler.
  unawaited(
    Future<void>.sync(
      () =>
          reporter.captureException(error, stackTrace: stack, context: context),
    ).catchError((Object _) {}),
  );
}
