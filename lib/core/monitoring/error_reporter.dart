import 'package:riverpod_standard/core/logging/log_redactor.dart';
import 'package:riverpod_standard/core/logging/logging.dart';

abstract class ErrorReporter {
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  });
}

class NoopErrorReporter implements ErrorReporter {
  const NoopErrorReporter();

  @override
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) async {}
}

/// Default reporter: writes a redacted one-line summary to the log. Replace it
/// with a crash-reporting SDK by passing your own [ErrorReporter] to
/// `bootstrap`.
class LoggingErrorReporter implements ErrorReporter {
  const LoggingErrorReporter();

  @override
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) async {
    AppLogger.error(
      'Uncaught: ${LogRedactor.redactAndTruncate(error, maxLength: 500)} '
      '${LogRedactor.redactAndTruncate(context, maxLength: 300)}',
      stackTrace: stackTrace,
    );
  }
}
