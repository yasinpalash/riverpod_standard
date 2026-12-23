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

  @override
  String get homeAllUnits => 'All operating units';

  @override
  String get homeWaitingForDecision => 'Waiting for your decision';

  @override
  String homeOldest(int days, String documentNo) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Oldest: $_temp0 · $documentNo';
  }

  @override
  String get homeAllCaughtUp => 'You\'re all caught up';

  @override
  String get homeOpenInbox => 'Open inbox';

  @override
  String get homePendingByType => 'Pending by type';

  @override
  String get homeReturnedTitle => 'Returned to you';

  @override
  String homeReturnedMessage(int others, String documentNo) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$documentNo and $others more need changes',
      zero: '$documentNo needs changes',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentDecisions => 'Your recent decisions';

  @override
  String get homeNoDecisions => 'Your decisions will show here.';

  @override
  String get homeQuickLookups => 'Quick lookups';

  @override
  String get lookupAccountBalance => 'Account balance';

  @override
  String get lookupStockOnHand => 'Stock on hand';

  @override
  String get lookupSupplierDue => 'Supplier due';

  @override
  String decidedToday(String time) {
    return 'today $time';
  }

  @override
  String get decidedYesterday => 'yesterday';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsUnread => 'Notifications, new items';

  @override
  String get loading => 'Loading';

  @override
  String get inboxAll => 'All';

  @override
  String get inboxFilter => 'Filter';

  @override
  String get inboxFilterActive => 'Filter, on';

  @override
  String get inboxReset => 'Reset';

  @override
  String inboxUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String inboxAge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String inboxLevel(int level, int total) {
    return 'L$level of $total';
  }

  @override
  String inboxLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String inboxSubmitted(String requester, String date) {
    return '$requester · submitted $date';
  }

  @override
  String get inboxEmpty => 'Nothing waiting for you.';

  @override
  String get inboxEmptyHint =>
      'New documents show here when they need your decision.';

  @override
  String get inboxNoMatch => 'No documents match';

  @override
  String get inboxNoMatchHint => 'Change or reset the filter to see more.';

  @override
  String get inboxResetFilter => 'Reset filter';

  @override
  String get inboxDocumentType => 'Document type';

  @override
  String get inboxTypesHint => 'Only types you can approve.';

  @override
  String get inboxOperatingUnit => 'Operating unit';

  @override
  String get inboxSubmittedFrom => 'Submitted from';

  @override
  String get inboxSubmittedTo => 'To';

  @override
  String get inboxAnyDate => 'Any date';

  @override
  String get inboxToday => 'Today';

  @override
  String get inboxSort => 'Sort';

  @override
  String get inboxSortOldest => 'Oldest first';

  @override
  String get inboxSortNewest => 'Newest';

  @override
  String get inboxSortAmount => 'Highest amount';

  @override
  String inboxShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count documents',
      one: 'Show 1 document',
    );
    return '$_temp0';
  }
}
