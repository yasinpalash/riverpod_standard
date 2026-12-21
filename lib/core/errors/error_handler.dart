import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/errors/exceptions.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/http_status_mapper.dart';
import 'package:riverpod_standard/core/logging/logging.dart';
import 'package:riverpod_standard/core/network/api_response_parser.dart';
import 'package:riverpod_standard/core/result/either.dart';

mixin ErrorHandler {
  Future<Either<AppException, T>> handleException<T>(
    Future<Response<dynamic>> Function() handler, {
    String endpoint = '',
    required JsonParser<T> parser,
    bool unwrapEnvelope = false,
  }) async {
    try {
      final res = await handler();
      final parsed = ApiResponseParser.parse<T>(
        res,
        parser: parser,
        unwrapEnvelope: unwrapEnvelope,
      );
      return Right(parsed);
    } catch (e, stackTrace) {
      final exception = _toException(e, endpoint);
      // Summary only: the raw exception can carry URLs and request data.
      AppLogger.warning(
        'Request failed at $endpoint (${exception.code.name}, '
        'status ${exception.statusCode})',
        stackTrace: stackTrace,
      );
      return Left(exception);
    }
  }

  AppException _toException(Object e, String endpoint) {
    if (e is AppException) {
      return AppException(
        message: e.message,
        statusCode: e.statusCode,
        identifier: '${e.identifier}\nat $endpoint',
        code: e.code,
      );
    }
    if (e is DioException) {
      final inner = e.error;
      if (inner is AppException) {
        return AppException(
          message: inner.message,
          statusCode: inner.statusCode,
          identifier: '${inner.identifier}\nat $endpoint',
          code: inner.code,
        );
      }
      final status = e.response?.statusCode;
      final code = switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => FailureCode.timeout,
        DioExceptionType.connectionError => FailureCode.noConnection,
        DioExceptionType.cancel => FailureCode.cancelled,
        _ => HttpStatusMapper.toCode(status),
      };
      final data = e.response?.data;
      final serverMessage =
          data is Map<String, dynamic> ? data['message']?.toString() : null;
      return AppException(
        message: serverMessage ?? '',
        statusCode: status ?? 0,
        identifier: 'DioException ${e.message}\nat $endpoint',
        code: code,
      );
    }
    return AppException(
      code: FailureCode.unknown,
      identifier: 'Unknown error $e\nat $endpoint',
    );
  }
}
