import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';

extension FailureMessage on Failure {
  /// Text safe to show to users, chosen only by [code]. Backend text
  /// (`serverMessage`) is never shown: it can expose internals and is not
  /// localized.
  String get userMessage => switch (code) {
    FailureCode.badRequest => AppStrings.badRequestError,
    FailureCode.unauthorized => AppStrings.sessionExpired,
    FailureCode.invalidCredentials => AppStrings.invalidCredentials,
    FailureCode.forbidden => AppStrings.accessDenied,
    FailureCode.notFound => AppStrings.notFoundError,
    FailureCode.conflict => AppStrings.conflictError,
    FailureCode.validation => AppStrings.validationError,
    FailureCode.rateLimited => AppStrings.rateLimitedError,
    FailureCode.timeout => AppStrings.requestTimedOut,
    FailureCode.server => AppStrings.serverError,
    FailureCode.noConnection => AppStrings.noInternetConnection,
    FailureCode.cache => AppStrings.unableToSaveSession,
    FailureCode.cancelled => AppStrings.requestCancelled,
    FailureCode.unknown => AppStrings.somethingWentWrong,
  };
}
