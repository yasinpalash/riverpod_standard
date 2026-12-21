import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/auth/token_store.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/errors/error_handler.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/network/api_response_parser.dart';
import 'package:riverpod_standard/core/network/api_service.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';
import 'package:riverpod_standard/core/network/interceptors/auth_interceptor.dart';
import 'package:riverpod_standard/core/network/interceptors/connectivity_interceptor.dart';
import 'package:riverpod_standard/core/network/interceptors/global_error_interceptor.dart';
import 'package:riverpod_standard/core/network/interceptors/redacted_log_interceptor.dart';
import 'package:riverpod_standard/core/network/interceptors/retry_interceptor.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/core/services/connectivity_service.dart';
import 'package:riverpod_standard/core/network/token_refresher.dart';

class ApiClient with ErrorHandler implements ApiService {
  ApiClient({
    required this.baseUrl,
    required bool enableLogging,
    required Duration connectTimeout,
    required Duration receiveTimeout,
    required ConnectivityService connectivityService,
    required TokenStore tokenStore,
    required NetworkEventBus networkEventBus,
    required ErrorReporter errorReporter,
    Dio? dio,
  }) : dio = dio ?? Dio() {
    this.dio.options = BaseOptions(
      baseUrl: baseUrl,
      headers: headers,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    );

    // Order matters: errors flow through interceptors in this order, so auth
    // refresh and retry resolve a failure before the global handler sees it.
    this.dio.interceptors.addAll([
      ConnectivityInterceptor(connectivityService),
      AuthInterceptor(
        tokenStore: tokenStore,
        dio: this.dio,
        refresher: TokenRefresher(
          tokenStore: tokenStore,
          dio: Dio(
            BaseOptions(
              baseUrl: baseUrl,
              headers: headers,
              connectTimeout: connectTimeout,
              receiveTimeout: receiveTimeout,
            ),
          ),
        ),
      ),
      RetryInterceptor(dio: this.dio),
      GlobalErrorInterceptor(
        eventBus: networkEventBus,
        errorReporter: errorReporter,
      ),
      if (enableLogging) RedactedLogInterceptor(),
    ]);
  }

  final Dio dio;

  @override
  final String baseUrl;

  @override
  Map<String, Object> get headers => {
    ApiConstants.acceptHeader: ApiConstants.jsonMimeType,
    ApiConstants.contentTypeHeader: ApiConstants.jsonMimeType,
  };

  Future<Either<AppException, T>> _request<T>(
    String method,
    String endpoint, {
    required JsonParser<T> parser,
    required bool unwrapEnvelope,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    ApiProgressCallback? onSendProgress,
    ApiProgressCallback? onReceiveProgress,
  }) {
    return handleException<T>(
      () => dio.request<dynamic>(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
        options: Options(method: method),
      ),
      endpoint: endpoint,
      parser: parser,
      unwrapEnvelope: unwrapEnvelope,
    );
  }

  @override
  Future<Either<AppException, T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'GET',
    endpoint,
    queryParameters: queryParameters,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'POST',
    endpoint,
    data: data,
    queryParameters: queryParameters,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'PUT',
    endpoint,
    data: data,
    queryParameters: queryParameters,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'PATCH',
    endpoint,
    data: data,
    queryParameters: queryParameters,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'DELETE',
    endpoint,
    data: data,
    queryParameters: queryParameters,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, T>> upload<T>(
    String endpoint, {
    required dynamic data,
    Map<String, dynamic>? queryParameters,
    ApiProgressCallback? onSendProgress,
    ApiProgressCallback? onReceiveProgress,
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) => _request(
    'POST',
    endpoint,
    data: data,
    queryParameters: queryParameters,
    onSendProgress: onSendProgress,
    onReceiveProgress: onReceiveProgress,
    parser: parser,
    unwrapEnvelope: unwrapEnvelope,
  );

  @override
  Future<Either<AppException, String>> download(
    String endpoint, {
    required String savePath,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    ApiProgressCallback? onReceiveProgress,
  }) {
    return handleException<String>(
      () => dio.download(
        endpoint,
        savePath,
        data: data,
        queryParameters: queryParameters,
        onReceiveProgress: onReceiveProgress,
      ),
      endpoint: endpoint,
      parser: (_) => savePath,
    );
  }
}
