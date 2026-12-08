import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';
import 'package:riverpod_standard/core/network/request_extras.dart';
import 'package:riverpod_standard/core/network/request_failure.dart';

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

  /// Single flight: several requests can fail with 401 at once; the session
  /// expiry is announced once, until some request succeeds again (e.g. after
  /// the user logs back in).
  bool _expiryAnnounced = false;

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _expiryAnnounced = false;
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A retry is still pending; only the final outcome is reported.
    if (err.requestOptions.extra[RequestExtras.deferErrorHandling] == true) {
      handler.next(err);
      return;
    }
    final statusCode = err.response?.statusCode;
    final endpoint = err.requestOptions.path;

    // Never let a slow or failing reporter delay or break the error path.
    unawaited(_report(err, endpoint: endpoint, statusCode: statusCode));

    if (statusCode == 401 && _carriedCredentials(err.requestOptions)) {
      // A 401 on a request that sent no token (e.g. wrong password at login)
      // is a normal failure, not an expired session.
      if (!_expiryAnnounced) {
        _expiryAnnounced = true;
        _eventBus.publish(
          NetworkEvent(
            type: NetworkEventType.unauthorized,
            message: AppStrings.sessionExpired,
            statusCode: statusCode,
            endpoint: endpoint,
          ),
        );
      }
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
        RequestFailure(
          method: err.requestOptions.method,
          endpoint: endpoint,
          type: err.type.name,
          statusCode: statusCode,
        ),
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
