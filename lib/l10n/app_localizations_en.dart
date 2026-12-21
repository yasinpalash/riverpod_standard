// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Test-Driven Development';

  @override
  String get home => 'Home';

  @override
  String get login => 'Login';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get searchHere => 'Search here';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Login to continue your journey';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get badRequestError => 'The request could not be processed';

  @override
  String get sessionExpired => 'Your session has expired. Please login again.';

  @override
  String get invalidCredentials => 'Incorrect username or password';

  @override
  String get splashLoading => 'Loading...';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goBack => 'Go back';

  @override
  String get accessDenied => 'You do not have access to this resource';

  @override
  String get notFoundError => 'The requested item was not found';

  @override
  String get conflictError =>
      'This item was changed elsewhere. Refresh and try again.';

  @override
  String get validationError => 'Please check the entered details';

  @override
  String get rateLimitedError =>
      'Too many requests. Please wait a moment and try again.';

  @override
  String get requestTimedOut => 'The request timed out. Try again.';

  @override
  String get serverError => 'Server error. Please try again later.';

  @override
  String get unableToSaveSession => 'Unable to save your session';

  @override
  String get requestCancelled => 'The request was cancelled';

  @override
  String get unknownErrorOccurred => 'Unknown error occurred';

  @override
  String get noInternetConnection =>
      'Please check your internet connection and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get noMoreProductsAvailable => 'No more products available';

  @override
  String get tryDifferentSearchKeyword => 'Try a different search keyword.';

  @override
  String get refreshListAndTryAgain => 'Refresh the list and try again.';

  @override
  String get failedToParseLoginResponse => 'Failed to parse login response';
}
