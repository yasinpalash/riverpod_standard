import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/network/request_extras.dart';

/// Retries transient failures of idempotent requests with exponential backoff
/// and jitter.
///
/// Retries only GET/HEAD/PUT/DELETE/OPTIONS (a retried POST could create the
/// same thing twice), only on timeouts, connection errors and 502/503/504.
/// A request can opt out with `extra: {RequestExtras.disableRetry: true}`.
///
/// Add it before the global error interceptor so that one failed request
/// produces one error event, not one per attempt.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required Dio dio,
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 500),
    Random? random,
    Future<void> Function(Duration delay)? sleep,
  }) : _dio = dio,
       _random = random ?? Random(),
       _sleep = sleep ?? Future<void>.delayed;

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Random _random;
  final Future<void> Function(Duration delay) _sleep;

  static const _idempotentMethods = {'GET', 'HEAD', 'PUT', 'DELETE', 'OPTIONS'};
  static const _retryableStatuses = {502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (options.extra[RequestExtras.disableRetry] == true ||
        !_isRetryable(err)) {
      handler.next(err);
      return;
    }

    var last = err;
    options.extra[RequestExtras.disableRetry] = true; // no nested retries
    options.extra[RequestExtras.deferErrorHandling] = true;
    try {
      for (var attempt = 1; attempt <= maxRetries; attempt++) {
        await _sleep(_delayFor(attempt));
        try {
          final response = await _dio.fetch<dynamic>(options);
          _clearFlags(options);
          handler.resolve(response);
          return;
        } on DioException catch (e) {
          last = e;
          if (!_isRetryable(e)) {
            break;
          }
        }
      }
    } finally {
      _clearFlags(options);
      _clearFlags(last.requestOptions);
    }
    handler.next(last);
  }

  void _clearFlags(RequestOptions options) {
    options.extra
      ..remove(RequestExtras.disableRetry)
      ..remove(RequestExtras.deferErrorHandling);
  }

  /// 500ms, 1s, 2s... plus up to 50% random jitter so clients don't retry in
  /// lockstep.
  Duration _delayFor(int attempt) {
    final exponential = baseDelay * (1 << (attempt - 1));
    final jitter = exponential * (_random.nextDouble() * 0.5);
    return exponential + jitter;
  }

  bool _isRetryable(DioException err) {
    if (!_idempotentMethods.contains(err.requestOptions.method.toUpperCase())) {
      return false;
    }
    // Offline: retrying will not help.
    if (err.error is NoInternetException) {
      return false;
    }
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => _retryableStatuses.contains(
        err.response?.statusCode,
      ),
      _ => false,
    };
  }
}
