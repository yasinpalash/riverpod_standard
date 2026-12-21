import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/l10n/app_localizations.dart';

export 'package:riverpod_standard/l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension FailureL10n on AppLocalizations {
  /// Text safe to show to users, chosen only by `failure.code`. Backend text
  /// (`serverMessage`) is never shown: it can expose internals and is not
  /// localized.
  String failureMessage(Failure failure) => switch (failure.code) {
    FailureCode.badRequest => badRequestError,
    FailureCode.unauthorized => sessionExpired,
    FailureCode.invalidCredentials => invalidCredentials,
    FailureCode.forbidden => accessDenied,
    FailureCode.notFound => notFoundError,
    FailureCode.conflict => conflictError,
    FailureCode.validation => validationError,
    FailureCode.rateLimited => rateLimitedError,
    FailureCode.timeout => requestTimedOut,
    FailureCode.server => serverError,
    FailureCode.noConnection => noInternetConnection,
    FailureCode.cache => unableToSaveSession,
    FailureCode.cancelled => requestCancelled,
    FailureCode.unknown => somethingWentWrong,
  };

  String networkEventMessage(NetworkEventType type) => switch (type) {
    NetworkEventType.unauthorized => sessionExpired,
    NetworkEventType.serverError => serverError,
  };
}
