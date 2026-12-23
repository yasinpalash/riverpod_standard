import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @searchHere.
  ///
  /// In en, this message translates to:
  /// **'Search here'**
  String get searchHere;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @badRequestError.
  ///
  /// In en, this message translates to:
  /// **'The request could not be processed'**
  String get badRequestError;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please login again.'**
  String get sessionExpired;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get splashLoading;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this resource'**
  String get accessDenied;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found'**
  String get notFoundError;

  /// No description provided for @conflictError.
  ///
  /// In en, this message translates to:
  /// **'This item was changed elsewhere. Refresh and try again.'**
  String get conflictError;

  /// No description provided for @validationError.
  ///
  /// In en, this message translates to:
  /// **'Please check the entered details'**
  String get validationError;

  /// No description provided for @rateLimitedError.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a moment and try again.'**
  String get rateLimitedError;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Try again.'**
  String get requestTimedOut;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get serverError;

  /// No description provided for @unableToSaveSession.
  ///
  /// In en, this message translates to:
  /// **'Unable to save your session'**
  String get unableToSaveSession;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled'**
  String get requestCancelled;

  /// No description provided for @unknownErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get unknownErrorOccurred;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get noInternetConnection;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noMoreProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No more products available'**
  String get noMoreProductsAvailable;

  /// No description provided for @tryDifferentSearchKeyword.
  ///
  /// In en, this message translates to:
  /// **'Try a different search keyword.'**
  String get tryDifferentSearchKeyword;

  /// No description provided for @refreshListAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Refresh the list and try again.'**
  String get refreshListAndTryAgain;

  /// No description provided for @failedToParseLoginResponse.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse login response'**
  String get failedToParseLoginResponse;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @myDocs.
  ///
  /// In en, this message translates to:
  /// **'My docs'**
  String get myDocs;

  /// No description provided for @lookup.
  ///
  /// In en, this message translates to:
  /// **'Lookup'**
  String get lookup;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This section is being built.'**
  String get comingSoonMessage;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline.'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Decisions need a connection.'**
  String get offlineMessage;

  /// No description provided for @offlineShowingCached.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing the inbox from {time}.'**
  String offlineShowingCached(String time);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Approvals on the go'**
  String get splashTagline;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Neoscoder'**
  String get companyName;

  /// No description provided for @splashFooter.
  ///
  /// In en, this message translates to:
  /// **'{company} · v{version}'**
  String splashFooter(String company, String version);

  /// No description provided for @lineListShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more items'**
  String lineListShowMore(int count);

  /// No description provided for @offlineScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineScreenTitle;

  /// No description provided for @offlineScreenMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection. Approvals need a live connection so a decision is never half-sent. We\'ll retry automatically.'**
  String get offlineScreenMessage;

  /// No description provided for @offlineTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get offlineTryAgain;

  /// No description provided for @offlineViewCached.
  ///
  /// In en, this message translates to:
  /// **'View cached inbox (read-only)'**
  String get offlineViewCached;

  /// No description provided for @offlineNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent while you are offline.'**
  String get offlineNothingSent;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve documents and look up company data on the go.'**
  String get signInSubtitle;

  /// No description provided for @workEmail.
  ///
  /// In en, this message translates to:
  /// **'Work email'**
  String get workEmail;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @homeAllUnits.
  ///
  /// In en, this message translates to:
  /// **'All operating units'**
  String get homeAllUnits;

  /// No description provided for @homeWaitingForDecision.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision'**
  String get homeWaitingForDecision;

  /// No description provided for @homeOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest: {days, plural, =1{1 day} other{{days} days}} · {documentNo}'**
  String homeOldest(int days, String documentNo);

  /// No description provided for @homeAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get homeAllCaughtUp;

  /// No description provided for @homeOpenInbox.
  ///
  /// In en, this message translates to:
  /// **'Open inbox'**
  String get homeOpenInbox;

  /// No description provided for @homePendingByType.
  ///
  /// In en, this message translates to:
  /// **'Pending by type'**
  String get homePendingByType;

  /// No description provided for @homeReturnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Returned to you'**
  String get homeReturnedTitle;

  /// No description provided for @homeReturnedMessage.
  ///
  /// In en, this message translates to:
  /// **'{others, plural, =0{{documentNo} needs changes} other{{documentNo} and {others} more need changes}}'**
  String homeReturnedMessage(int others, String documentNo);

  /// No description provided for @homeRecentDecisions.
  ///
  /// In en, this message translates to:
  /// **'Your recent decisions'**
  String get homeRecentDecisions;

  /// No description provided for @homeNoDecisions.
  ///
  /// In en, this message translates to:
  /// **'Your decisions will show here.'**
  String get homeNoDecisions;

  /// No description provided for @homeQuickLookups.
  ///
  /// In en, this message translates to:
  /// **'Quick lookups'**
  String get homeQuickLookups;

  /// No description provided for @lookupAccountBalance.
  ///
  /// In en, this message translates to:
  /// **'Account balance'**
  String get lookupAccountBalance;

  /// No description provided for @lookupStockOnHand.
  ///
  /// In en, this message translates to:
  /// **'Stock on hand'**
  String get lookupStockOnHand;

  /// No description provided for @lookupSupplierDue.
  ///
  /// In en, this message translates to:
  /// **'Supplier due'**
  String get lookupSupplierDue;

  /// No description provided for @decidedToday.
  ///
  /// In en, this message translates to:
  /// **'today {time}'**
  String decidedToday(String time);

  /// No description provided for @decidedYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get decidedYesterday;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, new items'**
  String get notificationsUnread;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @inboxAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxAll;

  /// No description provided for @inboxFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get inboxFilter;

  /// No description provided for @inboxFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Filter, on'**
  String get inboxFilterActive;

  /// No description provided for @inboxReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get inboxReset;

  /// No description provided for @inboxUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String inboxUpdated(String time);

  /// No description provided for @inboxAge.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{1 day} other{{days} days}}'**
  String inboxAge(int days);

  /// No description provided for @inboxLevel.
  ///
  /// In en, this message translates to:
  /// **'L{level} of {total}'**
  String inboxLevel(int level, int total);

  /// No description provided for @inboxLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String inboxLines(int count);

  /// No description provided for @inboxSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{requester} · submitted {date}'**
  String inboxSubmitted(String requester, String date);

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for you.'**
  String get inboxEmpty;

  /// No description provided for @inboxEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'New documents show here when they need your decision.'**
  String get inboxEmptyHint;

  /// No description provided for @inboxNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No documents match'**
  String get inboxNoMatch;

  /// No description provided for @inboxNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Change or reset the filter to see more.'**
  String get inboxNoMatchHint;

  /// No description provided for @inboxResetFilter.
  ///
  /// In en, this message translates to:
  /// **'Reset filter'**
  String get inboxResetFilter;

  /// No description provided for @inboxDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get inboxDocumentType;

  /// No description provided for @inboxTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Only types you can approve.'**
  String get inboxTypesHint;

  /// No description provided for @inboxOperatingUnit.
  ///
  /// In en, this message translates to:
  /// **'Operating unit'**
  String get inboxOperatingUnit;

  /// No description provided for @inboxSubmittedFrom.
  ///
  /// In en, this message translates to:
  /// **'Submitted from'**
  String get inboxSubmittedFrom;

  /// No description provided for @inboxSubmittedTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get inboxSubmittedTo;

  /// No description provided for @inboxAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get inboxAnyDate;

  /// No description provided for @inboxToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inboxToday;

  /// No description provided for @inboxSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get inboxSort;

  /// No description provided for @inboxSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get inboxSortOldest;

  /// No description provided for @inboxSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get inboxSortNewest;

  /// No description provided for @inboxSortAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest amount'**
  String get inboxSortAmount;

  /// No description provided for @inboxShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 document} other{Show {count} documents}}'**
  String inboxShow(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
