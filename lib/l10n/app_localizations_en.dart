// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get password => 'Password';

  @override
  String get searchHere => 'Search here';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get badRequestError => 'The request could not be processed';

  @override
  String get sessionExpired => 'Your session has expired. Please login again.';

  @override
  String get invalidCredentials => 'Email or password is incorrect.';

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

  @override
  String get inbox => 'Inbox';

  @override
  String get myDocs => 'My docs';

  @override
  String get lookup => 'Lookup';

  @override
  String get more => 'More';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonMessage => 'This section is being built.';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get logout => 'Log out';

  @override
  String get offlineTitle => 'You\'re offline.';

  @override
  String get offlineMessage => 'Decisions need a connection.';

  @override
  String offlineShowingCached(String time) {
    return 'You\'re offline. Showing the inbox from $time.';
  }

  @override
  String get splashTagline => 'Approvals on the go';

  @override
  String get companyName => 'Neoscoder';

  @override
  String splashFooter(String company, String version) {
    return '$company · v$version';
  }

  @override
  String lineListShowMore(int count) {
    return 'Show $count more items';
  }

  @override
  String get offlineScreenTitle => 'You\'re offline';

  @override
  String get offlineScreenMessage =>
      'Check your connection. Approvals need a live connection so a decision is never half-sent. We\'ll retry automatically.';

  @override
  String get offlineTryAgain => 'Try again';

  @override
  String get offlineViewCached => 'View cached inbox (read-only)';

  @override
  String get offlineNothingSent => 'Nothing is sent while you are offline.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Approve documents and look up company data on the go.';

  @override
  String get workEmail => 'Work email';

  @override
  String get signIn => 'Sign in';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }
}
