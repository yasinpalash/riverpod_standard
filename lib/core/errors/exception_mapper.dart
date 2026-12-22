import 'package:neos_finance/core/errors/exceptions.dart';
import 'package:neos_finance/core/errors/failure_code.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/result/either.dart';
import 'package:neos_finance/core/typedefs/typedefs.dart';

/// Maps data-layer exceptions to domain [Failure]s. Used by repository impls.
class ExceptionMapper {
  const ExceptionMapper._();

  static Failure toFailure(Object error) {
    if (error is Failure) return error;
    if (error is AppException) {
      return Failure(
        code: error.code,
        statusCode: error.statusCode,
        serverMessage: error.message.isEmpty ? null : error.message,
        identifier: error.identifier,
      );
    }
    return Failure(
      code: FailureCode.unknown,
      identifier: 'Unknown error $error',
    );
  }

  /// Runs [action], returning its value or the mapped [Failure].
  static ResultFuture<T> guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } catch (e) {
      return Left(toFailure(e));
    }
  }
}
