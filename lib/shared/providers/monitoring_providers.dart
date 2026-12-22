import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/core/monitoring/error_reporter.dart';

/// Defaults to a no-op; `bootstrap` overrides it with the real reporter.
final errorReporterProvider = Provider<ErrorReporter>(
  (ref) => const NoopErrorReporter(),
);
