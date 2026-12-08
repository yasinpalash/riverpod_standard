import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';

/// Reports failed requests and publishes app-wide events (expired session,
/// server error). Logging is left to the log interceptor and the repository
/// layer so each failure is logged once and never with the raw exception.
class GlobalErrorInterceptor extends Interceptor {
  GlobalErrorInterceptor({
    required NetworkEventBus eventBus,
    required ErrorReporter errorReporter,
  }) : _eventBus = eventBus,
       _errorReporter = errorReporter;

  final NetworkEventBus _eventBus;
  final ErrorReporter _errorReporter;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final endpoint = err.requestOptions.path;

    // Never let a slow or failing reporter delay or break the error path.
    unawaited(_report(err, endpoint: endpoint, statusCode: statusCode));

    if (statusCode == 401 && _carriedCredentials(err.requestOptions)) {
      // A 401 on a request that sent no token (e.g. wrong password at login)
      // is a normal failure, not an expired session.
      _eventBus.publish(
        NetworkEvent(
          type: NetworkEventType.unauthorized,
          message: AppStrings.sessionExpired,
          statusCode: statusCode,
          endpoint: endpoint,
        ),
      );
    } else if (statusCode != null && statusCode >= 500) {
      _eventBus.publish(
        NetworkEvent(
          type: NetworkEventType.serverError,
          message: AppStrings.serverError,
          statusCode: statusCode,
          endpoint: endpoint,
        ),
      );
    }

    handler.next(err);
  }

  Future<void> _report(
    DioException err, {
    required String endpoint,
    required int? statusCode,
  }) async {
    try {
      await _errorReporter.captureException(
        err,
        stackTrace: err.stackTrace,
        context: {
          'endpoint': endpoint,
          'method': err.requestOptions.method,
          'statusCode': statusCode,
        },
      );
    } catch (_) {
      // Reporting must never affect the request result.
    }
  }

  bool _carriedCredentials(RequestOptions options) => options.headers.keys.any(
    (key) =>
        key.toLowerCase() == ApiConstants.authorizationHeader.toLowerCase(),
  );
}
