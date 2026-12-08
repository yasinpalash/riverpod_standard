import 'package:riverpod_standard/core/errors/failure_code.dart';

/// The only place HTTP status numbers become a [FailureCode].
class HttpStatusMapper {
  const HttpStatusMapper._();

  static FailureCode toCode(int? statusCode) {
    if (statusCode == null) return FailureCode.unknown;
    if (statusCode >= 500) return FailureCode.server;
    return switch (statusCode) {
      400 => FailureCode.badRequest,
      401 => FailureCode.unauthorized,
      403 => FailureCode.forbidden,
      404 => FailureCode.notFound,
      408 => FailureCode.timeout,
      409 => FailureCode.conflict,
      422 => FailureCode.validation,
      429 => FailureCode.rateLimited,
      _ => FailureCode.unknown,
    };
  }
}
