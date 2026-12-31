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
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Fox Passport'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'Hint: any email + password of 6+ chars'**
  String get loginHint;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @tickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get tickets;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passport;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @homeNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String homeNotificationsUnread(int count);

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsTabAll;

  /// No description provided for @notificationsTabInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get notificationsTabInvitations;

  /// No description provided for @notificationsTabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get notificationsTabBookings;

  /// No description provided for @notificationsTabPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get notificationsTabPayments;

  /// No description provided for @notificationsTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notificationsTabMessages;

  /// No description provided for @notificationsTabSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get notificationsTabSocial;

  /// No description provided for @notificationsTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get notificationsTabAccount;

  /// No description provided for @notificationsEmptyInTab.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {tab} yet.'**
  String notificationsEmptyInTab(String tab);

  /// No description provided for @notificationsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update your notifications. Try again.'**
  String get notificationsUpdateFailed;

  /// No description provided for @notificationsRemovedFromEvent.
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer on this event\'s guest list.'**
  String get notificationsRemovedFromEvent;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @authWordmark.
  ///
  /// In en, this message translates to:
  /// **'FoxPassport'**
  String get authWordmark;

  /// No description provided for @authEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailAddress;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get authContinueWithFacebook;

  /// No description provided for @welcomeCarouselLabel.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FoxPassport'**
  String get welcomeCarouselLabel;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a free account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get welcomeHaveAccountPrompt;

  /// No description provided for @welcomeLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get welcomeLogIn;

  /// No description provided for @welcome1Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'FoxPassport'**
  String get welcome1Eyebrow;

  /// No description provided for @welcome1Headline.
  ///
  /// In en, this message translates to:
  /// **'Plan any\noccasion'**
  String get welcome1Headline;

  /// No description provided for @welcome1Body.
  ///
  /// In en, this message translates to:
  /// **'Weddings, birthdays, corporate nights and nights out: book the venue, the gear and the crew in one app.'**
  String get welcome1Body;

  /// No description provided for @welcome2Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get welcome2Eyebrow;

  /// No description provided for @welcome2Headline.
  ///
  /// In en, this message translates to:
  /// **'What\'s on\nnear you'**
  String get welcome2Headline;

  /// No description provided for @welcome2Body.
  ///
  /// In en, this message translates to:
  /// **'Tokyo, Paris, New York or your own city: events this week and venues free on your date, wherever you are.'**
  String get welcome2Body;

  /// No description provided for @welcome3Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your passport'**
  String get welcome3Eyebrow;

  /// No description provided for @welcome3Headline.
  ///
  /// In en, this message translates to:
  /// **'Tickets and\nstamps'**
  String get welcome3Headline;

  /// No description provided for @welcome3Body.
  ///
  /// In en, this message translates to:
  /// **'Your ticket works offline at the door, and every event adds a stamp. Want to earn? Apply as a Foxer.'**
  String get welcome3Body;

  /// No description provided for @welcomeArtBirthdayName.
  ///
  /// In en, this message translates to:
  /// **'Kai turns'**
  String get welcomeArtBirthdayName;

  /// No description provided for @welcomeArtBirthdayAge.
  ///
  /// In en, this message translates to:
  /// **'30'**
  String get welcomeArtBirthdayAge;

  /// No description provided for @welcomeArtBirthdayWhen.
  ///
  /// In en, this message translates to:
  /// **'Sat · 8 PM'**
  String get welcomeArtBirthdayWhen;

  /// No description provided for @welcomeArtWeddingFamilies.
  ///
  /// In en, this message translates to:
  /// **'Together with\ntheir families'**
  String get welcomeArtWeddingFamilies;

  /// No description provided for @welcomeArtWeddingFirst.
  ///
  /// In en, this message translates to:
  /// **'Ana'**
  String get welcomeArtWeddingFirst;

  /// No description provided for @welcomeArtWeddingSecond.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get welcomeArtWeddingSecond;

  /// No description provided for @welcomeArtWeddingDate.
  ///
  /// In en, this message translates to:
  /// **'15 · 11 · 2026'**
  String get welcomeArtWeddingDate;

  /// No description provided for @welcomeArtWeddingPlace.
  ///
  /// In en, this message translates to:
  /// **'Lisbon'**
  String get welcomeArtWeddingPlace;

  /// No description provided for @welcomeArtBadgeEvent.
  ///
  /// In en, this message translates to:
  /// **'FoxCon \'26'**
  String get welcomeArtBadgeEvent;

  /// No description provided for @welcomeArtBadgeRole.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get welcomeArtBadgeRole;

  /// No description provided for @welcomeArtBadgeName.
  ///
  /// In en, this message translates to:
  /// **'Rae Cruz'**
  String get welcomeArtBadgeName;

  /// No description provided for @welcomeArtWristband.
  ///
  /// In en, this message translates to:
  /// **'VIP · Rooftop · 08.11'**
  String get welcomeArtWristband;

  /// No description provided for @welcomeVerified.
  ///
  /// In en, this message translates to:
  /// **'Every Foxer is verified'**
  String get welcomeVerified;

  /// No description provided for @welcomeBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s on'**
  String get welcomeBoardTitle;

  /// No description provided for @welcomeBoardWhen.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get welcomeBoardWhen;

  /// No description provided for @welcomeBoardLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Local {time}'**
  String welcomeBoardLocalTime(String time);

  /// No description provided for @welcomeBoardColCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get welcomeBoardColCity;

  /// No description provided for @welcomeBoardColEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get welcomeBoardColEvent;

  /// No description provided for @welcomeBoardColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get welcomeBoardColStatus;

  /// No description provided for @welcomeBoardLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get welcomeBoardLive;

  /// No description provided for @welcomeBoardFewLeft.
  ///
  /// In en, this message translates to:
  /// **'Few left'**
  String get welcomeBoardFewLeft;

  /// No description provided for @welcomeBoardTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get welcomeBoardTonight;

  /// No description provided for @welcomeBoardSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get welcomeBoardSat;

  /// No description provided for @welcomeBoardSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get welcomeBoardSun;

  /// No description provided for @welcomeBoardCity1.
  ///
  /// In en, this message translates to:
  /// **'Tokyo'**
  String get welcomeBoardCity1;

  /// No description provided for @welcomeBoardEvent1.
  ///
  /// In en, this message translates to:
  /// **'Jazz night'**
  String get welcomeBoardEvent1;

  /// No description provided for @welcomeBoardCity2.
  ///
  /// In en, this message translates to:
  /// **'Paris'**
  String get welcomeBoardCity2;

  /// No description provided for @welcomeBoardEvent2.
  ///
  /// In en, this message translates to:
  /// **'Gala dinner'**
  String get welcomeBoardEvent2;

  /// No description provided for @welcomeBoardCity3.
  ///
  /// In en, this message translates to:
  /// **'New York'**
  String get welcomeBoardCity3;

  /// No description provided for @welcomeBoardEvent3.
  ///
  /// In en, this message translates to:
  /// **'Rooftop DJ'**
  String get welcomeBoardEvent3;

  /// No description provided for @welcomeBoardCity4.
  ///
  /// In en, this message translates to:
  /// **'Malé'**
  String get welcomeBoardCity4;

  /// No description provided for @welcomeBoardEvent4.
  ///
  /// In en, this message translates to:
  /// **'Beach party'**
  String get welcomeBoardEvent4;

  /// No description provided for @welcomeBoardCity5.
  ///
  /// In en, this message translates to:
  /// **'Manila'**
  String get welcomeBoardCity5;

  /// No description provided for @welcomeBoardEvent5.
  ///
  /// In en, this message translates to:
  /// **'Food market'**
  String get welcomeBoardEvent5;

  /// No description provided for @welcomeBoardCity6.
  ///
  /// In en, this message translates to:
  /// **'Lisbon'**
  String get welcomeBoardCity6;

  /// No description provided for @welcomeBoardEvent6.
  ///
  /// In en, this message translates to:
  /// **'Fado night'**
  String get welcomeBoardEvent6;

  /// No description provided for @welcomeBoardCity7.
  ///
  /// In en, this message translates to:
  /// **'Seoul'**
  String get welcomeBoardCity7;

  /// No description provided for @welcomeBoardEvent7.
  ///
  /// In en, this message translates to:
  /// **'K-pop live'**
  String get welcomeBoardEvent7;

  /// No description provided for @welcomeBoardCity8.
  ///
  /// In en, this message translates to:
  /// **'Berlin'**
  String get welcomeBoardCity8;

  /// No description provided for @welcomeBoardEvent8.
  ///
  /// In en, this message translates to:
  /// **'Techno set'**
  String get welcomeBoardEvent8;

  /// No description provided for @welcomeBoardCity9.
  ///
  /// In en, this message translates to:
  /// **'Sydney'**
  String get welcomeBoardCity9;

  /// No description provided for @welcomeBoardEvent9.
  ///
  /// In en, this message translates to:
  /// **'Harbour gig'**
  String get welcomeBoardEvent9;

  /// No description provided for @welcomeBoardCity10.
  ///
  /// In en, this message translates to:
  /// **'Rio'**
  String get welcomeBoardCity10;

  /// No description provided for @welcomeBoardEvent10.
  ///
  /// In en, this message translates to:
  /// **'Samba night'**
  String get welcomeBoardEvent10;

  /// No description provided for @welcomePassportHeader.
  ///
  /// In en, this message translates to:
  /// **'Visas · Stamps'**
  String get welcomePassportHeader;

  /// No description provided for @welcomePassportMicro.
  ///
  /// In en, this message translates to:
  /// **'Republic of Foxers'**
  String get welcomePassportMicro;

  /// No description provided for @welcomeStamp1Code.
  ///
  /// In en, this message translates to:
  /// **'TYO'**
  String get welcomeStamp1Code;

  /// No description provided for @welcomeStamp1Ring.
  ///
  /// In en, this message translates to:
  /// **'Republic of Foxers ★ Tokyo ★ Entry ★'**
  String get welcomeStamp1Ring;

  /// No description provided for @welcomeStamp1Date.
  ///
  /// In en, this message translates to:
  /// **'14 Oct 2026'**
  String get welcomeStamp1Date;

  /// No description provided for @welcomeStamp2Code.
  ///
  /// In en, this message translates to:
  /// **'Paris'**
  String get welcomeStamp2Code;

  /// No description provided for @welcomeStamp2Kind.
  ///
  /// In en, this message translates to:
  /// **'Entry →'**
  String get welcomeStamp2Kind;

  /// No description provided for @welcomeStamp2Date.
  ///
  /// In en, this message translates to:
  /// **'CDG · 06 Sep 2026'**
  String get welcomeStamp2Date;

  /// No description provided for @welcomeStamp3Code.
  ///
  /// In en, this message translates to:
  /// **'NYC'**
  String get welcomeStamp3Code;

  /// No description provided for @welcomeStamp3Kind.
  ///
  /// In en, this message translates to:
  /// **'★ Arrived ★'**
  String get welcomeStamp3Kind;

  /// No description provided for @welcomeStamp3Date.
  ///
  /// In en, this message translates to:
  /// **'21 Aug 2026'**
  String get welcomeStamp3Date;

  /// No description provided for @welcomeTicketBrand.
  ///
  /// In en, this message translates to:
  /// **'FoxPassport'**
  String get welcomeTicketBrand;

  /// No description provided for @welcomeTicketAdmit.
  ///
  /// In en, this message translates to:
  /// **'Admit 1'**
  String get welcomeTicketAdmit;

  /// No description provided for @welcomeTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Garden Wedding'**
  String get welcomeTicketTitle;

  /// No description provided for @welcomeTicketWhen.
  ///
  /// In en, this message translates to:
  /// **'Sun 15 Nov · 16:00 · Lisbon'**
  String get welcomeTicketWhen;

  /// No description provided for @welcomeTicketOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get welcomeTicketOffline;

  /// No description provided for @authAppleSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple is coming soon.'**
  String get authAppleSoon;

  /// No description provided for @authSocialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google and Facebook sign-in are available in the mobile app.'**
  String get authSocialUnavailable;

  /// No description provided for @authSocialAccountNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This email already has a FoxPassport account that isn\'t verified yet. Sign in with your email and password (or use Forgot password if you don\'t have one) and enter the code we email you, then you can continue with Google or Facebook.'**
  String get authSocialAccountNotLinked;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @registerTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get registerTermsPrefix;

  /// No description provided for @registerTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get registerTermsLink;

  /// No description provided for @registerTermsAnd.
  ///
  /// In en, this message translates to:
  /// **'&'**
  String get registerTermsAnd;

  /// No description provided for @registerPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get registerPrivacyLink;

  /// No description provided for @registerTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of Service and Privacy Policy to continue'**
  String get registerTermsRequired;

  /// No description provided for @registerConsentDocumentVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {status}'**
  String registerConsentDocumentVersion(String version, String status);

  /// No description provided for @registerLegalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The Terms and Privacy Policy open on the FoxPassport web app, which is not configured yet.'**
  String get registerLegalUnavailable;

  /// No description provided for @registerConsentRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Account created, but the acceptance record could not be saved.'**
  String get registerConsentRecordFailed;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off.'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get loginNewHere;

  /// No description provided for @loginCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get loginCreateAccountLink;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Join FoxPassport'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan, book and live your next event.'**
  String get registerSubtitle;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get registerConfirmPassword;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @registerLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get registerLoginLink;

  /// No description provided for @verifyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get verifyHeadline;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}'**
  String verifyBody(String email);

  /// No description provided for @verifyBodyNoEmail.
  ///
  /// In en, this message translates to:
  /// **'We emailed you a 6-digit code.'**
  String get verifyBodyNoEmail;

  /// No description provided for @verifyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verifyCodeHint;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get verifyResend;

  /// Before Resend code can be used again; time is m:ss, as 0:24.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String verifyResendIn(String time);

  /// No description provided for @authEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailPlaceholder;

  /// No description provided for @loginPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get loginPasswordPlaceholder;

  /// No description provided for @loginPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Log in with your new password.'**
  String get loginPasswordUpdated;

  /// No description provided for @registerStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String registerStep(int step, int total);

  /// No description provided for @registerSignUpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get registerSignUpWithGoogle;

  /// No description provided for @registerSignUpWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Facebook'**
  String get registerSignUpWithFacebook;

  /// No description provided for @registerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get registerContinue;

  /// No description provided for @authFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get authFirstName;

  /// No description provided for @authMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name (optional)'**
  String get authMiddleName;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get authLastName;

  /// No description provided for @registerCodeBack.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get registerCodeBack;

  /// No description provided for @registerPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get registerPasswordTitle;

  /// No description provided for @registerPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your bookings and tickets safe.'**
  String get registerPasswordSubtitle;

  /// No description provided for @registerConfirmPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get registerConfirmPlaceholder;

  /// No description provided for @registerButtonHint.
  ///
  /// In en, this message translates to:
  /// **'Turns on when every rule is ticked and both passwords match.'**
  String get registerButtonHint;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'12+ characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleUpper.
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter'**
  String get passwordRuleUpper;

  /// No description provided for @passwordRuleLower.
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter'**
  String get passwordRuleLower;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSymbol.
  ///
  /// In en, this message translates to:
  /// **'A symbol, like ! or #'**
  String get passwordRuleSymbol;

  /// No description provided for @passwordsMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get passwordsMatch;

  /// No description provided for @verifyPasteHint.
  ///
  /// In en, this message translates to:
  /// **'It fills in by itself when you paste it.'**
  String get verifyPasteHint;

  /// No description provided for @verifyWrongEmail.
  ///
  /// In en, this message translates to:
  /// **'Wrong email?'**
  String get verifyWrongEmail;

  /// No description provided for @forgotRemembered.
  ///
  /// In en, this message translates to:
  /// **'Remembered it?'**
  String get forgotRemembered;

  /// No description provided for @forgotBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get forgotBackToLogin;

  /// No description provided for @resetBodyFor.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {email}'**
  String resetBodyFor(String email);

  /// No description provided for @resetDidntGet.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it?'**
  String get resetDidntGet;

  /// No description provided for @forgotHeadline.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotHeadline;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'No worries. We\'ll email you a reset code.'**
  String get forgotBody;

  /// No description provided for @forgotButton.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotButton;

  /// No description provided for @resetHeadline.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetHeadline;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and the code we sent to it.'**
  String get resetBody;

  /// No description provided for @resetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get resetCodeHint;

  /// No description provided for @resetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetNewPassword;

  /// No description provided for @resetConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get resetConfirmPassword;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get resetButton;

  /// No description provided for @resetPasswordHeadline.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get resetPasswordHeadline;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Code checked. Now pick your new password.'**
  String get resetPasswordBody;

  /// No description provided for @resetChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get resetChangeEmail;

  /// No description provided for @onboardingWebNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This opens on the FoxPassport web app, which is not configured yet.'**
  String get onboardingWebNotConfigured;

  /// No description provided for @onboardingFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get onboardingFriend;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, '**
  String get onboardingWelcome;

  /// No description provided for @onboardingBackAgain.
  ///
  /// In en, this message translates to:
  /// **'Back again, '**
  String get onboardingBackAgain;

  /// No description provided for @onboardingProfileSubtitleReturning.
  ///
  /// In en, this message translates to:
  /// **'Update your profile or continue to manage your roles.'**
  String get onboardingProfileSubtitleReturning;

  /// No description provided for @onboardingProfileSubtitleNew.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your profile first.'**
  String get onboardingProfileSubtitleNew;

  /// No description provided for @onboardingDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get onboardingDisplayName;

  /// No description provided for @onboardingDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'How others will see you'**
  String get onboardingDisplayNameHint;

  /// No description provided for @onboardingYourAddress.
  ///
  /// In en, this message translates to:
  /// **'Your address'**
  String get onboardingYourAddress;

  /// No description provided for @onboardingAddressHelp.
  ///
  /// In en, this message translates to:
  /// **'Used to show you events, venues and Foxers near you.'**
  String get onboardingAddressHelp;

  /// No description provided for @onboardingCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get onboardingCountry;

  /// No description provided for @onboardingStateProvince.
  ///
  /// In en, this message translates to:
  /// **'State / Province'**
  String get onboardingStateProvince;

  /// No description provided for @onboardingCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get onboardingCity;

  /// No description provided for @onboardingLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get onboardingLoading;

  /// No description provided for @onboardingSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country…'**
  String get onboardingSelectCountry;

  /// No description provided for @onboardingSearchCountries.
  ///
  /// In en, this message translates to:
  /// **'Search countries…'**
  String get onboardingSearchCountries;

  /// No description provided for @onboardingSelectCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a country first'**
  String get onboardingSelectCountryFirst;

  /// No description provided for @onboardingSelectState.
  ///
  /// In en, this message translates to:
  /// **'Select state…'**
  String get onboardingSelectState;

  /// No description provided for @onboardingNoStates.
  ///
  /// In en, this message translates to:
  /// **'No states here'**
  String get onboardingNoStates;

  /// No description provided for @onboardingSearchStates.
  ///
  /// In en, this message translates to:
  /// **'Search states…'**
  String get onboardingSearchStates;

  /// No description provided for @onboardingSelectStateFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a state first'**
  String get onboardingSelectStateFirst;

  /// No description provided for @onboardingSelectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city…'**
  String get onboardingSelectCity;

  /// No description provided for @onboardingSearchCities.
  ///
  /// In en, this message translates to:
  /// **'Search cities…'**
  String get onboardingSearchCities;

  /// No description provided for @onboardingSelectCityFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a city first'**
  String get onboardingSelectCityFirst;

  /// No description provided for @onboardingDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get onboardingDistrict;

  /// No description provided for @onboardingBarangay.
  ///
  /// In en, this message translates to:
  /// **'Barangay'**
  String get onboardingBarangay;

  /// No description provided for @onboardingOptional.
  ///
  /// In en, this message translates to:
  /// **'— optional'**
  String get onboardingOptional;

  /// No description provided for @onboardingYourDistrict.
  ///
  /// In en, this message translates to:
  /// **'Your {label}'**
  String onboardingYourDistrict(String label);

  /// No description provided for @onboardingAddMissing.
  ///
  /// In en, this message translates to:
  /// **'Add your {fields} to continue.'**
  String onboardingAddMissing(String fields);

  /// No description provided for @onboardingFieldName.
  ///
  /// In en, this message translates to:
  /// **'display name'**
  String get onboardingFieldName;

  /// No description provided for @onboardingFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'country'**
  String get onboardingFieldCountry;

  /// No description provided for @onboardingFieldCity.
  ///
  /// In en, this message translates to:
  /// **'city'**
  String get onboardingFieldCity;

  /// No description provided for @onboardingSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get onboardingSaving;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingIntentTitle.
  ///
  /// In en, this message translates to:
  /// **'What brings you here?'**
  String get onboardingIntentTitle;

  /// No description provided for @onboardingIntentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you plan to use FoxPassport.'**
  String get onboardingIntentSubtitle;

  /// No description provided for @onboardingIntentBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Events'**
  String get onboardingIntentBookTitle;

  /// No description provided for @onboardingIntentBookBody.
  ///
  /// In en, this message translates to:
  /// **'Browse foxers, venues, and services to create your perfect event.'**
  String get onboardingIntentBookBody;

  /// No description provided for @onboardingIntentFoxerTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a Foxer'**
  String get onboardingIntentFoxerTitle;

  /// No description provided for @onboardingIntentFoxerBody.
  ///
  /// In en, this message translates to:
  /// **'Offer services, rent gear, list venues, or create events professionally.'**
  String get onboardingIntentFoxerBody;

  /// No description provided for @onboardingIntentBothTitle.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get onboardingIntentBothTitle;

  /// No description provided for @onboardingIntentBothBody.
  ///
  /// In en, this message translates to:
  /// **'Book events and apply to become a Foxer in the ecosystem.'**
  String get onboardingIntentBothBody;

  /// No description provided for @onboardingRolesTitleHeld.
  ///
  /// In en, this message translates to:
  /// **'Your roles'**
  String get onboardingRolesTitleHeld;

  /// No description provided for @onboardingRolesTitlePending.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get onboardingRolesTitlePending;

  /// No description provided for @onboardingRolesTitleChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose your role'**
  String get onboardingRolesTitleChoose;

  /// No description provided for @onboardingRolesSubtitleHeld.
  ///
  /// In en, this message translates to:
  /// **'Active roles are shown below. Apply for additional roles anytime.'**
  String get onboardingRolesSubtitleHeld;

  /// No description provided for @onboardingRolesSubtitlePending.
  ///
  /// In en, this message translates to:
  /// **'We\'re reviewing your application. You\'ll be notified once approved.'**
  String get onboardingRolesSubtitlePending;

  /// No description provided for @onboardingRolesSubtitleChoose.
  ///
  /// In en, this message translates to:
  /// **'Select how you want to contribute. You can hold multiple roles over time.'**
  String get onboardingRolesSubtitleChoose;

  /// No description provided for @onboardingFinishDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to Dashboard'**
  String get onboardingFinishDashboard;

  /// No description provided for @onboardingFinishHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get onboardingFinishHome;

  /// No description provided for @onboardingFinishSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingFinishSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingStepProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get onboardingStepProfile;

  /// No description provided for @onboardingStepInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get onboardingStepInterests;

  /// No description provided for @onboardingStepRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get onboardingStepRoles;

  /// No description provided for @onboardingStepSemantic.
  ///
  /// In en, this message translates to:
  /// **'Step {number}: {label}'**
  String onboardingStepSemantic(int number, String label);

  /// No description provided for @onboardingStatusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get onboardingStatusActive;

  /// No description provided for @onboardingStatusReview.
  ///
  /// In en, this message translates to:
  /// **'UNDER REVIEW'**
  String get onboardingStatusReview;

  /// No description provided for @onboardingStatusRevision.
  ///
  /// In en, this message translates to:
  /// **'NEEDS REVISION'**
  String get onboardingStatusRevision;

  /// No description provided for @onboardingRevisionCaption.
  ///
  /// In en, this message translates to:
  /// **'One or more documents were flagged — tap to fix and resubmit.'**
  String get onboardingRevisionCaption;

  /// No description provided for @onboardingPendingCaption.
  ///
  /// In en, this message translates to:
  /// **'Under review. Tap to withdraw this application.'**
  String get onboardingPendingCaption;

  /// No description provided for @onboardingLearnApply.
  ///
  /// In en, this message translates to:
  /// **'Learn more & apply'**
  String get onboardingLearnApply;

  /// No description provided for @onboardingUseQuery.
  ///
  /// In en, this message translates to:
  /// **'Use \"{query}\"'**
  String onboardingUseQuery(String query);

  /// No description provided for @onboardingNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get onboardingNoMatches;

  /// No description provided for @onboardingWhatYoullDo.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll do'**
  String get onboardingWhatYoullDo;

  /// No description provided for @onboardingWhatYoullNeed.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll need to apply'**
  String get onboardingWhatYoullNeed;

  /// No description provided for @onboardingReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Our team reviews every application. If a document needs fixing, we\'ll flag just that one so you can resubmit it.'**
  String get onboardingReviewNote;

  /// No description provided for @onboardingNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// No description provided for @onboardingContinueApplication.
  ///
  /// In en, this message translates to:
  /// **'Continue to application'**
  String get onboardingContinueApplication;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @sampleTag.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleTag;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @homeYourNextNight.
  ///
  /// In en, this message translates to:
  /// **'Your next night'**
  String get homeYourNextNight;

  /// No description provided for @homeOpenTicket.
  ///
  /// In en, this message translates to:
  /// **'Open ticket'**
  String get homeOpenTicket;

  /// No description provided for @homeTileVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get homeTileVenues;

  /// No description provided for @homeTileFoxers.
  ///
  /// In en, this message translates to:
  /// **'Foxers'**
  String get homeTileFoxers;

  /// No description provided for @homeTileGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get homeTileGear;

  /// No description provided for @homeTileMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeTileMap;

  /// No description provided for @homePickedForYou.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get homePickedForYou;

  /// No description provided for @homeLocationChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get homeLocationChoose;

  /// No description provided for @homeLocationComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Location selection is coming soon.'**
  String get homeLocationComingSoon;

  /// No description provided for @homeNoResults.
  ///
  /// In en, this message translates to:
  /// **'No listings found yet.'**
  String get homeNoResults;

  /// No description provided for @homeSearchPlanning.
  ///
  /// In en, this message translates to:
  /// **'What are you planning?'**
  String get homeSearchPlanning;

  /// No description provided for @homeVenuesNear.
  ///
  /// In en, this message translates to:
  /// **'Venues near you'**
  String get homeVenuesNear;

  /// No description provided for @homeFoxersForNight.
  ///
  /// In en, this message translates to:
  /// **'Foxers for your night'**
  String get homeFoxersForNight;

  /// No description provided for @ticketToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ticketToday;

  /// No description provided for @ticketTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get ticketTomorrow;

  /// No description provided for @ticketInDays.
  ///
  /// In en, this message translates to:
  /// **'In {count, plural, =1{1 day} other{{count} days}}'**
  String ticketInDays(int count);

  /// No description provided for @priceUnitHour.
  ///
  /// In en, this message translates to:
  /// **'hr'**
  String get priceUnitHour;

  /// No description provided for @priceUnitNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get priceUnitNight;

  /// No description provided for @priceUnitWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get priceUnitWeek;

  /// No description provided for @priceUnitMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get priceUnitMonth;

  /// No description provided for @priceUnitYear.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get priceUnitYear;

  /// No description provided for @guestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest} other{{count} guests}}'**
  String guestsCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'What do you feel like?'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @searchRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get searchRecommended;

  /// No description provided for @searchSuggestRooftop.
  ///
  /// In en, this message translates to:
  /// **'Rooftop sunsets'**
  String get searchSuggestRooftop;

  /// No description provided for @searchSuggestPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular near you'**
  String get searchSuggestPopular;

  /// No description provided for @searchSuggestAcoustic.
  ///
  /// In en, this message translates to:
  /// **'Live acoustic sets'**
  String get searchSuggestAcoustic;

  /// No description provided for @searchSuggestTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get searchSuggestTonight;

  /// No description provided for @searchSuggestGardenVenues.
  ///
  /// In en, this message translates to:
  /// **'Garden venues for groups'**
  String get searchSuggestGardenVenues;

  /// No description provided for @searchSuggestGroups.
  ///
  /// In en, this message translates to:
  /// **'Room for 30 or more'**
  String get searchSuggestGroups;

  /// No description provided for @searchSuggestFreeEvents.
  ///
  /// In en, this message translates to:
  /// **'Free events to join'**
  String get searchSuggestFreeEvents;

  /// No description provided for @searchSuggestFreeEntry.
  ///
  /// In en, this message translates to:
  /// **'Free entry'**
  String get searchSuggestFreeEntry;

  /// No description provided for @searchEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get searchEvents;

  /// No description provided for @searchVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get searchVenues;

  /// No description provided for @searchFoxers.
  ///
  /// In en, this message translates to:
  /// **'Foxers'**
  String get searchFoxers;

  /// No description provided for @searchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String searchNoMatches(String query);

  /// No description provided for @searchMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get searchMap;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @searchFilterCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get searchFilterCity;

  /// No description provided for @searchFilterMinPrice.
  ///
  /// In en, this message translates to:
  /// **'Minimum price'**
  String get searchFilterMinPrice;

  /// No description provided for @searchFilterMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Maximum price'**
  String get searchFilterMaxPrice;

  /// No description provided for @searchFilterMinCapacity.
  ///
  /// In en, this message translates to:
  /// **'Minimum guests'**
  String get searchFilterMinCapacity;

  /// No description provided for @searchChooseDates.
  ///
  /// In en, this message translates to:
  /// **'Choose date range'**
  String get searchChooseDates;

  /// No description provided for @searchSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get searchSortBy;

  /// No description provided for @searchSortRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get searchSortRecommended;

  /// No description provided for @searchSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get searchSortPriceLow;

  /// No description provided for @searchSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get searchSortPriceHigh;

  /// No description provided for @searchSortDateSoonest.
  ///
  /// In en, this message translates to:
  /// **'Date: soonest'**
  String get searchSortDateSoonest;

  /// No description provided for @searchSortDateLatest.
  ///
  /// In en, this message translates to:
  /// **'Date: latest'**
  String get searchSortDateLatest;

  /// No description provided for @searchClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get searchClearFilters;

  /// No description provided for @searchApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get searchApplyFilters;

  /// No description provided for @searchInvalidFilter.
  ///
  /// In en, this message translates to:
  /// **'Check the price and guest filters.'**
  String get searchInvalidFilter;

  /// No description provided for @searchEventDetails.
  ///
  /// In en, this message translates to:
  /// **'Event details'**
  String get searchEventDetails;

  /// No description provided for @searchEventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get searchEventDate;

  /// No description provided for @searchEventLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get searchEventLocation;

  /// No description provided for @searchEventGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get searchEventGuests;

  /// No description provided for @searchEventPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get searchEventPrice;

  /// No description provided for @searchEventPlanLikeThis.
  ///
  /// In en, this message translates to:
  /// **'Plan something like this'**
  String get searchEventPlanLikeThis;

  /// No description provided for @searchEventPlanHint.
  ///
  /// In en, this message translates to:
  /// **'This event is already booked. Start your own and see what you can book.'**
  String get searchEventPlanHint;

  /// No description provided for @searchNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get searchNew;

  /// No description provided for @searchSaveItem.
  ///
  /// In en, this message translates to:
  /// **'Save item'**
  String get searchSaveItem;

  /// No description provided for @searchRemoveSavedItem.
  ///
  /// In en, this message translates to:
  /// **'Remove saved item'**
  String get searchRemoveSavedItem;

  /// No description provided for @messageFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get messageFilterAll;

  /// No description provided for @messageFilterBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get messageFilterBookings;

  /// No description provided for @messageFilterGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get messageFilterGroups;

  /// No description provided for @messageFilterFoxers.
  ///
  /// In en, this message translates to:
  /// **'Foxers'**
  String get messageFilterFoxers;

  /// No description provided for @messageFoxerChatLine.
  ///
  /// In en, this message translates to:
  /// **'Foxers chat · {event}'**
  String messageFoxerChatLine(String event);

  /// No description provided for @messageFoxerChatClosedLine.
  ///
  /// In en, this message translates to:
  /// **'Closed · {event}'**
  String messageFoxerChatClosedLine(String event);

  /// No description provided for @messageFilterRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get messageFilterRequests;

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your conversations will show up here.'**
  String get messagesEmpty;

  /// No description provided for @inboxPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get inboxPinned;

  /// No description provided for @inboxAllChats.
  ///
  /// In en, this message translates to:
  /// **'All chats'**
  String get inboxAllChats;

  /// No description provided for @inboxNoResults.
  ///
  /// In en, this message translates to:
  /// **'No conversations match.'**
  String get inboxNoResults;

  /// No description provided for @inboxRequestsNote.
  ///
  /// In en, this message translates to:
  /// **'People you don\'t know yet. They won\'t know you\'ve seen their message until you reply.'**
  String get inboxRequestsNote;

  /// No description provided for @inboxRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message request} other{{count} message requests}}'**
  String inboxRequestsCount(int count);

  /// No description provided for @inboxAnd.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get inboxAnd;

  /// No description provided for @messagesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load messages.'**
  String get messagesLoadFailed;

  /// No description provided for @messageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get messageSearchHint;

  /// No description provided for @messageNew.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get messageNew;

  /// No description provided for @messageRequestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get messageRequestAccept;

  /// No description provided for @messageRequestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get messageRequestDecline;

  /// No description provided for @messageTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get messageTypeHint;

  /// No description provided for @messageViewTicket.
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get messageViewTicket;

  /// No description provided for @messageBookingAbout.
  ///
  /// In en, this message translates to:
  /// **'About this booking'**
  String get messageBookingAbout;

  /// No description provided for @messageSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get messageSend;

  /// No description provided for @messageAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo'**
  String get messageAttachPhoto;

  /// No description provided for @messageCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get messageCancelReply;

  /// No description provided for @messageRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Message request accepted.'**
  String get messageRequestAccepted;

  /// No description provided for @messageRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Message request declined.'**
  String get messageRequestDeclined;

  /// No description provided for @messageActionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation from a Foxer or venue profile.'**
  String get messageActionUnavailable;

  /// No description provided for @messageVenueInbox.
  ///
  /// In en, this message translates to:
  /// **'Venue inbox'**
  String get messageVenueInbox;

  /// No description provided for @messageEventInbox.
  ///
  /// In en, this message translates to:
  /// **'Event inbox'**
  String get messageEventInbox;

  /// No description provided for @messageRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Wants to message you'**
  String get messageRequestPending;

  /// No description provided for @messageSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search within conversations is not available yet.'**
  String get messageSearchUnavailable;

  /// No description provided for @messageOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get messageOnline;

  /// No description provided for @messageSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get messageSeen;

  /// No description provided for @messageRoleProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get messageRoleProvider;

  /// No description provided for @messageRoleEventFoxer.
  ///
  /// In en, this message translates to:
  /// **'Event Foxer'**
  String get messageRoleEventFoxer;

  /// No description provided for @messageRoleVenueFoxer.
  ///
  /// In en, this message translates to:
  /// **'Venue Foxer'**
  String get messageRoleVenueFoxer;

  /// No description provided for @priceUnitDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get priceUnitDay;

  /// No description provided for @comingSoonFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters are coming soon'**
  String get comingSoonFilters;

  /// No description provided for @comingSoonDetails.
  ///
  /// In en, this message translates to:
  /// **'Details are coming soon'**
  String get comingSoonDetails;

  /// No description provided for @comingSoonMap.
  ///
  /// In en, this message translates to:
  /// **'The map is coming soon'**
  String get comingSoonMap;

  /// No description provided for @whereYoullBe.
  ///
  /// In en, this message translates to:
  /// **'Where you\'ll be'**
  String get whereYoullBe;

  /// No description provided for @locationAfterBooking.
  ///
  /// In en, this message translates to:
  /// **'Exact location provided after booking'**
  String get locationAfterBooking;

  /// No description provided for @comingSoonWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet passes are coming soon'**
  String get comingSoonWallet;

  /// No description provided for @comingSoonLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'The leaderboard is coming soon'**
  String get comingSoonLeaderboard;

  /// No description provided for @ticketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsTitle;

  /// No description provided for @ticketsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get ticketsUpcoming;

  /// No description provided for @bookingsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get bookingsHistory;

  /// No description provided for @bookingsNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get bookingsNextUp;

  /// No description provided for @bookingsHappeningNow.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get bookingsHappeningNow;

  /// No description provided for @bookingsDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String bookingsDays(int count);

  /// No description provided for @bookingsHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String bookingsHoursMinutes(int hours, int minutes);

  /// No description provided for @bookingsLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get bookingsLater;

  /// No description provided for @bookingsStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String bookingsStartsIn(String time);

  /// No description provided for @bookingsShowPass.
  ///
  /// In en, this message translates to:
  /// **'Show pass'**
  String get bookingsShowPass;

  /// No description provided for @bookingsYourBooking.
  ///
  /// In en, this message translates to:
  /// **'Your booking'**
  String get bookingsYourBooking;

  /// No description provided for @bookingsYourPass.
  ///
  /// In en, this message translates to:
  /// **'Your pass'**
  String get bookingsYourPass;

  /// No description provided for @bookingsShowAtDoor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Admits 1. Show this at the door.} other{Admits {count}. Show this at the door.}}'**
  String bookingsShowAtDoor(int count);

  /// No description provided for @bookingsGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get bookingsGettingThere;

  /// No description provided for @bookingsYourGroup.
  ///
  /// In en, this message translates to:
  /// **'Your group'**
  String get bookingsYourGroup;

  /// No description provided for @bookingsPerks.
  ///
  /// In en, this message translates to:
  /// **'Perks included'**
  String get bookingsPerks;

  /// No description provided for @bookingsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage booking'**
  String get bookingsManage;

  /// No description provided for @ticketsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ticketsPast;

  /// No description provided for @ticketsEmptyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings yet'**
  String get ticketsEmptyUpcoming;

  /// No description provided for @ticketsBrowseEvents.
  ///
  /// In en, this message translates to:
  /// **'Browse events'**
  String get ticketsBrowseEvents;

  /// No description provided for @ticketsEmptyPast.
  ///
  /// In en, this message translates to:
  /// **'No past bookings yet'**
  String get ticketsEmptyPast;

  /// No description provided for @apiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this right now.'**
  String get apiLoadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @authResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If that email exists, a code has been sent.'**
  String get authResetCodeSent;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Please log in.'**
  String get authPasswordUpdated;

  /// No description provided for @authAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created! Now pick a username.'**
  String get authAccountCreated;

  /// No description provided for @authEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified. You can now log in.'**
  String get authEmailVerified;

  /// No description provided for @authNewCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get authNewCodeSent;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @ticketDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get ticketDate;

  /// No description provided for @ticketDoors.
  ///
  /// In en, this message translates to:
  /// **'Doors'**
  String get ticketDoors;

  /// No description provided for @ticketGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get ticketGuests;

  /// No description provided for @ticketQrPending.
  ///
  /// In en, this message translates to:
  /// **'Your QR appears once this booking is confirmed'**
  String get ticketQrPending;

  /// No description provided for @ticketAddToWallet.
  ///
  /// In en, this message translates to:
  /// **'Add to wallet'**
  String get ticketAddToWallet;

  /// No description provided for @ticketDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get ticketDirections;

  /// No description provided for @ticketDirectionsAfterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Directions appear once this booking is confirmed.'**
  String get ticketDirectionsAfterConfirm;

  /// No description provided for @ticketPlaceOffline.
  ///
  /// In en, this message translates to:
  /// **'This is a private place, so its location isn\'t saved on your phone. Connect to see it.'**
  String get ticketPlaceOffline;

  /// No description provided for @directionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directionsTitle;

  /// No description provided for @directionsFrom.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get directionsFrom;

  /// No description provided for @directionsDrive.
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get directionsDrive;

  /// No description provided for @directionsWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get directionsWalk;

  /// No description provided for @directionsArriveAt.
  ///
  /// In en, this message translates to:
  /// **'Arrive {time}'**
  String directionsArriveAt(String time);

  /// No description provided for @directionsStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts {time}'**
  String directionsStartsAt(String time);

  /// No description provided for @directionsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String directionsMinutes(int minutes);

  /// No description provided for @directionsHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String directionsHoursMinutes(int hours, int minutes);

  /// No description provided for @directionsKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String directionsKm(String km);

  /// No description provided for @directionsMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String directionsMeters(int meters);

  /// No description provided for @directionsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get directionsStart;

  /// No description provided for @directionsEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get directionsEnd;

  /// No description provided for @directionsFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following your location'**
  String get directionsFollowing;

  /// No description provided for @directionsRecenter.
  ///
  /// In en, this message translates to:
  /// **'Re-center'**
  String get directionsRecenter;

  /// No description provided for @directionsLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding where you are…'**
  String get directionsLocating;

  /// No description provided for @directionsNoLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see the route from where you are.'**
  String get directionsNoLocation;

  /// No description provided for @directionsNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No route was found from here.'**
  String get directionsNoRoute;

  /// No description provided for @directionsOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps app'**
  String get directionsOpenMaps;

  /// No description provided for @directionsMapsFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open a maps app on this phone.'**
  String get directionsMapsFailed;

  /// No description provided for @directionsArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re here'**
  String get directionsArrivedTitle;

  /// No description provided for @directionsArrivedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve arrived at {event}.'**
  String directionsArrivedBody(String event);

  /// No description provided for @directionsOpenPass.
  ///
  /// In en, this message translates to:
  /// **'Open pass'**
  String get directionsOpenPass;

  /// No description provided for @directionsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get directionsDone;

  /// No description provided for @directionsNavHeadTo.
  ///
  /// In en, this message translates to:
  /// **'Head to {place}'**
  String directionsNavHeadTo(String place);

  /// No description provided for @directionsNavArrive.
  ///
  /// In en, this message translates to:
  /// **'Arrive at {place}'**
  String directionsNavArrive(String place);

  /// No description provided for @directionsNavThen.
  ///
  /// In en, this message translates to:
  /// **'Then {instruction}'**
  String directionsNavThen(String instruction);

  /// No description provided for @directionsNavLeft.
  ///
  /// In en, this message translates to:
  /// **'{distance} · arrive {time}'**
  String directionsNavLeft(String distance, String time);

  /// No description provided for @directionsNavOverview.
  ///
  /// In en, this message translates to:
  /// **'Route overview'**
  String get directionsNavOverview;

  /// No description provided for @ticketStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get ticketStatusConfirmed;

  /// No description provided for @ticketStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ticketStatusPending;

  /// No description provided for @ticketStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ticketStatusCompleted;

  /// No description provided for @ticketStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ticketStatusCancelled;

  /// No description provided for @passportTitle.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passportTitle;

  /// No description provided for @passportRepublic.
  ///
  /// In en, this message translates to:
  /// **'Republic of Foxers'**
  String get passportRepublic;

  /// No description provided for @passportStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get passportStamps;

  /// No description provided for @passportStampsCount.
  ///
  /// In en, this message translates to:
  /// **'{have} of {total}'**
  String passportStampsCount(int have, int total);

  /// No description provided for @passportBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get passportBadges;

  /// No description provided for @passportLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get passportLeaderboard;

  /// No description provided for @passportViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View my profile'**
  String get passportViewProfile;

  /// No description provided for @passportLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get passportLocked;

  /// No description provided for @bookStepCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String bookStepCounter(int current, int total);

  /// No description provided for @spaceIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get spaceIndoor;

  /// No description provided for @spaceOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get spaceOutdoor;

  /// No description provided for @homeMessageFoxer.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String homeMessageFoxer(String name);

  /// No description provided for @messageSampleFoxer.
  ///
  /// In en, this message translates to:
  /// **'This is a sample Foxer. Real Foxers show up here once there are some.'**
  String get messageSampleFoxer;

  /// No description provided for @messageStartFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open the chat. Try again.'**
  String get messageStartFailed;

  /// No description provided for @messageYou.
  ///
  /// In en, this message translates to:
  /// **'You: '**
  String get messageYou;

  /// No description provided for @messageSentPost.
  ///
  /// In en, this message translates to:
  /// **'Sent a post'**
  String get messageSentPost;

  /// No description provided for @messageSentAttachment.
  ///
  /// In en, this message translates to:
  /// **'Sent an attachment'**
  String get messageSentAttachment;

  /// No description provided for @messageNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get messageNow;

  /// No description provided for @messageEditedSuffix.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get messageEditedSuffix;

  /// No description provided for @messageReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get messageReply;

  /// No description provided for @messageEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get messageEdit;

  /// No description provided for @messageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get messageDelete;

  /// No description provided for @messageReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to'**
  String get messageReplyingTo;

  /// No description provided for @messageEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get messageEditing;

  /// No description provided for @messageCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get messageCancel;

  /// No description provided for @messageMute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get messageMute;

  /// No description provided for @messageUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute notifications'**
  String get messageUnmute;

  /// No description provided for @messagePinChat.
  ///
  /// In en, this message translates to:
  /// **'Pin chat'**
  String get messagePinChat;

  /// No description provided for @messageUnpinChat.
  ///
  /// In en, this message translates to:
  /// **'Unpin chat'**
  String get messageUnpinChat;

  /// No description provided for @messageMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get messageMore;

  /// No description provided for @messageAttachSoon.
  ///
  /// In en, this message translates to:
  /// **'Sharing photos is coming soon'**
  String get messageAttachSoon;

  /// No description provided for @messageOwnerSample.
  ///
  /// In en, this message translates to:
  /// **'This is a sample venue, so there is no one to message.'**
  String get messageOwnerSample;

  /// No description provided for @messageDeletedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get messageDeletedConfirm;

  /// No description provided for @messageTyping.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get messageTyping;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatMuteHint.
  ///
  /// In en, this message translates to:
  /// **'Still shows in your inbox'**
  String get chatMuteHint;

  /// No description provided for @chatPinHint.
  ///
  /// In en, this message translates to:
  /// **'Pinned chats stay on top'**
  String get chatPinHint;

  /// No description provided for @chatRequestNote.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to message you. They won\'t know you\'ve seen this until you accept.'**
  String chatRequestNote(String name);

  /// No description provided for @chatRequestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept your message request. You can send more once they do.'**
  String chatRequestWaiting(String name);

  /// No description provided for @chatRequestWaitingShort.
  ///
  /// In en, this message translates to:
  /// **'They haven\'t accepted your message request yet.'**
  String get chatRequestWaitingShort;

  /// No description provided for @chatViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get chatViewProfile;

  /// No description provided for @chatPhotosOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String chatPhotosOf(int count, int max);

  /// No description provided for @chatReactLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get chatReactLike;

  /// No description provided for @chatReactLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get chatReactLove;

  /// No description provided for @chatReactHaha.
  ///
  /// In en, this message translates to:
  /// **'Haha'**
  String get chatReactHaha;

  /// No description provided for @chatReactCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Celebrate'**
  String get chatReactCelebrate;

  /// No description provided for @chatReactThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks'**
  String get chatReactThanks;

  /// No description provided for @messageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the photo. Try again.'**
  String get messageUploadFailed;

  /// No description provided for @messageNewChatTitle.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get messageNewChatTitle;

  /// No description provided for @messageNewChatSearch.
  ///
  /// In en, this message translates to:
  /// **'Search Foxers'**
  String get messageNewChatSearch;

  /// No description provided for @messageNewChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Foxers found.'**
  String get messageNewChatEmpty;

  /// No description provided for @homeNearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get homeNearYou;

  /// No description provided for @areaTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get areaTitle;

  /// No description provided for @areaUseDevice.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get areaUseDevice;

  /// No description provided for @areaUseDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Only while the app is open.'**
  String get areaUseDeviceHint;

  /// No description provided for @areaUseProfile.
  ///
  /// In en, this message translates to:
  /// **'My city: {city}'**
  String areaUseProfile(String city);

  /// No description provided for @areaOtherCity.
  ///
  /// In en, this message translates to:
  /// **'Another city'**
  String get areaOtherCity;

  /// No description provided for @areaOtherCityHint.
  ///
  /// In en, this message translates to:
  /// **'Type a city'**
  String get areaOtherCityHint;

  /// No description provided for @areaGo.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get areaGo;

  /// No description provided for @areaSetOnMap.
  ///
  /// In en, this message translates to:
  /// **'Set it on the map'**
  String get areaSetOnMap;

  /// No description provided for @areaSetOnMapHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the map until the pin sits on your spot'**
  String get areaSetOnMapHint;

  /// No description provided for @areaSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get areaSavedPlaces;

  /// No description provided for @areaRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent areas'**
  String get areaRecent;

  /// No description provided for @areaShowingHere.
  ///
  /// In en, this message translates to:
  /// **'Showing events here now'**
  String get areaShowingHere;

  /// No description provided for @areaShowEventsIn.
  ///
  /// In en, this message translates to:
  /// **'Show events in {area}'**
  String areaShowEventsIn(String area);

  /// No description provided for @areaPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Your spot'**
  String get areaPinLabel;

  /// No description provided for @areaPinHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to set your spot'**
  String get areaPinHint;

  /// No description provided for @areaPinYourSpot.
  ///
  /// In en, this message translates to:
  /// **'Your spot'**
  String get areaPinYourSpot;

  /// No description provided for @areaPinFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding this spot…'**
  String get areaPinFinding;

  /// No description provided for @areaPinUnknown.
  ///
  /// In en, this message translates to:
  /// **'We can\'t name this spot. Move the map a little.'**
  String get areaPinUnknown;

  /// No description provided for @areaPinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm this spot'**
  String get areaPinConfirm;

  /// No description provided for @areaLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off for this app. Turn it on in Settings to use it.'**
  String get areaLocationDenied;

  /// No description provided for @areaLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to use this.'**
  String get areaLocationOff;

  /// No description provided for @areaLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location. Try again.'**
  String get areaLocationFailed;

  /// No description provided for @locGateTitle.
  ///
  /// In en, this message translates to:
  /// **'See what is near you'**
  String get locGateTitle;

  /// No description provided for @locGateBody.
  ///
  /// In en, this message translates to:
  /// **'Share your location and FoxPassport shows the venues and Foxers around you. We only use it while the app is open, and you can change it any time in Settings.'**
  String get locGateBody;

  /// No description provided for @locGateAllow.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get locGateAllow;

  /// No description provided for @locGateSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get locGateSkip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// No description provided for @settingsLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where you are'**
  String get settingsLocationTitle;

  /// No description provided for @settingsLocationDevice.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get settingsLocationDevice;

  /// No description provided for @settingsLocationNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsLocationNone;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get settingsSocial;

  /// No description provided for @settingsSpacesRoles.
  ///
  /// In en, this message translates to:
  /// **'Spaces and roles'**
  String get settingsSpacesRoles;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedUsers;

  /// No description provided for @settingsBlockedUsersHint.
  ///
  /// In en, this message translates to:
  /// **'People who can\'t send you a follow request'**
  String get settingsBlockedUsersHint;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// No description provided for @settingsChangePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use a new password to keep your account safe'**
  String get settingsChangePasswordHint;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your account'**
  String get settingsDeleteAccountHint;

  /// No description provided for @spaceCitizen.
  ///
  /// In en, this message translates to:
  /// **'Citizen'**
  String get spaceCitizen;

  /// No description provided for @spaceVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get spaceVenue;

  /// No description provided for @spaceEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get spaceEvent;

  /// No description provided for @spaceCitizenHint.
  ///
  /// In en, this message translates to:
  /// **'Browse, plan and book'**
  String get spaceCitizenHint;

  /// No description provided for @spaceVenueHint.
  ///
  /// In en, this message translates to:
  /// **'Your venues and the requests for them'**
  String get spaceVenueHint;

  /// No description provided for @spaceEventHint.
  ///
  /// In en, this message translates to:
  /// **'Your events and guest check-in'**
  String get spaceEventHint;

  /// No description provided for @spaceSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch space'**
  String get spaceSwitchTitle;

  /// No description provided for @spaceSwitchLine.
  ///
  /// In en, this message translates to:
  /// **'Your profile, tabs and tools change with the space.'**
  String get spaceSwitchLine;

  /// No description provided for @spacePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get spacePending;

  /// No description provided for @spacePendingHint.
  ///
  /// In en, this message translates to:
  /// **'Waiting for admin approval'**
  String get spacePendingHint;

  /// No description provided for @spaceNotASpace.
  ///
  /// In en, this message translates to:
  /// **'Not a space'**
  String get spaceNotASpace;

  /// No description provided for @spaceApplyForRole.
  ///
  /// In en, this message translates to:
  /// **'Apply for another role'**
  String get spaceApplyForRole;

  /// No description provided for @spaceSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'You hold more than one role. Choose where to work.'**
  String get spaceSwitchHint;

  /// No description provided for @spaceNowIn.
  ///
  /// In en, this message translates to:
  /// **'Now in {space}'**
  String spaceNowIn(String space);

  /// No description provided for @spaceManageOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Manage on the web'**
  String get spaceManageOnWeb;

  /// No description provided for @spaceTabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get spaceTabRequests;

  /// No description provided for @spaceTabVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get spaceTabVenues;

  /// No description provided for @spaceTabEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get spaceTabEvents;

  /// No description provided for @spaceTabCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get spaceTabCheckIn;

  /// No description provided for @spaceTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get spaceTabOverview;

  /// No description provided for @spaceTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get spaceTabCalendar;

  /// No description provided for @spaceTabEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get spaceTabEarnings;

  /// No description provided for @spaceTabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get spaceTabMore;

  /// No description provided for @venueKpiLive.
  ///
  /// In en, this message translates to:
  /// **'Venues live'**
  String get venueKpiLive;

  /// No description provided for @venueKpiLiveValue.
  ///
  /// In en, this message translates to:
  /// **'{live} of {total}'**
  String venueKpiLiveValue(int live, int total);

  /// No description provided for @venueKpiUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Bookings, next 30 days'**
  String get venueKpiUpcoming;

  /// No description provided for @venueKpiPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get venueKpiPaid;

  /// No description provided for @venueKpiPending.
  ///
  /// In en, this message translates to:
  /// **'Pending payouts'**
  String get venueKpiPending;

  /// No description provided for @venueNeedsReply.
  ///
  /// In en, this message translates to:
  /// **'Needs your reply'**
  String get venueNeedsReply;

  /// No description provided for @venueSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get venueSeeAll;

  /// No description provided for @venueNothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for you.'**
  String get venueNothingWaiting;

  /// No description provided for @venueComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up at your venues'**
  String get venueComingUp;

  /// No description provided for @venueNothingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No bookings in the next 30 days.'**
  String get venueNothingUpcoming;

  /// No description provided for @venueQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get venueQuickActions;

  /// No description provided for @venueQuickCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in a guest'**
  String get venueQuickCheckIn;

  /// No description provided for @venueQuickCloseDay.
  ///
  /// In en, this message translates to:
  /// **'Close a day'**
  String get venueQuickCloseDay;

  /// No description provided for @venueQuickAddVenue.
  ///
  /// In en, this message translates to:
  /// **'Add a venue'**
  String get venueQuickAddVenue;

  /// No description provided for @venueAddVenue.
  ///
  /// In en, this message translates to:
  /// **'Add venue'**
  String get venueAddVenue;

  /// No description provided for @esTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get esTitleNew;

  /// No description provided for @esTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get esTitleEdit;

  /// No description provided for @esStepBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get esStepBasics;

  /// No description provided for @esStepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get esStepLocation;

  /// No description provided for @esStepPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get esStepPackage;

  /// No description provided for @esStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get esStepReview;

  /// No description provided for @esTitle.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get esTitle;

  /// No description provided for @esCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get esCategory;

  /// No description provided for @esCatCorporate.
  ///
  /// In en, this message translates to:
  /// **'Corporate'**
  String get esCatCorporate;

  /// No description provided for @esCatBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get esCatBirthday;

  /// No description provided for @esCatWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get esCatWedding;

  /// No description provided for @esCatSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get esCatSocial;

  /// No description provided for @esCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get esCatOther;

  /// No description provided for @esCatOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Please specify the event category'**
  String get esCatOtherHint;

  /// No description provided for @esDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get esDescription;

  /// No description provided for @esWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / 500 words'**
  String esWordCount(int count);

  /// No description provided for @esWordsToGo.
  ///
  /// In en, this message translates to:
  /// **'{count} more to reach 100'**
  String esWordsToGo(int count);

  /// No description provided for @esAttendees.
  ///
  /// In en, this message translates to:
  /// **'Max attendees'**
  String get esAttendees;

  /// How a package's price is charged: per day or per event (api#858).
  ///
  /// In en, this message translates to:
  /// **'Price charged'**
  String get esBilling;

  /// No description provided for @packagePerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get packagePerDay;

  /// No description provided for @packagePerEvent.
  ///
  /// In en, this message translates to:
  /// **'Per event'**
  String get packagePerEvent;

  /// No description provided for @esBillingPerDayHint.
  ///
  /// In en, this message translates to:
  /// **'Your listings\' prices, charged for each day booked.'**
  String get esBillingPerDayHint;

  /// No description provided for @esBillingPerEventHint.
  ///
  /// In en, this message translates to:
  /// **'One price you set for the whole event, fees included, however many days. Your Suppliers are paid their own rates from it for the days they work: a booking it can\'t cover is refused until you raise it.'**
  String get esBillingPerEventHint;

  /// What a per-event package sells for, set by its Event Foxer (api#858).
  ///
  /// In en, this message translates to:
  /// **'Price for the whole event (₱)'**
  String get esEventPrice;

  /// No description provided for @esNeedsEventPrice.
  ///
  /// In en, this message translates to:
  /// **'Set the price of the whole event before saving.'**
  String get esNeedsEventPrice;

  /// No description provided for @esPolicy.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy'**
  String get esPolicy;

  /// No description provided for @esLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Where the event takes place. Choosing a venue fills this in for you.'**
  String get esLocationHint;

  /// No description provided for @esPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 photos. Five is recommended.'**
  String get esPhotosHint;

  /// No description provided for @esPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Core package'**
  String get esPackageTitle;

  /// No description provided for @esPackageHint.
  ///
  /// In en, this message translates to:
  /// **'The venue and everything your event includes.'**
  String get esPackageHint;

  /// No description provided for @esVenueSlot.
  ///
  /// In en, this message translates to:
  /// **'Venue or place'**
  String get esVenueSlot;

  /// No description provided for @esOrPlace.
  ///
  /// In en, this message translates to:
  /// **'Or hold it at one of your own places.'**
  String get esOrPlace;

  /// No description provided for @esNoVenue.
  ///
  /// In en, this message translates to:
  /// **'No venue yet'**
  String get esNoVenue;

  /// No description provided for @esPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new map pin'**
  String get esPinTitle;

  /// No description provided for @esPinBody.
  ///
  /// In en, this message translates to:
  /// **'We removed the old pin to keep your private place private. Everyone can see the new one.'**
  String get esPinBody;

  /// No description provided for @esPinUseVenue.
  ///
  /// In en, this message translates to:
  /// **'Use this venue\'s location'**
  String get esPinUseVenue;

  /// No description provided for @esPinOrHere.
  ///
  /// In en, this message translates to:
  /// **'Or use your current location in the Location step.'**
  String get esPinOrHere;

  /// No description provided for @esPinChosen.
  ///
  /// In en, this message translates to:
  /// **'New map pin chosen. Everyone can see it once the event is public.'**
  String get esPinChosen;

  /// No description provided for @esNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a new map pin for your event first.'**
  String get esNeedsPin;

  /// No description provided for @esChooseVenue.
  ///
  /// In en, this message translates to:
  /// **'Choose a venue'**
  String get esChooseVenue;

  /// No description provided for @esAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to package'**
  String get esAdd;

  /// No description provided for @esPackageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing else added yet.'**
  String get esPackageEmpty;

  /// No description provided for @esEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String esEditItem(String name);

  /// No description provided for @esAgreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Agreed price'**
  String get esAgreedPrice;

  /// No description provided for @esListed.
  ///
  /// In en, this message translates to:
  /// **'Listed: {price}'**
  String esListed(String price);

  /// No description provided for @esOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get esOptional;

  /// No description provided for @inviteLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get inviteLeave;

  /// No description provided for @inviteLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Why leave this package?'**
  String get inviteLeaveTitle;

  /// No description provided for @inviteLeft.
  ///
  /// In en, this message translates to:
  /// **'You left {package}.'**
  String inviteLeft(String package);

  /// No description provided for @esExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left to answer} other{{count} days left to answer}}'**
  String esExpiresIn(int count);

  /// No description provided for @esExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Last day to answer'**
  String get esExpiresToday;

  /// No description provided for @esInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get esInviteExpired;

  /// No description provided for @esSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get esSwap;

  /// No description provided for @esRemoveShort.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get esRemoveShort;

  /// No description provided for @esReadySuppliers.
  ///
  /// In en, this message translates to:
  /// **'Every required Supplier accepted'**
  String get esReadySuppliers;

  /// No description provided for @esWaitingOn.
  ///
  /// In en, this message translates to:
  /// **'Waiting on {names}. Save, and send for review once they accept.'**
  String esWaitingOn(String names);

  /// No description provided for @openPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open packages'**
  String get openPackagesTitle;

  /// No description provided for @openPackagesHint.
  ///
  /// In en, this message translates to:
  /// **'Packages Event Foxers are putting together. Apply with one of your listings.'**
  String get openPackagesHint;

  /// No description provided for @openPackagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No open packages right now. When an Event Foxer starts one, it shows up here.'**
  String get openPackagesEmpty;

  /// No description provided for @openUpToGuests.
  ///
  /// In en, this message translates to:
  /// **'up to {count} guests'**
  String openUpToGuests(int count);

  /// No description provided for @openSpotVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get openSpotVenue;

  /// No description provided for @openSpotTaken.
  ///
  /// In en, this message translates to:
  /// **'{spot} · taken'**
  String openSpotTaken(String spot);

  /// No description provided for @openTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get openTaken;

  /// No description provided for @openYouApplied.
  ///
  /// In en, this message translates to:
  /// **'You applied · waiting for the Event Foxer'**
  String get openYouApplied;

  /// No description provided for @openPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Open package'**
  String get openPackageTitle;

  /// No description provided for @openSpotsTitle.
  ///
  /// In en, this message translates to:
  /// **'In this package'**
  String get openSpotsTitle;

  /// No description provided for @openNoLines.
  ///
  /// In en, this message translates to:
  /// **'Nothing in it yet.'**
  String get openNoLines;

  /// No description provided for @openSpotFrees.
  ///
  /// In en, this message translates to:
  /// **'A taken spot opens again if its Supplier declines or is removed.'**
  String get openSpotFrees;

  /// No description provided for @openApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get openApply;

  /// No description provided for @openNoListings.
  ///
  /// In en, this message translates to:
  /// **'No live listing to apply with'**
  String get openNoListings;

  /// No description provided for @openWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw application'**
  String get openWithdraw;

  /// No description provided for @openWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Application withdrawn.'**
  String get openWithdrawn;

  /// No description provided for @openApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply to this package'**
  String get openApplyTitle;

  /// No description provided for @openYourListing.
  ///
  /// In en, this message translates to:
  /// **'Your listing'**
  String get openYourListing;

  /// No description provided for @openChoiceTaken.
  ///
  /// In en, this message translates to:
  /// **'{spot} already taken'**
  String openChoiceTaken(String spot);

  /// No description provided for @openChoiceApplied.
  ///
  /// In en, this message translates to:
  /// **'Already applied with this'**
  String get openChoiceApplied;

  /// No description provided for @openPriceIsYours.
  ///
  /// In en, this message translates to:
  /// **'The price is your listing\'s own. Change it on the listing.'**
  String get openPriceIsYours;

  /// No description provided for @openMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to the Event Foxer (optional)'**
  String get openMessageLabel;

  /// No description provided for @openSend.
  ///
  /// In en, this message translates to:
  /// **'Send application'**
  String get openSend;

  /// No description provided for @openApplied.
  ///
  /// In en, this message translates to:
  /// **'Application sent.'**
  String get openApplied;

  /// No description provided for @openApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get openApplications;

  /// No description provided for @openApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get openApplicationsTitle;

  /// No description provided for @openAcceptCloses.
  ///
  /// In en, this message translates to:
  /// **'Accepting one fills its spot and closes the others for it.'**
  String get openAcceptCloses;

  /// No description provided for @openNoApplications.
  ///
  /// In en, this message translates to:
  /// **'No applications yet. Providers and venues see your package in Open packages.'**
  String get openNoApplications;

  /// No description provided for @openAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get openAccept;

  /// No description provided for @openAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} joined your package.'**
  String openAccepted(String name);

  /// No description provided for @openDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Why not this one?'**
  String get openDeclineTitle;

  /// No description provided for @openDeclineSeen.
  ///
  /// In en, this message translates to:
  /// **'The applicant sees your reason.'**
  String get openDeclineSeen;

  /// No description provided for @openSpotFilled.
  ///
  /// In en, this message translates to:
  /// **'Spot filled by another'**
  String get openSpotFilled;

  /// No description provided for @openWithdrawnStatus.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get openWithdrawnStatus;

  /// No description provided for @esInviteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get esInviteAccepted;

  /// No description provided for @esInviteWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get esInviteWaiting;

  /// No description provided for @esInviteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get esInviteDeclined;

  /// No description provided for @esInviteReasonNote.
  ///
  /// In en, this message translates to:
  /// **'{reason}: “{note}”'**
  String esInviteReasonNote(String reason, String note);

  /// No description provided for @invitesEmptyVenue.
  ///
  /// In en, this message translates to:
  /// **'No package invites for your venues yet. When an Event Foxer wants one in a package, it shows up here.'**
  String get invitesEmptyVenue;

  /// No description provided for @invitesEmptyGear.
  ///
  /// In en, this message translates to:
  /// **'No package invites for your gear yet. When an Event Foxer wants it in a package, it shows up here.'**
  String get invitesEmptyGear;

  /// No description provided for @invitesEmptyServices.
  ///
  /// In en, this message translates to:
  /// **'No package invites for your services yet. When an Event Foxer wants one in a package, it shows up here.'**
  String get invitesEmptyServices;

  /// No description provided for @esRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from package'**
  String get esRemove;

  /// No description provided for @esDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get esDone;

  /// No description provided for @esCostVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get esCostVenue;

  /// No description provided for @esCostTalent.
  ///
  /// In en, this message translates to:
  /// **'Talent'**
  String get esCostTalent;

  /// No description provided for @esCostServices.
  ///
  /// In en, this message translates to:
  /// **'Services and equipment'**
  String get esCostServices;

  /// No description provided for @esCostTotal.
  ///
  /// In en, this message translates to:
  /// **'Package cost'**
  String get esCostTotal;

  /// No description provided for @esMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get esMargin;

  /// No description provided for @esSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested price'**
  String get esSuggested;

  /// No description provided for @esPickVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get esPickVenues;

  /// No description provided for @esPickTalent.
  ///
  /// In en, this message translates to:
  /// **'Talent'**
  String get esPickTalent;

  /// No description provided for @esPickServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get esPickServices;

  /// No description provided for @esPickEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get esPickEquipment;

  /// No description provided for @esPickSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get esPickSearch;

  /// No description provided for @esPickNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get esPickNone;

  /// No description provided for @esPickMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get esPickMore;

  /// No description provided for @esAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get esAdded;

  /// No description provided for @esAccessApproved.
  ///
  /// In en, this message translates to:
  /// **'Joins at once'**
  String get esAccessApproved;

  /// No description provided for @esAccessRequest.
  ///
  /// In en, this message translates to:
  /// **'Sends a request'**
  String get esAccessRequest;

  /// No description provided for @esToastAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to your package'**
  String esToastAdded(String name);

  /// No description provided for @esToastDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your package'**
  String esToastDuplicate(String name);

  /// No description provided for @esToastOneVenue.
  ///
  /// In en, this message translates to:
  /// **'Only one venue can be in the package. Remove the existing venue first.'**
  String get esToastOneVenue;

  /// No description provided for @esReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get esReadyTitle;

  /// No description provided for @esReadyCategory.
  ///
  /// In en, this message translates to:
  /// **'Category selected'**
  String get esReadyCategory;

  /// No description provided for @esReadyOther.
  ///
  /// In en, this message translates to:
  /// **'Say what kind of event it is'**
  String get esReadyOther;

  /// No description provided for @esReadyVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue or place chosen'**
  String get esReadyVenue;

  /// No description provided for @esReadyGallery.
  ///
  /// In en, this message translates to:
  /// **'5 photos'**
  String get esReadyGallery;

  /// No description provided for @esReadyDescription.
  ///
  /// In en, this message translates to:
  /// **'100+ word description'**
  String get esReadyDescription;

  /// No description provided for @esRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get esRequired;

  /// No description provided for @esRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get esRecommended;

  /// No description provided for @esScore.
  ///
  /// In en, this message translates to:
  /// **'{pct}% ready'**
  String esScore(int pct);

  /// No description provided for @esNotDraft.
  ///
  /// In en, this message translates to:
  /// **'This event has already been sent for review, so you can only save changes.'**
  String get esNotDraft;

  /// No description provided for @esSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get esSaveDraft;

  /// No description provided for @esSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get esSubmit;

  /// No description provided for @esSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get esSaveChanges;

  /// No description provided for @esSavedDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get esSavedDraft;

  /// No description provided for @esSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent for review.'**
  String get esSubmitted;

  /// No description provided for @esSavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get esSavedChanges;

  /// No description provided for @esNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an event title before saving.'**
  String get esNeedsTitle;

  /// No description provided for @esSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save that. Try again.'**
  String get esSaveFailed;

  /// No description provided for @esPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'That photo didn\'t upload. Try again.'**
  String get esPhotoFailed;

  /// No description provided for @esPartial.
  ///
  /// In en, this message translates to:
  /// **'Saved, but some items could not be added. Fix them and send it again.'**
  String get esPartial;

  /// No description provided for @esProblemLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String esProblemLine(String name, String reason);

  /// No description provided for @esEditEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get esEditEvent;

  /// No description provided for @esViewPublic.
  ///
  /// In en, this message translates to:
  /// **'View public page'**
  String get esViewPublic;

  /// No description provided for @eventsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your events'**
  String get eventsSearchHint;

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String eventsCount(int count);

  /// No description provided for @eventsCountOf.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} events'**
  String eventsCountOf(int shown, int total);

  /// No description provided for @eventsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No events match.'**
  String get eventsNoMatch;

  /// No description provided for @eventsInvitesWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue invitation is waiting} other{{count} venue invitations are waiting}}'**
  String eventsInvitesWaiting(int count);

  /// No description provided for @eventsInReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event is in review} other{{count} events are in review}}'**
  String eventsInReview(int count);

  /// No description provided for @eventNeedsDeclined.
  ///
  /// In en, this message translates to:
  /// **'{supplier} declined {event}. Pick a replacement.'**
  String eventNeedsDeclined(String supplier, String event);

  /// No description provided for @eventNeedsDateBlocked.
  ///
  /// In en, this message translates to:
  /// **'{supplier} blocked a day of {event}. Pick another venue or date.'**
  String eventNeedsDateBlocked(String supplier, String event);

  /// No description provided for @eventNeedsBusy.
  ///
  /// In en, this message translates to:
  /// **'{supplier} is busy with another booking and left {event}. Pick a replacement.'**
  String eventNeedsBusy(String supplier, String event);

  /// No description provided for @eventNeedsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{item} is no longer available for {event}. Pick a replacement.'**
  String eventNeedsUnavailable(String item, String event);

  /// No description provided for @eventNeedsMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more event needs a replacement} other{and {count} more need a replacement}}'**
  String eventNeedsMore(int count);

  /// No description provided for @bookedEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Booked event'**
  String get bookedEventTitle;

  /// No description provided for @bookedEventNeeds.
  ///
  /// In en, this message translates to:
  /// **'This event needs a replacement'**
  String get bookedEventNeeds;

  /// No description provided for @bookedEventNeedsBody.
  ///
  /// In en, this message translates to:
  /// **'A Supplier is no longer available for it. Pick a replacement, or ask the Supplier.'**
  String get bookedEventNeedsBody;

  /// No description provided for @bookedEventSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get bookedEventSuppliers;

  /// No description provided for @bookedEventNone.
  ///
  /// In en, this message translates to:
  /// **'No Suppliers are booked for this event yet.'**
  String get bookedEventNone;

  /// No description provided for @bookedReasonDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined this event'**
  String get bookedReasonDeclined;

  /// No description provided for @bookedReasonDateBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked a day of this event'**
  String get bookedReasonDateBlocked;

  /// No description provided for @bookedReasonBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy with another booking'**
  String get bookedReasonBusy;

  /// No description provided for @bookedReasonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No longer available'**
  String get bookedReasonUnavailable;

  /// No description provided for @hostDeclineButton.
  ///
  /// In en, this message translates to:
  /// **'I can\'t run this event'**
  String get hostDeclineButton;

  /// No description provided for @hostDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this event?'**
  String get hostDeclineTitle;

  /// No description provided for @hostDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'The citizen and every Supplier are told, and the booking ends. Nothing was charged. You cannot undo this.'**
  String get hostDeclineBody;

  /// No description provided for @hostDeclineDone.
  ///
  /// In en, this message translates to:
  /// **'You declined. The citizen and the Suppliers were told.'**
  String get hostDeclineDone;

  /// No description provided for @hostDeclineAction.
  ///
  /// In en, this message translates to:
  /// **'Decline this event'**
  String get hostDeclineAction;

  /// No description provided for @bookedEventNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find that event.'**
  String get bookedEventNotFound;

  /// No description provided for @eventsDeclined.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event was declined} other{{count} events were declined}}'**
  String eventsDeclined(int count);

  /// No description provided for @eventsDrafts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 draft to finish} other{{count} drafts to finish}}'**
  String eventsDrafts(int count);

  /// No description provided for @eventsNewOnWeb.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventsNewOnWeb;

  /// No description provided for @overviewAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get overviewAttention;

  /// No description provided for @overviewAllClear.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get overviewAllClear;

  /// No description provided for @overviewPartnersWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 partner application is waiting} other{{count} partner applications are waiting}}'**
  String overviewPartnersWaiting(int count);

  /// No description provided for @overviewVenuesInReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue is in review} other{{count} venues are in review}}'**
  String overviewVenuesInReview(int count);

  /// No description provided for @overviewVenuesDeclined.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue was declined} other{{count} venues were declined}}'**
  String overviewVenuesDeclined(int count);

  /// No description provided for @overviewVenuesDrafts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 draft to finish} other{{count} drafts to finish}}'**
  String overviewVenuesDrafts(int count);

  /// No description provided for @venueNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request needs an answer} other{{count} requests need an answer}}'**
  String venueNeedsTitle(int count);

  /// No description provided for @venueNeedsText.
  ///
  /// In en, this message translates to:
  /// **'An Event Foxer wants your venue for a package. Answer in time or the request expires.'**
  String get venueNeedsText;

  /// No description provided for @venueReviewRequests.
  ///
  /// In en, this message translates to:
  /// **'Review requests'**
  String get venueReviewRequests;

  /// No description provided for @venueKpiUpcomingShort.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get venueKpiUpcomingShort;

  /// No description provided for @venuePayoutSetupText.
  ///
  /// In en, this message translates to:
  /// **'Link your bank so earnings can reach you.'**
  String get venuePayoutSetupText;

  /// No description provided for @overviewGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String overviewGreetingMorning(String name);

  /// No description provided for @overviewGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String overviewGreetingAfternoon(String name);

  /// No description provided for @overviewGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String overviewGreetingEvening(String name);

  /// No description provided for @overviewGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get overviewGreetingNoName;

  /// No description provided for @firstStepHost.
  ///
  /// In en, this message translates to:
  /// **'Get approved to host at a venue'**
  String get firstStepHost;

  /// No description provided for @firstStepEvent.
  ///
  /// In en, this message translates to:
  /// **'Build your first event'**
  String get firstStepEvent;

  /// No description provided for @firstStepGear.
  ///
  /// In en, this message translates to:
  /// **'List your first item'**
  String get firstStepGear;

  /// No description provided for @firstStepService.
  ///
  /// In en, this message translates to:
  /// **'List your first service'**
  String get firstStepService;

  /// No description provided for @firstStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get firstStepsTitle;

  /// No description provided for @firstStepsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done'**
  String firstStepsDone(int done, int total);

  /// No description provided for @firstStepVenue.
  ///
  /// In en, this message translates to:
  /// **'List your first venue'**
  String get firstStepVenue;

  /// No description provided for @firstStepPayout.
  ///
  /// In en, this message translates to:
  /// **'Connect your payout account'**
  String get firstStepPayout;

  /// No description provided for @firstStepPartner.
  ///
  /// In en, this message translates to:
  /// **'Approve an Event Foxer'**
  String get firstStepPartner;

  /// No description provided for @overviewTodayAhead.
  ///
  /// In en, this message translates to:
  /// **'Today and coming up'**
  String get overviewTodayAhead;

  /// No description provided for @overviewToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get overviewToday;

  /// No description provided for @overviewNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get overviewNumbers;

  /// No description provided for @calendarAllVenuesCount.
  ///
  /// In en, this message translates to:
  /// **'All venues ({count})'**
  String calendarAllVenuesCount(int count);

  /// No description provided for @calendarShowAllVenues.
  ///
  /// In en, this message translates to:
  /// **'Show all venues'**
  String get calendarShowAllVenues;

  /// No description provided for @venuesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or city'**
  String get venuesSearchHint;

  /// No description provided for @venuesSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get venuesSearchClear;

  /// No description provided for @venuesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String venuesFilterAll(int count);

  /// No description provided for @venuesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue} other{{count} venues}}'**
  String venuesCount(int count);

  /// No description provided for @venuesCountOf.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} venues'**
  String venuesCountOf(int shown, int total);

  /// No description provided for @venuesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No venues match.'**
  String get venuesNoMatch;

  /// No description provided for @partnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get partnersTitle;

  /// No description provided for @promotionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get promotionsTitle;

  /// No description provided for @promotionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your promotions.'**
  String get promotionsLoadFailed;

  /// No description provided for @promotionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No promotions yet'**
  String get promotionsEmpty;

  /// No description provided for @promotionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Offer a discount on a venue to draw more bookings.'**
  String get promotionsEmptyBody;

  /// No description provided for @promotionNew.
  ///
  /// In en, this message translates to:
  /// **'New promotion'**
  String get promotionNew;

  /// No description provided for @promotionVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get promotionVenue;

  /// No description provided for @promotionName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get promotionName;

  /// No description provided for @promotionPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent off'**
  String get promotionPercent;

  /// No description provided for @promotionFixed.
  ///
  /// In en, this message translates to:
  /// **'Amount off'**
  String get promotionFixed;

  /// No description provided for @promotionValue.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get promotionValue;

  /// No description provided for @promotionAutoApply.
  ///
  /// In en, this message translates to:
  /// **'Apply automatically'**
  String get promotionAutoApply;

  /// No description provided for @promotionAutoApplyHint.
  ///
  /// In en, this message translates to:
  /// **'Guests get it at checkout without a code.'**
  String get promotionAutoApplyHint;

  /// No description provided for @promotionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create promotion'**
  String get promotionCreate;

  /// No description provided for @promotionCreated.
  ///
  /// In en, this message translates to:
  /// **'Promotion created.'**
  String get promotionCreated;

  /// No description provided for @promotionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Promotion removed.'**
  String get promotionDeleted;

  /// No description provided for @promotionDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get promotionDelete;

  /// No description provided for @promotionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String promotionDeleteTitle(String name);

  /// No description provided for @promotionDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Guests will no longer get this discount.'**
  String get promotionDeleteBody;

  /// No description provided for @promotionNoVenue.
  ///
  /// In en, this message translates to:
  /// **'Add a venue first.'**
  String get promotionNoVenue;

  /// No description provided for @promotionActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get promotionActionFailed;

  /// No description provided for @promotionPercentOff.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String promotionPercentOff(String value);

  /// No description provided for @promotionAmountOff.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String promotionAmountOff(String amount);

  /// No description provided for @promotionAuto.
  ///
  /// In en, this message translates to:
  /// **'automatic'**
  String get promotionAuto;

  /// No description provided for @partnersIntroMayor.
  ///
  /// In en, this message translates to:
  /// **'Event Foxers who want to run events at your venues.'**
  String get partnersIntroMayor;

  /// No description provided for @partnersIntroEvent.
  ///
  /// In en, this message translates to:
  /// **'The venues you can run your events at.'**
  String get partnersIntroEvent;

  /// No description provided for @partnersNeedsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Needs your answer'**
  String get partnersNeedsAnswer;

  /// No description provided for @partnersWaitingForThem.
  ///
  /// In en, this message translates to:
  /// **'Waiting for them'**
  String get partnersWaitingForThem;

  /// No description provided for @partnersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get partnersActive;

  /// No description provided for @partnersPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get partnersPast;

  /// No description provided for @partnersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No partners yet.'**
  String get partnersEmpty;

  /// No description provided for @partnersApplied.
  ///
  /// In en, this message translates to:
  /// **'{name} applied to host at {venue}'**
  String partnersApplied(String name, String venue);

  /// No description provided for @partnersYouInvited.
  ///
  /// In en, this message translates to:
  /// **'You invited {name} to host at {venue}'**
  String partnersYouInvited(String name, String venue);

  /// No description provided for @partnersInvitedYou.
  ///
  /// In en, this message translates to:
  /// **'{venue} invited you to host events there'**
  String partnersInvitedYou(String venue);

  /// No description provided for @partnersYouApplied.
  ///
  /// In en, this message translates to:
  /// **'You applied to host at {venue}'**
  String partnersYouApplied(String venue);

  /// No description provided for @partnersActiveAt.
  ///
  /// In en, this message translates to:
  /// **'{name} at {venue}'**
  String partnersActiveAt(String name, String venue);

  /// No description provided for @partnersAgreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Agreed price: {price}'**
  String partnersAgreedPrice(String price);

  /// No description provided for @partnersApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get partnersApprove;

  /// No description provided for @partnersAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get partnersAccept;

  /// No description provided for @partnersReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get partnersReject;

  /// No description provided for @partnersDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get partnersDecline;

  /// No description provided for @partnersWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get partnersWithdraw;

  /// No description provided for @partnersRevoke.
  ///
  /// In en, this message translates to:
  /// **'End partnership'**
  String get partnersRevoke;

  /// No description provided for @partnersRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'End this partnership?'**
  String get partnersRevokeTitle;

  /// No description provided for @partnersRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be partnered with {venue}.'**
  String partnersRevokeBody(String name, String venue);

  /// No description provided for @partnersRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Say no to this?'**
  String get partnersRejectTitle;

  /// No description provided for @partnersRejectBody.
  ///
  /// In en, this message translates to:
  /// **'They will be told you said no.'**
  String get partnersRejectBody;

  /// No description provided for @partnersApproved.
  ///
  /// In en, this message translates to:
  /// **'Done. They\'ve been told.'**
  String get partnersApproved;

  /// No description provided for @partnersRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined. They\'ve been told.'**
  String get partnersRejected;

  /// No description provided for @partnersWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn.'**
  String get partnersWithdrawn;

  /// No description provided for @partnersRevoked.
  ///
  /// In en, this message translates to:
  /// **'Partnership ended.'**
  String get partnersRevoked;

  /// No description provided for @partnersActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get partnersActionFailed;

  /// No description provided for @partnersStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get partnersStatusRejected;

  /// No description provided for @partnersStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get partnersStatusRevoked;

  /// No description provided for @venueApplyToHost.
  ///
  /// In en, this message translates to:
  /// **'Apply to host events here'**
  String get venueApplyToHost;

  /// No description provided for @venueHostingHere.
  ///
  /// In en, this message translates to:
  /// **'You host events here'**
  String get venueHostingHere;

  /// No description provided for @partnersOpenRow.
  ///
  /// In en, this message translates to:
  /// **'Venue partners'**
  String get partnersOpenRow;

  /// No description provided for @partnersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite an Event Foxer'**
  String get partnersInvite;

  /// No description provided for @partnersInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an Event Foxer'**
  String get partnersInviteTitle;

  /// No description provided for @partnersInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Search Event Foxers'**
  String get partnersInviteHint;

  /// No description provided for @partnersInviteNone.
  ///
  /// In en, this message translates to:
  /// **'No Event Foxers found.'**
  String get partnersInviteNone;

  /// No description provided for @partnersChooseVenue.
  ///
  /// In en, this message translates to:
  /// **'Which venue?'**
  String get partnersChooseVenue;

  /// No description provided for @partnersInviteNoVenue.
  ///
  /// In en, this message translates to:
  /// **'You need a live venue to invite someone.'**
  String get partnersInviteNoVenue;

  /// No description provided for @partnersInviteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite {name}?'**
  String partnersInviteConfirmTitle(String name);

  /// No description provided for @partnersInviteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They\'ll be asked to host events at {venue}.'**
  String partnersInviteConfirmBody(String venue);

  /// No description provided for @partnersInviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get partnersInviteAction;

  /// No description provided for @partnersInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent.'**
  String get partnersInviteSent;

  /// No description provided for @partnersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to a venue'**
  String get partnersApply;

  /// No description provided for @partnersApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a venue'**
  String get partnersApplyTitle;

  /// No description provided for @partnersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search venues'**
  String get partnersSearchHint;

  /// No description provided for @partnersApplyNone.
  ///
  /// In en, this message translates to:
  /// **'No venues found.'**
  String get partnersApplyNone;

  /// No description provided for @partnersAlready.
  ///
  /// In en, this message translates to:
  /// **'Already on your list'**
  String get partnersAlready;

  /// No description provided for @partnersApplyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply to {venue}?'**
  String partnersApplyConfirmTitle(String venue);

  /// No description provided for @partnersApplyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The venue\'s Mayor will be asked to approve.'**
  String get partnersApplyConfirmBody;

  /// No description provided for @partnersApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get partnersApplyAction;

  /// No description provided for @partnersApplySent.
  ///
  /// In en, this message translates to:
  /// **'Applied. The Mayor has been told.'**
  String get partnersApplySent;

  /// No description provided for @studioTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New venue'**
  String get studioTitleNew;

  /// No description provided for @studioTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit venue'**
  String get studioTitleEdit;

  /// No description provided for @studioStepBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get studioStepBasics;

  /// No description provided for @studioStepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get studioStepLocation;

  /// No description provided for @studioStepAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get studioStepAvailability;

  /// No description provided for @studioAvailabilityHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to close it, and again to open it. Citizens can\'t book closed days.'**
  String get studioAvailabilityHint;

  /// No description provided for @studioAvailabilityHintSaved.
  ///
  /// In en, this message translates to:
  /// **'Tap an open day to close it, and again to open it. Booked days stay as they are. Changes save at once.'**
  String get studioAvailabilityHintSaved;

  /// No description provided for @studioDayBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get studioDayBooked;

  /// No description provided for @studioDayClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed by you'**
  String get studioDayClosed;

  /// No description provided for @studioDayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get studioDayOpen;

  /// No description provided for @studioDaysClosedCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No days closed} =1{1 day closed} other{{n} days closed}}'**
  String studioDaysClosedCount(int n);

  /// No description provided for @studioDayFailed.
  ///
  /// In en, this message translates to:
  /// **'That day didn\'t change. Try again.'**
  String get studioDayFailed;

  /// No description provided for @studioPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get studioPrevMonth;

  /// No description provided for @studioNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get studioNextMonth;

  /// No description provided for @studioDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}, {state}'**
  String studioDaySemantics(String date, String state);

  /// No description provided for @studioStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studioStepReview;

  /// No description provided for @studioName.
  ///
  /// In en, this message translates to:
  /// **'Venue name'**
  String get studioName;

  /// No description provided for @studioDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe your venue'**
  String get studioDescription;

  /// No description provided for @studioCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity (guests)'**
  String get studioCapacity;

  /// No description provided for @studioCategory.
  ///
  /// In en, this message translates to:
  /// **'Type of venue'**
  String get studioCategory;

  /// No description provided for @studioCategoryIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get studioCategoryIndoor;

  /// No description provided for @studioCategoryOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get studioCategoryOutdoor;

  /// No description provided for @studioCategoryHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get studioCategoryHotel;

  /// No description provided for @studioCategoryBeachResort.
  ///
  /// In en, this message translates to:
  /// **'Beach resort'**
  String get studioCategoryBeachResort;

  /// No description provided for @studioCategoryGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get studioCategoryGarden;

  /// No description provided for @studioCategoryMix.
  ///
  /// In en, this message translates to:
  /// **'Indoor and outdoor'**
  String get studioCategoryMix;

  /// No description provided for @studioCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get studioCategoryOther;

  /// No description provided for @studioAddress.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get studioAddress;

  /// No description provided for @studioCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get studioCity;

  /// No description provided for @studioDistrict.
  ///
  /// In en, this message translates to:
  /// **'Barangay'**
  String get studioDistrict;

  /// No description provided for @studioMissingDistrict.
  ///
  /// In en, this message translates to:
  /// **'Province, city and barangay'**
  String get studioMissingDistrict;

  /// No description provided for @studioState.
  ///
  /// In en, this message translates to:
  /// **'State or province'**
  String get studioState;

  /// No description provided for @studioCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get studioCountry;

  /// No description provided for @studioServiceArea.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get studioServiceArea;

  /// No description provided for @studioServiceAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin where your venue is, then set how far around it your area reaches.'**
  String get studioServiceAreaHint;

  /// No description provided for @studioRadius.
  ///
  /// In en, this message translates to:
  /// **'Radius'**
  String get studioRadius;

  /// No description provided for @studioCoverage.
  ///
  /// In en, this message translates to:
  /// **'Where is it available?'**
  String get studioCoverage;

  /// No description provided for @coverageLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get coverageLocal;

  /// No description provided for @coverageLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Within the immediate locality or barangay.'**
  String get coverageLocalHint;

  /// No description provided for @coverageMunicipal.
  ///
  /// In en, this message translates to:
  /// **'Municipal'**
  String get coverageMunicipal;

  /// No description provided for @coverageMunicipalHint.
  ///
  /// In en, this message translates to:
  /// **'Within the municipality or town.'**
  String get coverageMunicipalHint;

  /// No description provided for @coverageCity.
  ///
  /// In en, this message translates to:
  /// **'City-wide'**
  String get coverageCity;

  /// No description provided for @coverageCityHint.
  ///
  /// In en, this message translates to:
  /// **'Throughout the city.'**
  String get coverageCityHint;

  /// No description provided for @coverageProvince.
  ///
  /// In en, this message translates to:
  /// **'Province-wide'**
  String get coverageProvince;

  /// No description provided for @coverageProvinceHint.
  ///
  /// In en, this message translates to:
  /// **'Across the entire province.'**
  String get coverageProvinceHint;

  /// No description provided for @coverageNational.
  ///
  /// In en, this message translates to:
  /// **'National'**
  String get coverageNational;

  /// No description provided for @coverageNationalHint.
  ///
  /// In en, this message translates to:
  /// **'Throughout the country.'**
  String get coverageNationalHint;

  /// No description provided for @coverageInternational.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get coverageInternational;

  /// No description provided for @coverageInternationalHint.
  ///
  /// In en, this message translates to:
  /// **'Across more than one country.'**
  String get coverageInternationalHint;

  /// No description provided for @venueCoverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get venueCoverageLabel;

  /// No description provided for @studioRadiusValue.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String studioRadiusValue(int meters);

  /// No description provided for @studioOverlap.
  ///
  /// In en, this message translates to:
  /// **'This area overlaps {names}. Move the pin or shrink the radius.'**
  String studioOverlap(String names);

  /// No description provided for @studioNoPin.
  ///
  /// In en, this message translates to:
  /// **'No pin yet'**
  String get studioNoPin;

  /// No description provided for @studioPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Add 1 to 5 photos. You can pick several at once. The first is the cover.'**
  String get studioPhotosHint;

  /// No description provided for @studioAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get studioAddPhotos;

  /// No description provided for @studioPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get studioPhotoUploading;

  /// No description provided for @studioPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'That photo didn\'t upload. Try again.'**
  String get studioPhotoFailed;

  /// No description provided for @studioIncluded.
  ///
  /// In en, this message translates to:
  /// **'What guests get'**
  String get studioIncluded;

  /// No description provided for @studioSpaceType.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get studioSpaceType;

  /// No description provided for @studioAmenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get studioAmenities;

  /// No description provided for @studioTechAv.
  ///
  /// In en, this message translates to:
  /// **'Tech and AV'**
  String get studioTechAv;

  /// No description provided for @studioStaffing.
  ///
  /// In en, this message translates to:
  /// **'Staffing'**
  String get studioStaffing;

  /// No description provided for @studioPolicies.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get studioPolicies;

  /// No description provided for @studioAddCustom.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get studioAddCustom;

  /// No description provided for @studioPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get studioPrice;

  /// No description provided for @studioBillingRate.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get studioBillingRate;

  /// No description provided for @studioRateHourly.
  ///
  /// In en, this message translates to:
  /// **'Hourly'**
  String get studioRateHourly;

  /// No description provided for @studioRateDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get studioRateDaily;

  /// No description provided for @studioRateWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get studioRateWeekly;

  /// No description provided for @studioRateMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get studioRateMonthly;

  /// No description provided for @studioRateYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get studioRateYearly;

  /// No description provided for @studioRateOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get studioRateOneTime;

  /// No description provided for @studioExtraGuest.
  ///
  /// In en, this message translates to:
  /// **'Extra guest fee (optional)'**
  String get studioExtraGuest;

  /// No description provided for @studioCancellation.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy'**
  String get studioCancellation;

  /// No description provided for @studioCancelFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get studioCancelFlexible;

  /// No description provided for @studioCancelFlexibleHint.
  ///
  /// In en, this message translates to:
  /// **'Guests get some or all of their money back if they cancel in time.'**
  String get studioCancelFlexibleHint;

  /// No description provided for @studioCancelNonRefundable.
  ///
  /// In en, this message translates to:
  /// **'Non-refundable'**
  String get studioCancelNonRefundable;

  /// No description provided for @studioCancelNonRefundableHint.
  ///
  /// In en, this message translates to:
  /// **'Guests get nothing back if they cancel.'**
  String get studioCancelNonRefundableHint;

  /// No description provided for @studioCancelRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get studioCancelRefund;

  /// No description provided for @studioCancelDeadline.
  ///
  /// In en, this message translates to:
  /// **'If they cancel at least'**
  String get studioCancelDeadline;

  /// No description provided for @studioCancelPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String studioCancelPercent(int percent);

  /// No description provided for @studioCancelBefore.
  ///
  /// In en, this message translates to:
  /// **'{when} before'**
  String studioCancelBefore(String when);

  /// No description provided for @studioCancelPreview.
  ///
  /// In en, this message translates to:
  /// **'Guests will see: {terms}'**
  String studioCancelPreview(String terms);

  /// No description provided for @cancelTermsFlexible.
  ///
  /// In en, this message translates to:
  /// **'{percent}% refund if cancelled at least {when} before the booking.'**
  String cancelTermsFlexible(int percent, String when);

  /// No description provided for @cancelTermsNonRefundable.
  ///
  /// In en, this message translates to:
  /// **'Non-refundable: no refund if the booking is cancelled.'**
  String get cancelTermsNonRefundable;

  /// No description provided for @cancelTermsHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String cancelTermsHours(int n);

  /// No description provided for @cancelTermsDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String cancelTermsDays(int n);

  /// No description provided for @studioReviewReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to send for review'**
  String get studioReviewReady;

  /// No description provided for @studioReviewMissing.
  ///
  /// In en, this message translates to:
  /// **'Still to fill in'**
  String get studioReviewMissing;

  /// No description provided for @studioMissingName.
  ///
  /// In en, this message translates to:
  /// **'Venue name'**
  String get studioMissingName;

  /// No description provided for @studioMissingCategory.
  ///
  /// In en, this message translates to:
  /// **'Type of venue'**
  String get studioMissingCategory;

  /// No description provided for @studioMissingDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get studioMissingDescription;

  /// No description provided for @studioMissingCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get studioMissingCapacity;

  /// No description provided for @studioMissingAddress.
  ///
  /// In en, this message translates to:
  /// **'Address, city and country'**
  String get studioMissingAddress;

  /// No description provided for @studioMissingLocation.
  ///
  /// In en, this message translates to:
  /// **'A pin on the map'**
  String get studioMissingLocation;

  /// No description provided for @studioMissingPhotos.
  ///
  /// In en, this message translates to:
  /// **'At least one photo'**
  String get studioMissingPhotos;

  /// No description provided for @studioMissingPrice.
  ///
  /// In en, this message translates to:
  /// **'A price'**
  String get studioMissingPrice;

  /// No description provided for @studioRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get studioRequiredField;

  /// No description provided for @studioStepNeeds.
  ///
  /// In en, this message translates to:
  /// **'Fill in to continue: {items}'**
  String studioStepNeeds(String items);

  /// No description provided for @studioNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studioNext;

  /// No description provided for @studioBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get studioBack;

  /// No description provided for @studioSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get studioSaveDraft;

  /// No description provided for @studioSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get studioSubmit;

  /// No description provided for @studioSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get studioSaveChanges;

  /// No description provided for @studioSavedDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get studioSavedDraft;

  /// No description provided for @studioSaveDraftShort.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get studioSaveDraftShort;

  /// A step under the studio's step bar: number and name.
  ///
  /// In en, this message translates to:
  /// **'{n} · {name}'**
  String studioStepLabel(int n, String name);

  /// No description provided for @studioNoteDraft.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total} · Nothing is public until you submit it for review.'**
  String studioNoteDraft(int n, int total);

  /// No description provided for @studioNoteLive.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total} · Changes show once you save them.'**
  String studioNoteLive(int n, int total);

  /// No description provided for @studioDraftNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Add the venue\'s name first, then you can save it as a draft.'**
  String get studioDraftNeedsName;

  /// No description provided for @studioLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get studioLeaveTitle;

  /// No description provided for @studioLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes aren\'t saved yet. Save them as a draft to come back to later.'**
  String get studioLeaveBody;

  /// No description provided for @studioLeaveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get studioLeaveKeep;

  /// No description provided for @studioLeaveDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get studioLeaveDiscard;

  /// No description provided for @studioSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent for review. We\'ll tell you when it\'s live.'**
  String get studioSubmitted;

  /// No description provided for @studioSavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get studioSavedChanges;

  /// No description provided for @studioSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save that. Try again.'**
  String get studioSaveFailed;

  /// No description provided for @studioOverlapRefused.
  ///
  /// In en, this message translates to:
  /// **'Another venue already covers part of this area. Move the pin.'**
  String get studioOverlapRefused;

  /// No description provided for @studioLiveNote.
  ///
  /// In en, this message translates to:
  /// **'This venue is live. Your changes show to guests as soon as you save.'**
  String get studioLiveNote;

  /// No description provided for @studioUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get studioUseMyLocation;

  /// No description provided for @studioLocateDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off for this app. Allow it in your phone\'s settings, or tap the map instead.'**
  String get studioLocateDenied;

  /// No description provided for @studioLocateOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on your phone\'s location, or tap the map instead.'**
  String get studioLocateOff;

  /// No description provided for @studioLocateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find where you are. Tap the map instead.'**
  String get studioLocateFailed;

  /// No description provided for @studioPhotoFailedWhy.
  ///
  /// In en, this message translates to:
  /// **'That photo didn\'t upload: {reason}'**
  String studioPhotoFailedWhy(String reason);

  /// No description provided for @studioPhotosFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} photos didn\'t upload. Try again.'**
  String studioPhotosFailed(int count);

  /// No description provided for @studioPhotosFailedWhy.
  ///
  /// In en, this message translates to:
  /// **'{count} photos didn\'t upload: {reason}'**
  String studioPhotosFailedWhy(int count, String reason);

  /// No description provided for @studioMapNeedsToken.
  ///
  /// In en, this message translates to:
  /// **'The map isn\'t available, so the pin can\'t be placed.'**
  String get studioMapNeedsToken;

  /// No description provided for @venueHubEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get venueHubEdit;

  /// No description provided for @venueHubEditHint.
  ///
  /// In en, this message translates to:
  /// **'Name, photos, location, pricing'**
  String get venueHubEditHint;

  /// No description provided for @venueHubAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get venueHubAvailability;

  /// No description provided for @venueHubAvailabilityHint.
  ///
  /// In en, this message translates to:
  /// **'See bookings and close days'**
  String get venueHubAvailabilityHint;

  /// No description provided for @venueHubPublic.
  ///
  /// In en, this message translates to:
  /// **'View public page'**
  String get venueHubPublic;

  /// No description provided for @venueHubPublicHint.
  ///
  /// In en, this message translates to:
  /// **'How guests see it'**
  String get venueHubPublicHint;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @earningsPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get earningsPending;

  /// No description provided for @earningsPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get earningsPaid;

  /// No description provided for @earningsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent payouts'**
  String get earningsRecent;

  /// No description provided for @earningsNone.
  ///
  /// In en, this message translates to:
  /// **'No payouts yet. They appear after a guest is checked in.'**
  String get earningsNone;

  /// No description provided for @earningsSetup.
  ///
  /// In en, this message translates to:
  /// **'Payout setup'**
  String get earningsSetup;

  /// No description provided for @earningsSetupReady.
  ///
  /// In en, this message translates to:
  /// **'Payouts are on'**
  String get earningsSetupReady;

  /// No description provided for @earningsSetupReadyHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be paid to your bank account.'**
  String get earningsSetupReadyHint;

  /// No description provided for @earningsSetupStart.
  ///
  /// In en, this message translates to:
  /// **'Set up payouts'**
  String get earningsSetupStart;

  /// No description provided for @earningsSetupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish payout setup'**
  String get earningsSetupFinish;

  /// No description provided for @earningsSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Opens Stripe\'s secure form. It asks for your bank and identity details.'**
  String get earningsSetupHint;

  /// No description provided for @payoutSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open payout setup. Check your connection and try again.'**
  String get payoutSetupFailed;

  /// No description provided for @payoutPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get payoutPending;

  /// No description provided for @payoutPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payoutPaid;

  /// No description provided for @payoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get payoutFailed;

  /// No description provided for @payoutSourceVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue booking'**
  String get payoutSourceVenue;

  /// No description provided for @payoutSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get payoutSourceOther;

  /// No description provided for @payoutUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming payouts'**
  String get payoutUpcomingTitle;

  /// No description provided for @payoutUpcomingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming payouts.'**
  String get payoutUpcomingEmpty;

  /// No description provided for @payoutUpcomingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upcoming payouts couldn\'t load.'**
  String get payoutUpcomingLoadFailed;

  /// No description provided for @payoutUpcomingGear.
  ///
  /// In en, this message translates to:
  /// **'Gear booking'**
  String get payoutUpcomingGear;

  /// No description provided for @payoutUpcomingService.
  ///
  /// In en, this message translates to:
  /// **'Service booking'**
  String get payoutUpcomingService;

  /// No description provided for @payoutWaitOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold. Contact support for details.'**
  String get payoutWaitOnHold;

  /// No description provided for @payoutWaitBookingDisputed.
  ///
  /// In en, this message translates to:
  /// **'Waiting: the client reported a problem, and our team is reviewing it.'**
  String get payoutWaitBookingDisputed;

  /// No description provided for @payoutWaitPaymentDisputed.
  ///
  /// In en, this message translates to:
  /// **'Waiting: the client\'s bank is disputing the payment.'**
  String get payoutWaitPaymentDisputed;

  /// No description provided for @payoutWaitRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a refund on this booking to be settled.'**
  String get payoutWaitRefundPending;

  /// No description provided for @payoutWaitAgreementDisputed.
  ///
  /// In en, this message translates to:
  /// **'Waiting: a dispute about your agreement with FoxPassport is being reviewed.'**
  String get payoutWaitAgreementDisputed;

  /// No description provided for @payoutWaitBookingNotOver.
  ///
  /// In en, this message translates to:
  /// **'Payable from {date}, 72 hours after the booking ends.'**
  String payoutWaitBookingNotOver(String date);

  /// No description provided for @payoutWaitProtectionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Payable from {date}, if the client doesn\'t report a problem.'**
  String payoutWaitProtectionPeriod(String date);

  /// No description provided for @payoutWaitBookingNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the booking to be completed.'**
  String get payoutWaitBookingNotCompleted;

  /// No description provided for @payoutSentAs.
  ///
  /// In en, this message translates to:
  /// **'Sent as {currency} {amount} (1 {currency} = {rate} {from})'**
  String payoutSentAs(String currency, String amount, String rate, String from);

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @moreSectionGrow.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get moreSectionGrow;

  /// No description provided for @moreSectionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get moreSectionYou;

  /// No description provided for @moreSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get moreSectionAccount;

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsTitle;

  /// No description provided for @requestsIntro.
  ///
  /// In en, this message translates to:
  /// **'People adding your venue to their events. Confirm the ones you can host.'**
  String get requestsIntro;

  /// No description provided for @requestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. When someone adds your venue to their event, it shows up here.'**
  String get requestsEmpty;

  /// No description provided for @requestFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String requestFrom(String name);

  /// No description provided for @requestReplyBy.
  ///
  /// In en, this message translates to:
  /// **'Reply by {date}'**
  String requestReplyBy(String date);

  /// No description provided for @requestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get requestAccept;

  /// No description provided for @requestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get requestDecline;

  /// No description provided for @requestDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestDetailTitle;

  /// No description provided for @requestWantsVenue.
  ///
  /// In en, this message translates to:
  /// **'wants your venue in the package'**
  String get requestWantsVenue;

  /// No description provided for @requestRowVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get requestRowVenue;

  /// No description provided for @requestRowDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get requestRowDate;

  /// No description provided for @requestRowPrice.
  ///
  /// In en, this message translates to:
  /// **'Your price'**
  String get requestRowPrice;

  /// No description provided for @requestRowAnswerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by'**
  String get requestRowAnswerBy;

  /// No description provided for @requestAcceptFull.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get requestAcceptFull;

  /// No description provided for @requestDeclineHint.
  ///
  /// In en, this message translates to:
  /// **'If you decline, you pick a short reason and the Event Foxer can swap in another venue.'**
  String get requestDeclineHint;

  /// No description provided for @requestGone.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer here.'**
  String get requestGone;

  /// No description provided for @requestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted.'**
  String get requestAccepted;

  /// No description provided for @requestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined.'**
  String get requestDeclined;

  /// No description provided for @requestDeclineBooked.
  ///
  /// In en, this message translates to:
  /// **'Decline this booking'**
  String get requestDeclineBooked;

  /// No description provided for @requestDeclineBusy.
  ///
  /// In en, this message translates to:
  /// **'I\'m busy then'**
  String get requestDeclineBusy;

  /// No description provided for @requestDeclineBookedTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this booking?'**
  String get requestDeclineBookedTitle;

  /// No description provided for @requestDeclineBookedBody.
  ///
  /// In en, this message translates to:
  /// **'The event host and the citizen are told, and the host is asked to replace you. You cannot undo this.'**
  String get requestDeclineBookedBody;

  /// No description provided for @requestDeclinedBooked.
  ///
  /// In en, this message translates to:
  /// **'You declined. The host and the citizen were told.'**
  String get requestDeclinedBooked;

  /// No description provided for @requestActionFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update that request. Try again.'**
  String get requestActionFailed;

  /// No description provided for @requestDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get requestDeclineTitle;

  /// No description provided for @requestDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'They\'ll be told you can\'t host it.'**
  String get requestDeclineBody;

  /// No description provided for @requestStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Needs your reply'**
  String get requestStatusAwaiting;

  /// No description provided for @requestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get requestStatusPending;

  /// No description provided for @requestStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get requestStatusApproved;

  /// No description provided for @requestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get requestStatusRejected;

  /// No description provided for @requestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestStatusCancelled;

  /// No description provided for @listingsVenuesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t listed a venue yet. Add one on the web.'**
  String get listingsVenuesEmpty;

  /// No description provided for @listingsEventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created an event yet. Tap New event to start one.'**
  String get listingsEventsEmpty;

  /// No description provided for @listingStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get listingStatusDraft;

  /// No description provided for @listingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get listingStatusPending;

  /// No description provided for @listingStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get listingStatusLive;

  /// No description provided for @listingStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get listingStatusRejected;

  /// No description provided for @listingStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get listingStatusArchived;

  /// No description provided for @myQrTitle.
  ///
  /// In en, this message translates to:
  /// **'My QR'**
  String get myQrTitle;

  /// No description provided for @myQrHint.
  ///
  /// In en, this message translates to:
  /// **'Show this at the door to be checked in. Anyone who scans it with their camera sees only your name and photo.'**
  String get myQrHint;

  /// No description provided for @myQrReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace my QR'**
  String get myQrReplace;

  /// No description provided for @myQrReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your QR?'**
  String get myQrReplaceTitle;

  /// No description provided for @myQrReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Your current QR stops working at once, and anyone who saved it can no longer use it.'**
  String get myQrReplaceBody;

  /// No description provided for @myQrKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get myQrKeep;

  /// No description provided for @myQrReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get myQrReplaceConfirm;

  /// No description provided for @myQrReplaced.
  ///
  /// In en, this message translates to:
  /// **'Your QR was replaced.'**
  String get myQrReplaced;

  /// No description provided for @myQrReplaceFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t replace your QR. Your current one still works.'**
  String get myQrReplaceFailed;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkInTitle;

  /// No description provided for @checkInIntro.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR in a guest\'s FoxPassport app. They find it under My QR.'**
  String get checkInIntro;

  /// No description provided for @checkInScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a guest'**
  String get checkInScan;

  /// No description provided for @checkInScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a guest\'s QR'**
  String get checkInScanTitle;

  /// No description provided for @checkInScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR in their FoxPassport app.'**
  String get checkInScanHint;

  /// No description provided for @checkInTorch.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get checkInTorch;

  /// No description provided for @checkInCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in your phone\'s settings.'**
  String get checkInCameraDenied;

  /// No description provided for @checkInCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available right now.'**
  String get checkInCameraFailed;

  /// No description provided for @checkInFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check that person in. Try again.'**
  String get checkInFailed;

  /// No description provided for @checkInClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get checkInClose;

  /// No description provided for @doorTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Who runs the door'**
  String get doorTeamTitle;

  /// No description provided for @doorTeamHint.
  ///
  /// In en, this message translates to:
  /// **'Only these people check guests in.'**
  String get doorTeamHint;

  /// No description provided for @doorRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get doorRoleOwner;

  /// No description provided for @doorRoleOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get doorRoleOrganizer;

  /// No description provided for @doorRoleHelper.
  ///
  /// In en, this message translates to:
  /// **'Door helper'**
  String get doorRoleHelper;

  /// No description provided for @doorRoleVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue staff'**
  String get doorRoleVenue;

  /// No description provided for @checkInNotPersonal.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a FoxPassport QR. Ask them to open My QR.'**
  String get checkInNotPersonal;

  /// No description provided for @checkInDoneNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is checked in.'**
  String checkInDoneNamed(String name);

  /// No description provided for @checkInDoneAt.
  ///
  /// In en, this message translates to:
  /// **'{name} is checked in at {event}.'**
  String checkInDoneAt(String name, String event);

  /// No description provided for @checkInChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Which event?'**
  String get checkInChooseTitle;

  /// No description provided for @checkInChooseBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is on more than one event right now.'**
  String checkInChooseBody(String name);

  /// No description provided for @checkInDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} said no to this invitation'**
  String checkInDeclinedTitle(String name);

  /// No description provided for @checkInDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'Ask if they have changed their mind. If they say yes, the invitation is accepted and they are checked in.'**
  String get checkInDeclinedBody;

  /// No description provided for @checkInDeclinedNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get checkInDeclinedNotNow;

  /// No description provided for @checkInDeclinedYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, check them in'**
  String get checkInDeclinedYes;

  /// No description provided for @blockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedTitle;

  /// No description provided for @blockedBody.
  ///
  /// In en, this message translates to:
  /// **'Blocked people can\'t send you a new follow request. You can unblock anyone at any time.'**
  String get blockedBody;

  /// No description provided for @blockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedEmpty;

  /// No description provided for @blockedUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUnblock;

  /// No description provided for @blockedUnblocked.
  ///
  /// In en, this message translates to:
  /// **'{name} was unblocked.'**
  String blockedUnblocked(String name);

  /// No description provided for @blockedUnblockFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t unblock them. Try again.'**
  String get blockedUnblockFailed;

  /// No description provided for @passwordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get passwordConfirm;

  /// No description provided for @passwordSave.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get passwordSave;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get passwordChanged;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change your password. Try again.'**
  String get passwordChangeFailed;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. You\'ll lose access to your account, bookings, badges and stamps, and your listings will be taken down. Some records, such as bookings, payments, reviews and messages, are kept without your profile. Cancel any active bookings first.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountType.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountType;

  /// No description provided for @deleteAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountMismatch;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete your account. Try again.'**
  String get deleteAccountFailed;

  /// No description provided for @currencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Show prices in'**
  String get currencyTitle;

  /// No description provided for @currencyAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get currencyAuto;

  /// No description provided for @currencyAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Based on where you are'**
  String get currencyAutoHint;

  /// No description provided for @currencyBasedOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Based on your location'**
  String get currencyBasedOnLocation;

  /// No description provided for @currencyChargedIn.
  ///
  /// In en, this message translates to:
  /// **'You are charged {amount}.'**
  String currencyChargedIn(String amount);

  /// No description provided for @currencyApprox.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}'**
  String currencyApprox(String amount);

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchPeople;

  /// No description provided for @searchHostedBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String searchHostedBy(String name);

  /// No description provided for @eventBook.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get eventBook;

  /// No description provided for @joinFactWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get joinFactWhen;

  /// No description provided for @joinFactPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get joinFactPrice;

  /// No description provided for @joinFactWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get joinFactWhere;

  /// No description provided for @joinFactSpots.
  ///
  /// In en, this message translates to:
  /// **'Spots'**
  String get joinFactSpots;

  /// No description provided for @joinWhenYouPick.
  ///
  /// In en, this message translates to:
  /// **'You pick the date'**
  String get joinWhenYouPick;

  /// No description provided for @joinFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get joinFull;

  /// No description provided for @joinImIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in · {price}'**
  String joinImIn(String price);

  /// No description provided for @joinGetTicket.
  ///
  /// In en, this message translates to:
  /// **'Get my ticket · {price}'**
  String joinGetTicket(String price);

  /// No description provided for @joinYoureGoing.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get joinYoureGoing;

  /// No description provided for @joinShowAtDoor.
  ///
  /// In en, this message translates to:
  /// **'Show your ticket at the door.'**
  String get joinShowAtDoor;

  /// No description provided for @eventIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get eventIncluded;

  /// No description provided for @eventRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get eventRequiredLabel;

  /// No description provided for @eventIncludedCount.
  ///
  /// In en, this message translates to:
  /// **'{included} of {total} included'**
  String eventIncludedCount(int included, int total);

  /// No description provided for @eventWhenSub.
  ///
  /// In en, this message translates to:
  /// **'Free days shown next'**
  String get eventWhenSub;

  /// No description provided for @eventOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Switch off what you do not need.'**
  String get eventOptionalHint;

  /// No description provided for @eventOptionalHintPerEvent.
  ///
  /// In en, this message translates to:
  /// **'Switch off what you do not need. This package has one price for the whole event, so it stays the same.'**
  String get eventOptionalHintPerEvent;

  /// No description provided for @eventPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get eventPackage;

  /// No description provided for @eventHostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name}'**
  String eventHostedBy(String name);

  /// No description provided for @eventSpotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} spots left'**
  String eventSpotsLeft(int count);

  /// No description provided for @eventFull.
  ///
  /// In en, this message translates to:
  /// **'This event is full.'**
  String get eventFull;

  /// No description provided for @eventWaitlistFull.
  ///
  /// In en, this message translates to:
  /// **'This event is full. Join the waitlist: when a spot opens, it\'s held for you for 2 hours.'**
  String get eventWaitlistFull;

  /// No description provided for @eventWaitlistOn.
  ///
  /// In en, this message translates to:
  /// **'You\'re number {position} of {total} on the waitlist. When a spot opens, it\'s held for you for 2 hours.'**
  String eventWaitlistOn(int position, int total);

  /// No description provided for @eventWaitlistOnNoPlace.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist. When a spot opens, it\'s held for you for 2 hours.'**
  String get eventWaitlistOnNoPlace;

  /// No description provided for @eventWaitlistOpened.
  ///
  /// In en, this message translates to:
  /// **'A spot opened up. Book now before it fills again.'**
  String get eventWaitlistOpened;

  /// No description provided for @eventWaitlistJoin.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get eventWaitlistJoin;

  /// No description provided for @eventWaitlistLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave waitlist'**
  String get eventWaitlistLeave;

  /// No description provided for @eventWaitlistJoined.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist.'**
  String get eventWaitlistJoined;

  /// No description provided for @eventWaitlistLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the waitlist.'**
  String get eventWaitlistLeft;

  /// No description provided for @eventWaitlistFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get eventWaitlistFailed;

  /// No description provided for @waitlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Waitlist'**
  String get waitlistTitle;

  /// No description provided for @waitlistNote.
  ///
  /// In en, this message translates to:
  /// **'When a spot opens, we hold it for you for 2 hours. Nothing is booked or charged.'**
  String get waitlistNote;

  /// No description provided for @waitlistJoinedOn.
  ///
  /// In en, this message translates to:
  /// **'On the waitlist since {date}'**
  String waitlistJoinedOn(String date);

  /// No description provided for @waitlistLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the waitlist?'**
  String get waitlistLeaveTitle;

  /// No description provided for @waitlistLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You lose your place in line for {event}. If you join again, you start at the back.'**
  String waitlistLeaveBody(String event);

  /// No description provided for @eventWaitlistHeld.
  ///
  /// In en, this message translates to:
  /// **'A spot is held for you until {time}. Book it before then, or it goes to the next person.'**
  String eventWaitlistHeld(String time);

  /// No description provided for @waitlistHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'Spot held for you until {time}'**
  String waitlistHeldUntil(String time);

  /// No description provided for @waitlistStay.
  ///
  /// In en, this message translates to:
  /// **'Stay on it'**
  String get waitlistStay;

  /// No description provided for @waitlistLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your waitlist.'**
  String get waitlistLoadFailed;

  /// No description provided for @eventNotPriced.
  ///
  /// In en, this message translates to:
  /// **'This event has no price yet, so it cannot be booked.'**
  String get eventNotPriced;

  /// No description provided for @eventBookingOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Booking opens for you on {when}.'**
  String eventBookingOpensOn(String when);

  /// No description provided for @eventBookingOpensWithPriority.
  ///
  /// In en, this message translates to:
  /// **'Booking opens on {when}. Citizens with a verified ID can book from {priorityWhen}.'**
  String eventBookingOpensWithPriority(String when, String priorityWhen);

  /// No description provided for @eventBookingVerifiedNow.
  ///
  /// In en, this message translates to:
  /// **'Citizens with a verified ID can book now. Booking opens for everyone on {when}.'**
  String eventBookingVerifiedNow(String when);

  /// No description provided for @eventBookingEarlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Your ID is verified, so you can book now. Booking opens for everyone on {when}.'**
  String eventBookingEarlyAccess(String when);

  /// No description provided for @eventLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this event.'**
  String get eventLoadFailed;

  /// No description provided for @eventRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item left out} other{{count} items left out}}'**
  String eventRemoved(int count);

  /// No description provided for @eventSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample event'**
  String get eventSampleNote;

  /// No description provided for @bookPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get bookPackage;

  /// No description provided for @ticketCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get ticketCancel;

  /// No description provided for @ticketRequestChange.
  ///
  /// In en, this message translates to:
  /// **'Request a change'**
  String get ticketRequestChange;

  /// No description provided for @editRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a change'**
  String get editRequestTitle;

  /// No description provided for @editRequestGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get editRequestGuests;

  /// No description provided for @editRequestDates.
  ///
  /// In en, this message translates to:
  /// **'Change the dates'**
  String get editRequestDates;

  /// No description provided for @editRequestReason.
  ///
  /// In en, this message translates to:
  /// **'Why the change? (optional)'**
  String get editRequestReason;

  /// No description provided for @editRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get editRequestSend;

  /// No description provided for @editRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The venue will answer soon.'**
  String get editRequestSent;

  /// No description provided for @editRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send that request. Try again.'**
  String get editRequestFailed;

  /// No description provided for @editRequestWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get editRequestWithdraw;

  /// No description provided for @editRequestWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn.'**
  String get editRequestWithdrawn;

  /// No description provided for @editRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the venue'**
  String get editRequestPending;

  /// No description provided for @editRequestApplied.
  ///
  /// In en, this message translates to:
  /// **'Approved. Your booking has changed.'**
  String get editRequestApplied;

  /// No description provided for @editRequestPayOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Approved. Pay the difference on the web to confirm the change.'**
  String get editRequestPayOnWeb;

  /// No description provided for @editRequestAwaitsPayment.
  ///
  /// In en, this message translates to:
  /// **'Approved. Pay the difference to confirm the change. Until then your booking stays as it is.'**
  String get editRequestAwaitsPayment;

  /// No description provided for @editRequestKeepsPrice.
  ///
  /// In en, this message translates to:
  /// **'What you already booked keeps its price. You only pay for what you add.'**
  String get editRequestKeepsPrice;

  /// No description provided for @changePriceLoading.
  ///
  /// In en, this message translates to:
  /// **'Working out the price…'**
  String get changePriceLoading;

  /// No description provided for @changePriceAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get changePriceAdded;

  /// No description provided for @changePriceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee on what is added'**
  String get changePriceFee;

  /// No description provided for @changePriceRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund for what is removed'**
  String get changePriceRefund;

  /// No description provided for @changePriceRefundPart.
  ///
  /// In en, this message translates to:
  /// **'Refund for what is removed ({percent}%, by the cancellation policy)'**
  String changePriceRefundPart(String percent);

  /// No description provided for @changePriceNoRefund.
  ///
  /// In en, this message translates to:
  /// **'None, by the cancellation policy'**
  String get changePriceNoRefund;

  /// No description provided for @changePriceDue.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get changePriceDue;

  /// No description provided for @changePriceToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay once approved'**
  String get changePriceToPay;

  /// No description provided for @changePriceToRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunded once approved'**
  String get changePriceToRefund;

  /// No description provided for @changePriceDifference.
  ///
  /// In en, this message translates to:
  /// **'Price difference'**
  String get changePriceDifference;

  /// No description provided for @changePriceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get changePriceNone;

  /// No description provided for @changePriceNewTotal.
  ///
  /// In en, this message translates to:
  /// **'New booking total'**
  String get changePriceNewTotal;

  /// No description provided for @changePriceMoved.
  ///
  /// In en, this message translates to:
  /// **'The price has changed. Nothing was sent. Check it, then send again.'**
  String get changePriceMoved;

  /// No description provided for @changePriceRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get changePriceRetry;

  /// No description provided for @editRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'The venue declined'**
  String get editRequestDeclined;

  /// No description provided for @editRequestWithdrawnStatus.
  ///
  /// In en, this message translates to:
  /// **'You withdrew this request'**
  String get editRequestWithdrawnStatus;

  /// No description provided for @editRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'This request expired'**
  String get editRequestExpired;

  /// No description provided for @cancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelTitle;

  /// No description provided for @cancelPaid.
  ///
  /// In en, this message translates to:
  /// **'You paid'**
  String get cancelPaid;

  /// No description provided for @cancelStillBooked.
  ///
  /// In en, this message translates to:
  /// **'Still booked, after your changes'**
  String get cancelStillBooked;

  /// No description provided for @cancelRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get cancelRefund;

  /// No description provided for @cancelNoRefund.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cancelNoRefund;

  /// No description provided for @cancelNotEligible.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be cancelled.'**
  String get cancelNotEligible;

  /// No description provided for @cancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get cancelKeep;

  /// No description provided for @cancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelConfirm;

  /// No description provided for @cancelDone.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get cancelDone;

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t cancel the booking. Try again.'**
  String get cancelFailed;

  /// No description provided for @rolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a Foxer'**
  String get rolesTitle;

  /// No description provided for @rolesIntro.
  ///
  /// In en, this message translates to:
  /// **'Hosts, venues, gear and talent keep FoxPassport running. Pick a role to see what it involves and apply.'**
  String get rolesIntro;

  /// No description provided for @rolesSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Host events, list a venue, offer gear or talent'**
  String get rolesSettingsHint;

  /// No description provided for @rolesContinueOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Continue on the web'**
  String get rolesContinueOnWeb;

  /// No description provided for @rolesApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get rolesApply;

  /// No description provided for @rolesAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'You already have this role.'**
  String get rolesAlreadyActive;

  /// No description provided for @rolesApplicationInReview.
  ///
  /// In en, this message translates to:
  /// **'Your application is in review. We will let you know when it is decided.'**
  String get rolesApplicationInReview;

  /// No description provided for @rolesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get rolesClose;

  /// No description provided for @rolesStatusNotApproved.
  ///
  /// In en, this message translates to:
  /// **'NOT APPROVED'**
  String get rolesStatusNotApproved;

  /// No description provided for @rolesRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last application was not approved. You can apply again.'**
  String get rolesRejected;

  /// No description provided for @rolesRejectedWhy.
  ///
  /// In en, this message translates to:
  /// **'Your last application was not approved: {reason}\n\nYou can apply again.'**
  String rolesRejectedWhy(String reason);

  /// No description provided for @rolesWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw application'**
  String get rolesWithdraw;

  /// No description provided for @rolesWithdrawNamed.
  ///
  /// In en, this message translates to:
  /// **'Withdraw {role} application'**
  String rolesWithdrawNamed(String role);

  /// No description provided for @rolesWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your {role} application?'**
  String rolesWithdrawTitle(String role);

  /// No description provided for @rolesWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves the review queue for good. You can apply for this role again later.'**
  String get rolesWithdrawBody;

  /// No description provided for @rolesWithdrawKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get rolesWithdrawKeep;

  /// No description provided for @rolesWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Application withdrawn'**
  String get rolesWithdrawn;

  /// No description provided for @rolesWithdrawFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t withdraw the application. Please try again.'**
  String get rolesWithdrawFailed;

  /// No description provided for @venueBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get venueBookNow;

  /// No description provided for @venueLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this venue.'**
  String get venueLoadFailed;

  /// No description provided for @venueUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} guests'**
  String venueUpTo(int count);

  /// No description provided for @venueSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample venue'**
  String get venueSampleNote;

  /// No description provided for @venueIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get venueIncluded;

  /// No description provided for @venueAmenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get venueAmenities;

  /// No description provided for @venueFacilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get venueFacilities;

  /// No description provided for @venueRules.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get venueRules;

  /// No description provided for @venueGoodToKnow.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get venueGoodToKnow;

  /// No description provided for @venueParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get venueParking;

  /// No description provided for @venueAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get venueAccessibility;

  /// No description provided for @venueEntrance.
  ///
  /// In en, this message translates to:
  /// **'Getting in'**
  String get venueEntrance;

  /// No description provided for @foxerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this Foxer.'**
  String get foxerLoadFailed;

  /// No description provided for @foxerMatchMe.
  ///
  /// In en, this message translates to:
  /// **'Match me'**
  String get foxerMatchMe;

  /// No description provided for @foxerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get foxerMessage;

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// No description provided for @peopleFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get peopleFollowers;

  /// No description provided for @peopleFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get peopleFollowing;

  /// No description provided for @peopleRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get peopleRequests;

  /// No description provided for @peopleEmptyFollowers.
  ///
  /// In en, this message translates to:
  /// **'No followers yet.'**
  String get peopleEmptyFollowers;

  /// No description provided for @peopleEmptyFollowing.
  ///
  /// In en, this message translates to:
  /// **'You are not following anyone yet.'**
  String get peopleEmptyFollowing;

  /// No description provided for @peopleEmptyRequests.
  ///
  /// In en, this message translates to:
  /// **'No follow requests.'**
  String get peopleEmptyRequests;

  /// No description provided for @peopleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this list.'**
  String get peopleLoadFailed;

  /// No description provided for @peopleAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get peopleAccept;

  /// No description provided for @peopleDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get peopleDecline;

  /// No description provided for @peopleAnswerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not answer that request. Try again.'**
  String get peopleAnswerFailed;

  /// No description provided for @profilePeople.
  ///
  /// In en, this message translates to:
  /// **'Followers, following and requests'**
  String get profilePeople;

  /// No description provided for @followAction.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get followAction;

  /// No description provided for @followRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get followRequested;

  /// No description provided for @followFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followFollowing;

  /// No description provided for @followFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follower} other{{count} followers}}'**
  String followFollowers(int count);

  /// No description provided for @followRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Follow request sent.'**
  String get followRequestSent;

  /// No description provided for @followFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your follow. Try again.'**
  String get followFailed;

  /// No description provided for @foxerOffers.
  ///
  /// In en, this message translates to:
  /// **'What they offer'**
  String get foxerOffers;

  /// No description provided for @foxerRoleProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider Foxer'**
  String get foxerRoleProvider;

  /// No description provided for @foxerRoleCoordinator.
  ///
  /// In en, this message translates to:
  /// **'Coordinator'**
  String get foxerRoleCoordinator;

  /// No description provided for @foxerTabVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get foxerTabVenues;

  /// No description provided for @foxerTabServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get foxerTabServices;

  /// No description provided for @foxerTabGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get foxerTabGear;

  /// No description provided for @foxerTabPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get foxerTabPackages;

  /// No description provided for @foxerTabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get foxerTabReviews;

  /// No description provided for @foxerUpToGuests.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} guests'**
  String foxerUpToGuests(int count);

  /// No description provided for @foxerBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get foxerBook;

  /// No description provided for @foxerCtaVenues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue you can book} other{{count} venues you can book}}'**
  String foxerCtaVenues(int count);

  /// No description provided for @foxerCtaPackages.
  ///
  /// In en, this message translates to:
  /// **'{name} is booked through packages.'**
  String foxerCtaPackages(String name);

  /// No description provided for @foxerCtaEvent.
  ///
  /// In en, this message translates to:
  /// **'Plan your night with {name}'**
  String foxerCtaEvent(String name);

  /// No description provided for @foxerReviewsFrom.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review from checked-in guests} other{{count} reviews from checked-in guests}}'**
  String foxerReviewsFrom(int count);

  /// No description provided for @foxerReviewsNone.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get foxerReviewsNone;

  /// No description provided for @foxerNoOffers.
  ///
  /// In en, this message translates to:
  /// **'Nothing listed yet. Send a request and tell them what you need.'**
  String get foxerNoOffers;

  /// No description provided for @foxerSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample Foxer'**
  String get foxerSampleNote;

  /// No description provided for @foxerReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reviews yet} =1{1 review} other{{count} reviews}}'**
  String foxerReviews(int count);

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'Match me'**
  String get matchTitle;

  /// No description provided for @matchIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell {name} what you have in mind. They will accept or decline, and nothing is charged until they accept.'**
  String matchIntro(String name);

  /// No description provided for @matchWhat.
  ///
  /// In en, this message translates to:
  /// **'What would you like?'**
  String get matchWhat;

  /// No description provided for @matchOwnIdea.
  ///
  /// In en, this message translates to:
  /// **'My own idea'**
  String get matchOwnIdea;

  /// No description provided for @matchWhen.
  ///
  /// In en, this message translates to:
  /// **'Which day?'**
  String get matchWhen;

  /// No description provided for @matchGuests.
  ///
  /// In en, this message translates to:
  /// **'How many guests?'**
  String get matchGuests;

  /// No description provided for @matchMessage.
  ///
  /// In en, this message translates to:
  /// **'Anything they should know?'**
  String get matchMessage;

  /// No description provided for @matchMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. The mood, the place, your budget'**
  String get matchMessageHint;

  /// No description provided for @matchNoCharge.
  ///
  /// In en, this message translates to:
  /// **'You will not be charged to send a request.'**
  String get matchNoCharge;

  /// No description provided for @matchSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get matchSend;

  /// No description provided for @matchFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your request. Try again.'**
  String get matchFailed;

  /// No description provided for @matchSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get matchSentTitle;

  /// No description provided for @matchSentBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will get back to you. You will be notified when they respond.'**
  String matchSentBody(String name);

  /// No description provided for @ticketsRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get ticketsRequests;

  /// No description provided for @ticketsEmptyRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. Ask a Foxer to match you from their profile.'**
  String get ticketsEmptyRequests;

  /// No description provided for @matchViewRequests.
  ///
  /// In en, this message translates to:
  /// **'View my requests'**
  String get matchViewRequests;

  /// No description provided for @matchStateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for reply'**
  String get matchStateWaiting;

  /// No description provided for @matchStateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get matchStateAccepted;

  /// No description provided for @matchStateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get matchStateConfirmed;

  /// No description provided for @matchStateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get matchStateDeclined;

  /// No description provided for @matchTheFoxer.
  ///
  /// In en, this message translates to:
  /// **'the Foxer'**
  String get matchTheFoxer;

  /// No description provided for @matchWaitingNote.
  ///
  /// In en, this message translates to:
  /// **'{name} has your request and will reply soon.'**
  String matchWaitingNote(String name);

  /// No description provided for @matchPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get matchPayNow;

  /// No description provided for @matchWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get matchWithdraw;

  /// No description provided for @mrTitle.
  ///
  /// In en, this message translates to:
  /// **'Match requests'**
  String get mrTitle;

  /// No description provided for @mrSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get mrSent;

  /// No description provided for @mrToAnswer.
  ///
  /// In en, this message translates to:
  /// **'To answer'**
  String get mrToAnswer;

  /// No description provided for @mrEmptySent.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. Ask an Event Foxer to match you from their profile.'**
  String get mrEmptySent;

  /// No description provided for @mrEmptyInbox.
  ///
  /// In en, this message translates to:
  /// **'Nothing to answer right now.'**
  String get mrEmptyInbox;

  /// No description provided for @mrInboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requests from guests, as Event Foxer or venue owner'**
  String get mrInboxSubtitle;

  /// No description provided for @mrRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Match request'**
  String get mrRequestTitle;

  /// No description provided for @mrStateAwaitingMayor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the venue'**
  String get mrStateAwaitingMayor;

  /// No description provided for @mrStateAwaitingFoxer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Event Foxer'**
  String get mrStateAwaitingFoxer;

  /// No description provided for @mrStateAwaitingQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotation being prepared'**
  String get mrStateAwaitingQuote;

  /// No description provided for @mrStateQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quotation sent'**
  String get mrStateQuoted;

  /// No description provided for @mrStateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Ready to pay'**
  String get mrStateAccepted;

  /// No description provided for @mrStatePaid.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get mrStatePaid;

  /// No description provided for @mrStateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get mrStateDeclined;

  /// No description provided for @mrStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get mrStateExpired;

  /// No description provided for @mrStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mrStateCancelled;

  /// No description provided for @mrKindPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get mrKindPackage;

  /// No description provided for @mrKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get mrKindVenue;

  /// No description provided for @mrKindOwnIdea.
  ///
  /// In en, this message translates to:
  /// **'Own idea'**
  String get mrKindOwnIdea;

  /// No description provided for @mrWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get mrWhat;

  /// No description provided for @mrFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get mrFrom;

  /// No description provided for @mrEventFoxer.
  ///
  /// In en, this message translates to:
  /// **'Event Foxer'**
  String get mrEventFoxer;

  /// No description provided for @mrWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get mrWhen;

  /// No description provided for @mrGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get mrGuests;

  /// No description provided for @mrNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get mrNote;

  /// No description provided for @mrHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get mrHistory;

  /// No description provided for @mrMayorDeadline.
  ///
  /// In en, this message translates to:
  /// **'The venue has until {date} to answer.'**
  String mrMayorDeadline(String date);

  /// No description provided for @mrReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String mrReason(String reason);

  /// No description provided for @mrAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get mrAccept;

  /// No description provided for @mrDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get mrDecline;

  /// No description provided for @mrAcceptQuote.
  ///
  /// In en, this message translates to:
  /// **'Accept quotation'**
  String get mrAcceptQuote;

  /// No description provided for @mrDeclineQuote.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get mrDeclineQuote;

  /// No description provided for @mrSendQuote.
  ///
  /// In en, this message translates to:
  /// **'Send a quotation'**
  String get mrSendQuote;

  /// No description provided for @mrCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get mrCancel;

  /// No description provided for @mrCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get mrCancelConfirm;

  /// No description provided for @mrKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get mrKeep;

  /// No description provided for @mrActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get mrActionFailed;

  /// No description provided for @mrPaidDone.
  ///
  /// In en, this message translates to:
  /// **'Done. Your event is booked.'**
  String get mrPaidDone;

  /// No description provided for @mrReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you declining?'**
  String get mrReasonTitle;

  /// No description provided for @mrReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. They will see this.'**
  String get mrReasonHint;

  /// No description provided for @mrQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get mrQuoteTitle;

  /// No description provided for @mrQuoteExpires.
  ///
  /// In en, this message translates to:
  /// **'Answer by {date}'**
  String mrQuoteExpires(String date);

  /// No description provided for @mrQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get mrQuoteAccepted;

  /// No description provided for @mrQuoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get mrQuoteDeclined;

  /// No description provided for @mrQuoteExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get mrQuoteExpired;

  /// No description provided for @mrQuoteItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get mrQuoteItems;

  /// No description provided for @mrQuotePlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get mrQuotePlatformFee;

  /// No description provided for @mrQuoteProcessingFee.
  ///
  /// In en, this message translates to:
  /// **'Processing fee'**
  String get mrQuoteProcessingFee;

  /// No description provided for @mrQuoteTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get mrQuoteTotal;

  /// No description provided for @mrQuoteSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your quotation'**
  String get mrQuoteSheetTitle;

  /// No description provided for @mrQuoteIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick the services and gear you will bring, how many, and your price for each.'**
  String get mrQuoteIntro;

  /// No description provided for @mrQuoteVenueNote.
  ///
  /// In en, this message translates to:
  /// **'The venue is added for you. Add any services or gear you will bring.'**
  String get mrQuoteVenueNote;

  /// No description provided for @mrQuoteNoListings.
  ///
  /// In en, this message translates to:
  /// **'You have no services or gear to quote yet. Add them in your space first.'**
  String get mrQuoteNoListings;

  /// No description provided for @mrQuoteNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the guest (optional)'**
  String get mrQuoteNote;

  /// No description provided for @mrQuotePrice.
  ///
  /// In en, this message translates to:
  /// **'Price each'**
  String get mrQuotePrice;

  /// No description provided for @mrQuoteLess.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get mrQuoteLess;

  /// No description provided for @mrQuoteMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get mrQuoteMore;

  /// No description provided for @mrQuoteSend.
  ///
  /// In en, this message translates to:
  /// **'Send quotation'**
  String get mrQuoteSend;

  /// No description provided for @mrQuotePickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one item, each with a price.'**
  String get mrQuotePickOne;

  /// No description provided for @mrWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get mrWhereTitle;

  /// No description provided for @mrPickPlace.
  ///
  /// In en, this message translates to:
  /// **'Pick one of your places for your own idea.'**
  String get mrPickPlace;

  /// No description provided for @mrNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'You have no saved places yet. Add one: only its name and city are shown.'**
  String get mrNoPlaces;

  /// No description provided for @mrPlacesFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your places.'**
  String get mrPlacesFailed;

  /// No description provided for @placeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get placeAdd;

  /// No description provided for @placeAddressPrivate.
  ///
  /// In en, this message translates to:
  /// **'A home, a garden or a hall you can use. Only people taking part in an event there see the address. Everyone else sees its name and city.'**
  String get placeAddressPrivate;

  /// No description provided for @placeNamePublic.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see the name, so leave the street address out of it.'**
  String get placeNamePublic;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeName;

  /// No description provided for @placeAddress.
  ///
  /// In en, this message translates to:
  /// **'House/Unit & Street'**
  String get placeAddress;

  /// No description provided for @placeBarangay.
  ///
  /// In en, this message translates to:
  /// **'Barangay'**
  String get placeBarangay;

  /// No description provided for @placeZip.
  ///
  /// In en, this message translates to:
  /// **'ZIP code'**
  String get placeZip;

  /// No description provided for @placeFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled from where you are. Check it before you save.'**
  String get placeFilled;

  /// No description provided for @placeNoAddressFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your address. Type it in instead.'**
  String get placeNoAddressFound;

  /// No description provided for @placeLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding where you are…'**
  String get placeLocating;

  /// No description provided for @placeProvince.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get placeProvince;

  /// No description provided for @placeCity.
  ///
  /// In en, this message translates to:
  /// **'City or town'**
  String get placeCity;

  /// No description provided for @placeCityMunicipality.
  ///
  /// In en, this message translates to:
  /// **'City/Municipality'**
  String get placeCityMunicipality;

  /// No description provided for @placeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get placeNotes;

  /// No description provided for @placeUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get placeUseMyLocation;

  /// No description provided for @placePinFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Pinned where you are'**
  String get placePinFromDevice;

  /// No description provided for @placeLocateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t use your location. We\'ll find the address on the map instead.'**
  String get placeLocateFailed;

  /// No description provided for @placeProvincesFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the provinces.'**
  String get placeProvincesFailed;

  /// No description provided for @placeCitiesFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the cities.'**
  String get placeCitiesFailed;

  /// No description provided for @placeRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in the name, street, province and city.'**
  String get placeRequired;

  /// No description provided for @placeNoPin.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this address on the map. Check it, or pin it where you are.'**
  String get placeNoPin;

  /// No description provided for @placeSave.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get placeSave;

  /// No description provided for @placeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save this place. Try again.'**
  String get placeSaveFailed;

  /// No description provided for @myPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'My places'**
  String get myPlacesTitle;

  /// No description provided for @myPlacesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no places yet'**
  String get myPlacesEmpty;

  /// No description provided for @placeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get placeDelete;

  /// No description provided for @placeDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String placeDeleteLabel(String name);

  /// No description provided for @placeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String placeDeleteTitle(String name);

  /// No description provided for @placeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'If nothing uses this place, it is deleted with its address. If an event, package or stamp uses it, it only leaves your list.'**
  String get placeDeleteBody;

  /// No description provided for @placeDeleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get placeDeleteKeep;

  /// No description provided for @placeDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} was deleted, with its address.'**
  String placeDeleted(String name);

  /// No description provided for @placeArchived.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed from your list. Its address is kept because an event, package or stamp uses it.'**
  String placeArchived(String name);

  /// No description provided for @placeDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete this place. Try again.'**
  String get placeDeleteFailed;

  /// No description provided for @mrNotEventFoxer.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t an Event Foxer, so they can\'t take match requests.'**
  String mrNotEventFoxer(String name);

  /// No description provided for @mrEarlierRequests.
  ///
  /// In en, this message translates to:
  /// **'Earlier requests'**
  String get mrEarlierRequests;

  /// No description provided for @bookClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bookClose;

  /// No description provided for @bookBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get bookBack;

  /// No description provided for @bookWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'When is it?'**
  String get bookWhenTitle;

  /// No description provided for @bookSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get bookSelected;

  /// No description provided for @bookCovered.
  ///
  /// In en, this message translates to:
  /// **'Covered'**
  String get bookCovered;

  /// No description provided for @bookRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a first day, then a later one: every day between is booked too, up to 60 days. Tap again to start over.'**
  String get bookRangeHint;

  /// No description provided for @bookPackageDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Days when a Supplier in this package is busy are closed, so everyone is free on the days you can pick.'**
  String get bookPackageDaysHint;

  /// No description provided for @bookMaxDays.
  ///
  /// In en, this message translates to:
  /// **'You can book up to {count} days at a time.'**
  String bookMaxDays(int count);

  /// No description provided for @bookBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get bookBooked;

  /// No description provided for @bookDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String bookDayCount(int count);

  /// No description provided for @bookSessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String bookSessionCount(int count);

  /// No description provided for @bookDaysInARow.
  ///
  /// In en, this message translates to:
  /// **'Days in a row'**
  String get bookDaysInARow;

  /// No description provided for @bookSeparateDays.
  ///
  /// In en, this message translates to:
  /// **'Separate days'**
  String get bookSeparateDays;

  /// No description provided for @bookSeparateDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Tap each day you need. Each is its own session: you pay for those days, not the days between.'**
  String get bookSeparateDaysHint;

  /// No description provided for @bookMaxSessions.
  ///
  /// In en, this message translates to:
  /// **'A booking can hold up to {count} sessions. Book the rest separately.'**
  String bookMaxSessions(int count);

  /// No description provided for @bookNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get bookNext;

  /// No description provided for @bookPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get bookPickDate;

  /// No description provided for @bookGuestsTitle.
  ///
  /// In en, this message translates to:
  /// **'How many guests?'**
  String get bookGuestsTitle;

  /// No description provided for @bookFitsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Fits up to {count}'**
  String bookFitsUpTo(int count);

  /// No description provided for @bookOverCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count} over capacity. The venue has to approve before you pay.'**
  String bookOverCapacity(int count);

  /// No description provided for @bookOverCapacityHost.
  ///
  /// In en, this message translates to:
  /// **'{count} over capacity. Your host has to approve before you pay.'**
  String bookOverCapacityHost(int count);

  /// No description provided for @bookNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything the venue should know?'**
  String get bookNotesTitle;

  /// No description provided for @bookNotesTitleHost.
  ///
  /// In en, this message translates to:
  /// **'Anything your host should know?'**
  String get bookNotesTitleHost;

  /// No description provided for @bookNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Setup time, catering, access needs'**
  String get bookNotesHint;

  /// No description provided for @bookReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get bookReviewTitle;

  /// No description provided for @bookDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bookDate;

  /// No description provided for @bookGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get bookGuests;

  /// No description provided for @bookRateLine.
  ///
  /// In en, this message translates to:
  /// **'{rate} x {days}'**
  String bookRateLine(String rate, String days);

  /// No description provided for @bookServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get bookServiceFee;

  /// No description provided for @bookFeeIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get bookFeeIncluded;

  /// No description provided for @bookVoucher.
  ///
  /// In en, this message translates to:
  /// **'Voucher'**
  String get bookVoucher;

  /// No description provided for @bookAddCode.
  ///
  /// In en, this message translates to:
  /// **'Add code'**
  String get bookAddCode;

  /// No description provided for @bookVoucherCode.
  ///
  /// In en, this message translates to:
  /// **'Voucher code'**
  String get bookVoucherCode;

  /// No description provided for @bookVoucherUsed.
  ///
  /// In en, this message translates to:
  /// **'Voucher ({code})'**
  String bookVoucherUsed(String code);

  /// No description provided for @bookVoucherApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get bookVoucherApply;

  /// No description provided for @bookVoucherRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get bookVoucherRemove;

  /// No description provided for @bookVoucherFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply this code.'**
  String get bookVoucherFailed;

  /// No description provided for @bookDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get bookDiscount;

  /// No description provided for @bookTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get bookTotal;

  /// No description provided for @bookCancelPolicy.
  ///
  /// In en, this message translates to:
  /// **'No cancellation policy: you get a full refund if you cancel before the booking starts.'**
  String get bookCancelPolicy;

  /// No description provided for @bookCancelPolicyLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the cancellation policy…'**
  String get bookCancelPolicyLoading;

  /// No description provided for @bookCancelPolicyFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the cancellation policy.'**
  String get bookCancelPolicyFailed;

  /// No description provided for @bookSampleAmounts.
  ///
  /// In en, this message translates to:
  /// **'Sample amounts'**
  String get bookSampleAmounts;

  /// No description provided for @bookSampleTag.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get bookSampleTag;

  /// No description provided for @bookContinuePay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get bookContinuePay;

  /// No description provided for @bookRequestToBook.
  ///
  /// In en, this message translates to:
  /// **'Request to book'**
  String get bookRequestToBook;

  /// No description provided for @bookPriceFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t price this booking.'**
  String get bookPriceFailed;

  /// No description provided for @bookDaysFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check which days are booked.'**
  String get bookDaysFailed;

  /// No description provided for @bookPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get bookPayTitle;

  /// No description provided for @bookCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get bookCardNumber;

  /// No description provided for @bookExpiry.
  ///
  /// In en, this message translates to:
  /// **'MM / YY'**
  String get bookExpiry;

  /// No description provided for @bookCvc.
  ///
  /// In en, this message translates to:
  /// **'CVC'**
  String get bookCvc;

  /// No description provided for @bookStripeNote.
  ///
  /// In en, this message translates to:
  /// **'Payment handled by Stripe.'**
  String get bookStripeNote;

  /// No description provided for @bookCardOnly.
  ///
  /// In en, this message translates to:
  /// **'Card only for now.'**
  String get bookCardOnly;

  /// No description provided for @bookSecuredByStripe.
  ///
  /// In en, this message translates to:
  /// **'Secured by Stripe'**
  String get bookSecuredByStripe;

  /// No description provided for @bookSeeBreakdown.
  ///
  /// In en, this message translates to:
  /// **'See the breakdown'**
  String get bookSeeBreakdown;

  /// No description provided for @bookPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String bookPayAmount(String amount);

  /// No description provided for @bookPaymentsSoon.
  ///
  /// In en, this message translates to:
  /// **'Card payments in the app are coming soon.'**
  String get bookPaymentsSoon;

  /// No description provided for @bookPaymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled. You were not charged.'**
  String get bookPaymentCancelled;

  /// No description provided for @bookFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete the booking. Try again.'**
  String get bookFailed;

  /// No description provided for @bookBookedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked'**
  String get bookBookedTitle;

  /// No description provided for @bookBookedSub.
  ///
  /// In en, this message translates to:
  /// **'Your ticket is in the Bookings tab.'**
  String get bookBookedSub;

  /// No description provided for @bookConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get bookConfirmed;

  /// No description provided for @bookReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get bookReference;

  /// No description provided for @bookTotalCharged.
  ///
  /// In en, this message translates to:
  /// **'Total charged'**
  String get bookTotalCharged;

  /// No description provided for @bookAttendHint.
  ///
  /// In en, this message translates to:
  /// **'Attend to earn a passport stamp.'**
  String get bookAttendHint;

  /// No description provided for @bookViewTicket.
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get bookViewTicket;

  /// No description provided for @bookInviteGuests.
  ///
  /// In en, this message translates to:
  /// **'Invite guests'**
  String get bookInviteGuests;

  /// No description provided for @bookSeeInBookings.
  ///
  /// In en, this message translates to:
  /// **'See it in Bookings'**
  String get bookSeeInBookings;

  /// No description provided for @bookMessageOwner.
  ///
  /// In en, this message translates to:
  /// **'Message the venue'**
  String get bookMessageOwner;

  /// No description provided for @bookMessageHost.
  ///
  /// In en, this message translates to:
  /// **'Message your host'**
  String get bookMessageHost;

  /// No description provided for @bookRequestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get bookRequestSentTitle;

  /// No description provided for @bookRequestSentSub.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the venue to confirm.'**
  String get bookRequestSentSub;

  /// No description provided for @bookRequestSentSubHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your host to confirm.'**
  String get bookRequestSentSubHost;

  /// No description provided for @bookReqDelivered.
  ///
  /// In en, this message translates to:
  /// **'Request delivered'**
  String get bookReqDelivered;

  /// No description provided for @bookReqDeliveredBody.
  ///
  /// In en, this message translates to:
  /// **'The venue can accept or decline {count} guests.'**
  String bookReqDeliveredBody(int count);

  /// No description provided for @bookReqDeliveredBodyHost.
  ///
  /// In en, this message translates to:
  /// **'Your host can accept or decline {count} guests.'**
  String bookReqDeliveredBodyHost(int count);

  /// No description provided for @bookNotified.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified'**
  String get bookNotified;

  /// No description provided for @bookNotifiedBody.
  ///
  /// In en, this message translates to:
  /// **'By push notification and email.'**
  String get bookNotifiedBody;

  /// No description provided for @bookPayAfter.
  ///
  /// In en, this message translates to:
  /// **'Pay only after approval'**
  String get bookPayAfter;

  /// No description provided for @bookPayAfterBody.
  ///
  /// In en, this message translates to:
  /// **'If they decline, nothing is charged.'**
  String get bookPayAfterBody;

  /// No description provided for @bookAmountIfApproved.
  ///
  /// In en, this message translates to:
  /// **'Amount if approved'**
  String get bookAmountIfApproved;

  /// No description provided for @bookBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get bookBackHome;

  /// No description provided for @comingSoonMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages are coming soon'**
  String get comingSoonMessages;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Events around the world'**
  String get mapTitle;

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events on the map yet'**
  String get mapEmpty;

  /// No description provided for @mapViewEvents.
  ///
  /// In en, this message translates to:
  /// **'View events'**
  String get mapViewEvents;

  /// No description provided for @passportTicketsHint.
  ///
  /// In en, this message translates to:
  /// **'Upcoming, past and your requests'**
  String get passportTicketsHint;

  /// No description provided for @mapEventCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String mapEventCount(int count);

  /// No description provided for @homeEmptyVenues.
  ///
  /// In en, this message translates to:
  /// **'No venues here yet.'**
  String get homeEmptyVenues;

  /// No description provided for @homeEmptyVenuesAction.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get homeEmptyVenuesAction;

  /// No description provided for @homeEmptyFoxers.
  ///
  /// In en, this message translates to:
  /// **'No Foxers here yet. Be the first.'**
  String get homeEmptyFoxers;

  /// No description provided for @homeEmptyFoxersAction.
  ///
  /// In en, this message translates to:
  /// **'Become one'**
  String get homeEmptyFoxersAction;

  /// No description provided for @searchNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get searchNothingHere;

  /// No description provided for @searchTryFewerFilters.
  ///
  /// In en, this message translates to:
  /// **'Try removing a filter or a word.'**
  String get searchTryFewerFilters;

  /// No description provided for @mapEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Explore events'**
  String get mapEmptyAction;

  /// No description provided for @passportEmptyStamps.
  ///
  /// In en, this message translates to:
  /// **'Attend an event to earn your first stamp.'**
  String get passportEmptyStamps;

  /// No description provided for @passportEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get passportEmptyAction;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @ticketsViewList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get ticketsViewList;

  /// No description provided for @ticketsViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get ticketsViewCalendar;

  /// No description provided for @calendarHint.
  ///
  /// In en, this message translates to:
  /// **'Everything you book, host or supply'**
  String get calendarHint;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarNothingToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day.'**
  String get calendarNothingToday;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarRoleGuest.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get calendarRoleGuest;

  /// No description provided for @calendarRoleHost.
  ///
  /// In en, this message translates to:
  /// **'Events I host'**
  String get calendarRoleHost;

  /// No description provided for @calendarRoleOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizing'**
  String get calendarRoleOrganizer;

  /// No description provided for @calendarRoleVenue.
  ///
  /// In en, this message translates to:
  /// **'At my venues'**
  String get calendarRoleVenue;

  /// No description provided for @calendarRoleSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplying'**
  String get calendarRoleSupplier;

  /// No description provided for @calendarOpenTickets.
  ///
  /// In en, this message translates to:
  /// **'Open tickets'**
  String get calendarOpenTickets;

  /// No description provided for @calendarOpenEvent.
  ///
  /// In en, this message translates to:
  /// **'Open event'**
  String get calendarOpenEvent;

  /// No description provided for @calendarManageOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Manage this on the web.'**
  String get calendarManageOnWeb;

  /// No description provided for @calendarHoldAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Needs your reply'**
  String get calendarHoldAwaiting;

  /// No description provided for @calendarHoldHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get calendarHoldHeld;

  /// No description provided for @calendarHoldConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get calendarHoldConfirmed;

  /// No description provided for @calendarBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get calendarBlocked;

  /// No description provided for @calendarAllVenues.
  ///
  /// In en, this message translates to:
  /// **'All venues'**
  String get calendarAllVenues;

  /// No description provided for @calendarDayManage.
  ///
  /// In en, this message translates to:
  /// **'Open or close this day'**
  String get calendarDayManage;

  /// No description provided for @calendarDayManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Open or close {date}'**
  String calendarDayManageTitle(String date);

  /// No description provided for @calendarDayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get calendarDayOpen;

  /// No description provided for @calendarDayClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get calendarDayClosed;

  /// No description provided for @calendarDayBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked, so it can\'t be closed'**
  String get calendarDayBooked;

  /// No description provided for @calendarDayFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update that day. Try again.'**
  String get calendarDayFailed;

  /// No description provided for @calendarOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open this day'**
  String get calendarOpenDay;

  /// No description provided for @bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// No description provided for @bookingsNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get bookingsNeedsYou;

  /// No description provided for @bookingsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get bookingsThisMonth;

  /// No description provided for @searchList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get searchList;

  /// No description provided for @homePlanning.
  ///
  /// In en, this message translates to:
  /// **'What are you planning?'**
  String get homePlanning;

  /// No description provided for @homeGridAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeGridAll;

  /// No description provided for @homeGridMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeGridMap;

  /// No description provided for @homeMapPager.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String homeMapPager(int index, int total);

  /// No description provided for @homeMapList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get homeMapList;

  /// No description provided for @homeMapLocate.
  ///
  /// In en, this message translates to:
  /// **'Show where I am'**
  String get homeMapLocate;

  /// No description provided for @homeMapDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get homeMapDetails;

  /// No description provided for @homeMapImIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in'**
  String get homeMapImIn;

  /// No description provided for @homeMapPlay.
  ///
  /// In en, this message translates to:
  /// **'Play the video about {title}'**
  String homeMapPlay(String title);

  /// No description provided for @homeGridEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos yet. Check back soon.'**
  String get homeGridEmpty;

  /// No description provided for @homeGridEmptyIn.
  ///
  /// In en, this message translates to:
  /// **'No videos for {occasion} yet.'**
  String homeGridEmptyIn(String occasion);

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homePlanNew.
  ///
  /// In en, this message translates to:
  /// **'Plan something new'**
  String get homePlanNew;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Foxers, venues and reels'**
  String get homeSearchHint;

  /// No description provided for @homeStartPlanning.
  ///
  /// In en, this message translates to:
  /// **'Start planning'**
  String get homeStartPlanning;

  /// No description provided for @homePackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular {occasion} packages'**
  String homePackagesTitle(String occasion);

  /// No description provided for @homePackagesTitleIn.
  ///
  /// In en, this message translates to:
  /// **'Popular {occasion} packages in {city}'**
  String homePackagesTitleIn(String occasion, String city);

  /// No description provided for @packageFromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String packageFromPrice(String price);

  /// No description provided for @homeVenuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Venues to browse'**
  String get homeVenuesTitle;

  /// No description provided for @homeVenuesTitleIn.
  ///
  /// In en, this message translates to:
  /// **'Venues in {city}'**
  String homeVenuesTitleIn(String city);

  /// No description provided for @homeGearTitle.
  ///
  /// In en, this message translates to:
  /// **'Gear to rent'**
  String get homeGearTitle;

  /// No description provided for @homeServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services to add'**
  String get homeServicesTitle;

  /// No description provided for @homeFoxersTitle.
  ///
  /// In en, this message translates to:
  /// **'Foxers to plan with'**
  String get homeFoxersTitle;

  /// No description provided for @homeRepublicTitle.
  ///
  /// In en, this message translates to:
  /// **'From the Republic'**
  String get homeRepublicTitle;

  /// No description provided for @homeChecklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String homeChecklistProgress(int done, int total);

  /// No description provided for @gettingStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get gettingStartedTitle;

  /// No description provided for @gettingStartedNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String gettingStartedNext(String step);

  /// No description provided for @gettingStartedTour.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get gettingStartedTour;

  /// No description provided for @gettingStartedProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get gettingStartedProfile;

  /// No description provided for @gettingStartedId.
  ///
  /// In en, this message translates to:
  /// **'Verify your ID'**
  String get gettingStartedId;

  /// No description provided for @gettingStartedBooking.
  ///
  /// In en, this message translates to:
  /// **'Make your first booking'**
  String get gettingStartedBooking;

  /// No description provided for @gettingStartedReward.
  ///
  /// In en, this message translates to:
  /// **'{coins} Tokens'**
  String gettingStartedReward(int coins);

  /// No description provided for @rewardMomentCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get rewardMomentCheckedIn;

  /// No description provided for @rewardMomentAttended.
  ///
  /// In en, this message translates to:
  /// **'You attended an event'**
  String get rewardMomentAttended;

  /// No description provided for @rewardMomentReview.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your review'**
  String get rewardMomentReview;

  /// No description provided for @rewardMomentAttendedAt.
  ///
  /// In en, this message translates to:
  /// **'You attended {event}'**
  String rewardMomentAttendedAt(String event);

  /// No description provided for @rewardMomentNewStamp.
  ///
  /// In en, this message translates to:
  /// **'New stamp added'**
  String get rewardMomentNewStamp;

  /// No description provided for @rewardMomentGeneric.
  ///
  /// In en, this message translates to:
  /// **'You earned rewards'**
  String get rewardMomentGeneric;

  /// No description provided for @rewardMomentCoins.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get rewardMomentCoins;

  /// No description provided for @rewardMomentNote.
  ///
  /// In en, this message translates to:
  /// **'Tokens buy discounts.'**
  String get rewardMomentNote;

  /// No description provided for @rewardMomentLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get rewardMomentLearnMore;

  /// No description provided for @rewardMomentViewPassport.
  ///
  /// In en, this message translates to:
  /// **'View my passport'**
  String get rewardMomentViewPassport;

  /// No description provided for @rewardMomentDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rewardMomentDone;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsEarned.
  ///
  /// In en, this message translates to:
  /// **'earned'**
  String get achievementsEarned;

  /// No description provided for @achievementsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String achievementsOf(int done, int total);

  /// No description provided for @achievementsFilterProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get achievementsFilterProgress;

  /// No description provided for @achievementsFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get achievementsFilterDone;

  /// No description provided for @achievementsFilterLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achievementsFilterLocked;

  /// No description provided for @achievementsSectionCitizen.
  ///
  /// In en, this message translates to:
  /// **'Citizen'**
  String get achievementsSectionCitizen;

  /// No description provided for @achievementsSectionFoxer.
  ///
  /// In en, this message translates to:
  /// **'Foxer'**
  String get achievementsSectionFoxer;

  /// No description provided for @achievementsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {target}'**
  String achievementsCount(int count, int target);

  /// No description provided for @achievementsPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String achievementsPercent(int percent);

  /// No description provided for @achievementsRewardCoins.
  ///
  /// In en, this message translates to:
  /// **'+{coins} Tokens'**
  String achievementsRewardCoins(int coins);

  /// No description provided for @achievementsRewardBadge.
  ///
  /// In en, this message translates to:
  /// **'Badge: {name}'**
  String achievementsRewardBadge(String name);

  /// No description provided for @achievementsTierDone.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} done'**
  String achievementsTierDone(int tier);

  /// No description provided for @achievementsTierTodo.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} not yet'**
  String achievementsTierTodo(int tier);

  /// No description provided for @achievementsEmptyProgress.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress yet. Book, attend or review to start.'**
  String get achievementsEmptyProgress;

  /// No description provided for @achievementsEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'No finished achievements yet.'**
  String get achievementsEmptyDone;

  /// No description provided for @achievementsEmptyLocked.
  ///
  /// In en, this message translates to:
  /// **'Everything has been started.'**
  String get achievementsEmptyLocked;

  /// No description provided for @achievementsComplete.
  ///
  /// In en, this message translates to:
  /// **'All three tiers done'**
  String get achievementsComplete;

  /// No description provided for @foxerStatBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings done'**
  String get foxerStatBookings;

  /// No description provided for @foxerSinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Foxer since'**
  String get foxerSinceLabel;

  /// No description provided for @foxerSpecialtiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get foxerSpecialtiesTitle;

  /// No description provided for @foxerSpecialtiesNote.
  ///
  /// In en, this message translates to:
  /// **'Booked for one thing at a time, across all specialties.'**
  String get foxerSpecialtiesNote;

  /// No description provided for @foxerStatReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies in time'**
  String get foxerStatReplies;

  /// No description provided for @foxerStatCancellations.
  ///
  /// In en, this message translates to:
  /// **'Cancellations'**
  String get foxerStatCancellations;

  /// No description provided for @foxerStatPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String foxerStatPercent(int percent);

  /// No description provided for @foxerLabelTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get foxerLabelTopRated;

  /// No description provided for @foxerLabelFastResponder.
  ///
  /// In en, this message translates to:
  /// **'Fast responder'**
  String get foxerLabelFastResponder;

  /// No description provided for @foxerLabelReliable.
  ///
  /// In en, this message translates to:
  /// **'Reliable'**
  String get foxerLabelReliable;

  /// No description provided for @foxerLabelRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get foxerLabelRising;

  /// No description provided for @foxerPlace.
  ///
  /// In en, this message translates to:
  /// **'#{position} {role} in {city}'**
  String foxerPlace(int position, String role, String city);

  /// No description provided for @foxerPlaceNoCity.
  ///
  /// In en, this message translates to:
  /// **'#{position} {role}'**
  String foxerPlaceNoCity(int position, String role);

  /// No description provided for @foxerPlaceRoleProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get foxerPlaceRoleProviders;

  /// No description provided for @foxerScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Foxer Score'**
  String get foxerScoreTitle;

  /// No description provided for @foxerScoreOutOf.
  ///
  /// In en, this message translates to:
  /// **'{score} / 100'**
  String foxerScoreOutOf(int score);

  /// No description provided for @foxerScorePartRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get foxerScorePartRating;

  /// No description provided for @foxerScorePartVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get foxerScorePartVolume;

  /// No description provided for @foxerScorePartReplies.
  ///
  /// In en, this message translates to:
  /// **'Responsiveness'**
  String get foxerScorePartReplies;

  /// No description provided for @foxerScorePartReliability.
  ///
  /// In en, this message translates to:
  /// **'Reliability'**
  String get foxerScorePartReliability;

  /// No description provided for @foxerScorePartTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get foxerScorePartTrust;

  /// No description provided for @foxerScorePart.
  ///
  /// In en, this message translates to:
  /// **'{value} / {max}'**
  String foxerScorePart(String value, int max);

  /// No description provided for @foxerScorePrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you see this score. Guests see your Paws, the facts and your labels.'**
  String get foxerScorePrivate;

  /// No description provided for @pawsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get pawsNew;

  /// No description provided for @pawsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{paws} Paws from {count, plural, =1{1 review} other{{count} reviews}}'**
  String pawsSemantics(String paws, int count);

  /// No description provided for @foxerScoreStars.
  ///
  /// In en, this message translates to:
  /// **'Guest rating'**
  String get foxerScoreStars;

  /// No description provided for @homeComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeComingUp;

  /// No description provided for @homeComingUpElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {city} yet, so here is what is on elsewhere.'**
  String homeComingUpElsewhere(String city);

  /// No description provided for @homeContinuePlanning.
  ///
  /// In en, this message translates to:
  /// **'Continue planning'**
  String get homeContinuePlanning;

  /// No description provided for @homeBookOne.
  ///
  /// In en, this message translates to:
  /// **'Or book just one thing'**
  String get homeBookOne;

  /// No description provided for @homeHappeningSoon.
  ///
  /// In en, this message translates to:
  /// **'Events near you'**
  String get homeHappeningSoon;

  /// No description provided for @homeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue: {occasion}'**
  String homeContinue(String occasion);

  /// No description provided for @homeIdeas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 idea} other{{count} ideas}}'**
  String homeIdeas(int count);

  /// No description provided for @homeMoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String homeMoreCount(int count);

  /// No description provided for @occasionBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get occasionBirthday;

  /// No description provided for @occasionWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get occasionWedding;

  /// No description provided for @occasionCorporate.
  ///
  /// In en, this message translates to:
  /// **'Corporate'**
  String get occasionCorporate;

  /// No description provided for @occasionSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get occasionSocial;

  /// No description provided for @occasionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get occasionOther;

  /// No description provided for @occasionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get occasionAll;

  /// No description provided for @categoryVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get categoryVenues;

  /// No description provided for @categoryPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get categoryPhotography;

  /// No description provided for @categoryVideography.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get categoryVideography;

  /// No description provided for @categoryDj.
  ///
  /// In en, this message translates to:
  /// **'DJ'**
  String get categoryDj;

  /// No description provided for @categoryLiveBand.
  ///
  /// In en, this message translates to:
  /// **'Live band'**
  String get categoryLiveBand;

  /// No description provided for @categoryMc.
  ///
  /// In en, this message translates to:
  /// **'MC'**
  String get categoryMc;

  /// No description provided for @categoryCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get categoryCatering;

  /// No description provided for @categoryDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get categoryDesign;

  /// No description provided for @categoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get categoryStaff;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categorySound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get categorySound;

  /// No description provided for @categoryDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get categoryDecor;

  /// No description provided for @categoryFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get categoryFurniture;

  /// No description provided for @categoryEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get categoryEquipment;

  /// No description provided for @categoryLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get categoryLighting;

  /// No description provided for @categoryLedScreens.
  ///
  /// In en, this message translates to:
  /// **'LED screens'**
  String get categoryLedScreens;

  /// No description provided for @categoryStageTruss.
  ///
  /// In en, this message translates to:
  /// **'Stage & truss'**
  String get categoryStageTruss;

  /// No description provided for @categorySpecialEffects.
  ///
  /// In en, this message translates to:
  /// **'Special effects'**
  String get categorySpecialEffects;

  /// No description provided for @categoryTents.
  ///
  /// In en, this message translates to:
  /// **'Tents'**
  String get categoryTents;

  /// No description provided for @categoryLinens.
  ///
  /// In en, this message translates to:
  /// **'Linens & tableware'**
  String get categoryLinens;

  /// No description provided for @categoryGenerators.
  ///
  /// In en, this message translates to:
  /// **'Generators'**
  String get categoryGenerators;

  /// No description provided for @categoryBackdrops.
  ///
  /// In en, this message translates to:
  /// **'Backdrops & props'**
  String get categoryBackdrops;

  /// No description provided for @categoryGowns.
  ///
  /// In en, this message translates to:
  /// **'Gowns & suits'**
  String get categoryGowns;

  /// No description provided for @categoryPhotoBooth.
  ///
  /// In en, this message translates to:
  /// **'Photo booth'**
  String get categoryPhotoBooth;

  /// No description provided for @categoryDrone.
  ///
  /// In en, this message translates to:
  /// **'Drone coverage'**
  String get categoryDrone;

  /// No description provided for @categoryLiveStreaming.
  ///
  /// In en, this message translates to:
  /// **'Live streaming'**
  String get categoryLiveStreaming;

  /// No description provided for @categorySoloPerformer.
  ///
  /// In en, this message translates to:
  /// **'Solo performers'**
  String get categorySoloPerformer;

  /// No description provided for @categoryDancers.
  ///
  /// In en, this message translates to:
  /// **'Dancers'**
  String get categoryDancers;

  /// No description provided for @categoryKidsEntertainers.
  ///
  /// In en, this message translates to:
  /// **'Kids\' entertainers'**
  String get categoryKidsEntertainers;

  /// No description provided for @categoryCakes.
  ///
  /// In en, this message translates to:
  /// **'Cakes & desserts'**
  String get categoryCakes;

  /// No description provided for @categoryMobileBar.
  ///
  /// In en, this message translates to:
  /// **'Bar & drinks'**
  String get categoryMobileBar;

  /// No description provided for @categoryFoodCarts.
  ///
  /// In en, this message translates to:
  /// **'Food carts'**
  String get categoryFoodCarts;

  /// No description provided for @categoryFlowers.
  ///
  /// In en, this message translates to:
  /// **'Florists'**
  String get categoryFlowers;

  /// No description provided for @categoryBalloons.
  ///
  /// In en, this message translates to:
  /// **'Balloons'**
  String get categoryBalloons;

  /// No description provided for @categoryCoordinators.
  ///
  /// In en, this message translates to:
  /// **'Coordinators'**
  String get categoryCoordinators;

  /// No description provided for @categoryUshers.
  ///
  /// In en, this message translates to:
  /// **'Ushers'**
  String get categoryUshers;

  /// No description provided for @categorySecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get categorySecurity;

  /// No description provided for @categoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get categoryCleaning;

  /// No description provided for @categoryHairMakeup.
  ///
  /// In en, this message translates to:
  /// **'Hair & makeup'**
  String get categoryHairMakeup;

  /// No description provided for @categoryBridalCars.
  ///
  /// In en, this message translates to:
  /// **'Bridal cars'**
  String get categoryBridalCars;

  /// No description provided for @categoryShuttles.
  ///
  /// In en, this message translates to:
  /// **'Guest shuttles'**
  String get categoryShuttles;

  /// No description provided for @occasionTitle.
  ///
  /// In en, this message translates to:
  /// **'{occasion} ideas'**
  String occasionTitle(String occasion);

  /// No description provided for @occasionTitleIn.
  ///
  /// In en, this message translates to:
  /// **'{occasion} ideas in {city}'**
  String occasionTitleIn(String occasion, String city);

  /// No description provided for @occasionPackages.
  ///
  /// In en, this message translates to:
  /// **'Ready-made packages'**
  String get occasionPackages;

  /// No description provided for @occasionAskPrice.
  ///
  /// In en, this message translates to:
  /// **'Ask for a price'**
  String get occasionAskPrice;

  /// No description provided for @occasionNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No ready-made {occasion} packages yet.'**
  String occasionNoPackages(String occasion);

  /// No description provided for @occasionNoPackagesIn.
  ///
  /// In en, this message translates to:
  /// **'No ready-made {occasion} packages in {city} yet.'**
  String occasionNoPackagesIn(String occasion, String city);

  /// No description provided for @occasionPlanner.
  ///
  /// In en, this message translates to:
  /// **'Have a Foxer plan it'**
  String get occasionPlanner;

  /// No description provided for @occasionPlannerBody.
  ///
  /// In en, this message translates to:
  /// **'Tell a planner what you want and they handle the rest.'**
  String get occasionPlannerBody;

  /// No description provided for @occasionFindPlanner.
  ///
  /// In en, this message translates to:
  /// **'Find a planner'**
  String get occasionFindPlanner;

  /// No description provided for @occasionYourself.
  ///
  /// In en, this message translates to:
  /// **'Plan it yourself'**
  String get occasionYourself;

  /// No description provided for @occasionNoneHere.
  ///
  /// In en, this message translates to:
  /// **'None here yet'**
  String get occasionNoneHere;

  /// No description provided for @planAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add date'**
  String get planAddDate;

  /// No description provided for @planGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get planGuests;

  /// No description provided for @planWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get planWhen;

  /// No description provided for @planApply.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get planApply;

  /// No description provided for @guestsUpTo20.
  ///
  /// In en, this message translates to:
  /// **'Up to 20'**
  String get guestsUpTo20;

  /// No description provided for @guests20to50.
  ///
  /// In en, this message translates to:
  /// **'20–50'**
  String get guests20to50;

  /// No description provided for @guests50to100.
  ///
  /// In en, this message translates to:
  /// **'50–100'**
  String get guests50to100;

  /// No description provided for @guests100plus.
  ///
  /// In en, this message translates to:
  /// **'100+'**
  String get guests100plus;

  /// No description provided for @allCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you can book'**
  String get allCategoriesTitle;

  /// No description provided for @allCategoriesFind.
  ///
  /// In en, this message translates to:
  /// **'Find a category'**
  String get allCategoriesFind;

  /// No description provided for @allCategoriesOccasions.
  ///
  /// In en, this message translates to:
  /// **'Occasions'**
  String get allCategoriesOccasions;

  /// No description provided for @allCategoriesVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get allCategoriesVenues;

  /// No description provided for @allCategoriesNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get allCategoriesNone;

  /// No description provided for @itemBookDays.
  ///
  /// In en, this message translates to:
  /// **'How many days?'**
  String get itemBookDays;

  /// No description provided for @itemBookQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get itemBookQuantity;

  /// No description provided for @itemBookQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {max}'**
  String itemBookQuantityInvalid(int max);

  /// No description provided for @itemBookPickup.
  ///
  /// In en, this message translates to:
  /// **'Pick up'**
  String get itemBookPickup;

  /// No description provided for @itemBookDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get itemBookDelivery;

  /// No description provided for @itemBookAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get itemBookAddress;

  /// No description provided for @itemBookLocation.
  ///
  /// In en, this message translates to:
  /// **'Where is the event?'**
  String get itemBookLocation;

  /// No description provided for @itemBookStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get itemBookStarts;

  /// No description provided for @itemBookNeedAddress.
  ///
  /// In en, this message translates to:
  /// **'Add the street and city for delivery.'**
  String get itemBookNeedAddress;

  /// No description provided for @itemBookUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get itemBookUseLocation;

  /// No description provided for @itemBookLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding where you are…'**
  String get itemBookLocating;

  /// No description provided for @itemBookLocationCheck.
  ///
  /// In en, this message translates to:
  /// **'Filled from where you are. Check it before you go on.'**
  String get itemBookLocationCheck;

  /// No description provided for @itemBookLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your address. Type it in instead.'**
  String get itemBookLocationFailed;

  /// No description provided for @itemBookStreet.
  ///
  /// In en, this message translates to:
  /// **'House/Unit & Street'**
  String get itemBookStreet;

  /// No description provided for @itemBookBarangay.
  ///
  /// In en, this message translates to:
  /// **'Barangay'**
  String get itemBookBarangay;

  /// No description provided for @itemBookCity.
  ///
  /// In en, this message translates to:
  /// **'City/Municipality'**
  String get itemBookCity;

  /// No description provided for @itemBookProvince.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get itemBookProvince;

  /// No description provided for @itemBookZip.
  ///
  /// In en, this message translates to:
  /// **'ZIP code'**
  String get itemBookZip;

  /// No description provided for @itemBookNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Add where the event is.'**
  String get itemBookNeedLocation;

  /// No description provided for @itemBookNeedDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date.'**
  String get itemBookNeedDate;

  /// No description provided for @itemBookBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get itemBookBook;

  /// No description provided for @itemBookedSub.
  ///
  /// In en, this message translates to:
  /// **'The Provider has been told. Follow it in Messages.'**
  String get itemBookedSub;

  /// No description provided for @itemBookDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get itemBookDone;

  /// No description provided for @itemBookedSeeBooking.
  ///
  /// In en, this message translates to:
  /// **'See your booking'**
  String get itemBookedSeeBooking;

  /// No description provided for @itemBookedMessage.
  ///
  /// In en, this message translates to:
  /// **'Message the Provider'**
  String get itemBookedMessage;

  /// No description provided for @itemBookSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book.'**
  String get itemBookSignIn;

  /// No description provided for @itemBookAbout.
  ///
  /// In en, this message translates to:
  /// **'About this'**
  String get itemBookAbout;

  /// No description provided for @itemBookPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get itemBookPriceFrom;

  /// No description provided for @itemBookDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'The details'**
  String get itemBookDetailsTitle;

  /// No description provided for @itemBookPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get itemBookPlaceLabel;

  /// No description provided for @itemBookPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Choose where it is'**
  String get itemBookPlaceHint;

  /// No description provided for @itemBookPlaceLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding your bookings and places…'**
  String get itemBookPlaceLoading;

  /// No description provided for @itemBookPlaceBookings.
  ///
  /// In en, this message translates to:
  /// **'Your bookings'**
  String get itemBookPlaceBookings;

  /// No description provided for @itemBookPlacePlaces.
  ///
  /// In en, this message translates to:
  /// **'Your places'**
  String get itemBookPlacePlaces;

  /// No description provided for @itemBookPlaceOther.
  ///
  /// In en, this message translates to:
  /// **'Somewhere else…'**
  String get itemBookPlaceOther;

  /// No description provided for @itemBookVenueName.
  ///
  /// In en, this message translates to:
  /// **'Venue name (optional)'**
  String get itemBookVenueName;

  /// No description provided for @itemBookNeedEventAddress.
  ///
  /// In en, this message translates to:
  /// **'Add the street and city of the event.'**
  String get itemBookNeedEventAddress;

  /// No description provided for @itemBookErrPlace.
  ///
  /// In en, this message translates to:
  /// **'Choose where the event is'**
  String get itemBookErrPlace;

  /// No description provided for @itemBookErrStreet.
  ///
  /// In en, this message translates to:
  /// **'Add the street'**
  String get itemBookErrStreet;

  /// No description provided for @itemBookErrCity.
  ///
  /// In en, this message translates to:
  /// **'Add the city'**
  String get itemBookErrCity;

  /// No description provided for @itemBookNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything the Provider should know?'**
  String get itemBookNotesTitle;

  /// No description provided for @itemBookNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Timing, setup, anything to plan for'**
  String get itemBookNotesHint;

  /// No description provided for @itemBookReviewWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get itemBookReviewWhen;

  /// No description provided for @itemBookReviewQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get itemBookReviewQuantity;

  /// No description provided for @itemBookReviewGetting.
  ///
  /// In en, this message translates to:
  /// **'Getting it'**
  String get itemBookReviewGetting;

  /// No description provided for @itemBookReviewWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get itemBookReviewWhere;

  /// No description provided for @itemBookReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get itemBookReviewNote;

  /// No description provided for @itemBookReviewPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get itemBookReviewPrice;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewsNone.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get reviewsNone;

  /// No description provided for @reviewsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String reviewsSeeAll(int count);

  /// No description provided for @reviewsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the reviews.'**
  String get reviewsLoadFailed;

  /// No description provided for @reviewWrite.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get reviewWrite;

  /// No description provided for @ticketReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get ticketReviewed;

  /// No description provided for @ticketBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get ticketBookAgain;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get reviewTitle;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tell others what it was like (optional)'**
  String get reviewHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get reviewSubmit;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your review is posted.'**
  String get reviewThanks;

  /// No description provided for @reviewFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t post your review. Try again.'**
  String get reviewFailed;

  /// No description provided for @reviewPickStars.
  ///
  /// In en, this message translates to:
  /// **'Choose a star rating.'**
  String get reviewPickStars;

  /// No description provided for @republicPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get republicPostTitle;

  /// No description provided for @republicPostGone.
  ///
  /// In en, this message translates to:
  /// **'This post is not available'**
  String get republicPostGone;

  /// No description provided for @republicPostGoneBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted, or it is not shared with you.'**
  String get republicPostGoneBody;

  /// No description provided for @republicTitle.
  ///
  /// In en, this message translates to:
  /// **'Republic'**
  String get republicTitle;

  /// No description provided for @republicViewPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get republicViewPosts;

  /// No description provided for @republicPostVideo.
  ///
  /// In en, this message translates to:
  /// **'Post a reel'**
  String get republicPostVideo;

  /// No description provided for @republicFilterSections.
  ///
  /// In en, this message translates to:
  /// **'Filter by section'**
  String get republicFilterSections;

  /// No description provided for @republicVideos.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get republicVideos;

  /// No description provided for @republicVideosSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get republicVideosSeeAll;

  /// No description provided for @republicVideosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reels yet'**
  String get republicVideosEmpty;

  /// No description provided for @republicVideosEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Reels people post in the Republic show up here.'**
  String get republicVideosEmptyHint;

  /// No description provided for @republicNearYou.
  ///
  /// In en, this message translates to:
  /// **'Reels near you'**
  String get republicNearYou;

  /// No description provided for @republicNearYouOff.
  ///
  /// In en, this message translates to:
  /// **'Show all reels'**
  String get republicNearYouOff;

  /// No description provided for @republicNearYouDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to see reels near you.'**
  String get republicNearYouDenied;

  /// No description provided for @republicNearYouUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t work out where you are.'**
  String get republicNearYouUnknown;

  /// No description provided for @republicNearYouEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reels near you yet'**
  String get republicNearYouEmpty;

  /// No description provided for @republicNearYouEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Reels will show here as Foxers post them.'**
  String get republicNearYouEmptyHint;

  /// No description provided for @republicComposeWhere.
  ///
  /// In en, this message translates to:
  /// **'Where was this reel taken?'**
  String get republicComposeWhere;

  /// No description provided for @republicComposeWhereRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the province and city where this reel was taken.'**
  String get republicComposeWhereRequired;

  /// No description provided for @republicVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'This reel could not play.'**
  String get republicVideoFailed;

  /// No description provided for @playerForYou.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get playerForYou;

  /// No description provided for @playerImIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in'**
  String get playerImIn;

  /// No description provided for @playerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playerSave;

  /// No description provided for @playerUnsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get playerUnsave;

  /// No description provided for @playerFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get playerFullScreen;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'{speed}x'**
  String playerSpeed(String speed);

  /// No description provided for @republicVideoSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Turn sound on'**
  String get republicVideoSoundOn;

  /// No description provided for @republicVideoSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Turn sound off'**
  String get republicVideoSoundOff;

  /// No description provided for @republicRowBody.
  ///
  /// In en, this message translates to:
  /// **'What the community is posting'**
  String get republicRowBody;

  /// No description provided for @republicTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get republicTabAll;

  /// No description provided for @republicTabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get republicTabCommunity;

  /// No description provided for @republicTabMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get republicTabMarketplace;

  /// No description provided for @republicEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing posted here yet. Be the first.'**
  String get republicEmpty;

  /// No description provided for @republicPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get republicPost;

  /// No description provided for @republicDraftRestored.
  ///
  /// In en, this message translates to:
  /// **'Draft restored'**
  String get republicDraftRestored;

  /// No description provided for @republicCompose.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get republicCompose;

  /// No description provided for @republicComposeHint.
  ///
  /// In en, this message translates to:
  /// **'Share something with the Republic'**
  String get republicComposeHint;

  /// No description provided for @republicPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted.'**
  String get republicPosted;

  /// No description provided for @republicPostFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t post that. Try again.'**
  String get republicPostFailed;

  /// No description provided for @republicLikeFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your like.'**
  String get republicLikeFailed;

  /// No description provided for @republicComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get republicComments;

  /// No description provided for @republicNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get republicNoComments;

  /// No description provided for @republicCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get republicCommentHint;

  /// No description provided for @republicSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get republicSend;

  /// No description provided for @republicCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t post your comment.'**
  String get republicCommentFailed;

  /// No description provided for @republicAddVideo.
  ///
  /// In en, this message translates to:
  /// **'Add a video'**
  String get republicAddVideo;

  /// No description provided for @republicRemoveVideo.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get republicRemoveVideo;

  /// No description provided for @republicVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That video is over 100 MB. Pick a shorter one.'**
  String get republicVideoTooLarge;

  /// No description provided for @republicVideoSize.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String republicVideoSize(String size);

  /// No description provided for @republicVideoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent}%'**
  String republicVideoUploading(int percent);

  /// No description provided for @republicEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get republicEdited;

  /// No description provided for @republicJustNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get republicJustNow;

  /// No description provided for @republicMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String republicMinutesAgo(int count);

  /// No description provided for @republicHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String republicHoursAgo(int count);

  /// No description provided for @republicMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get republicMore;

  /// No description provided for @republicSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get republicSeeMore;

  /// No description provided for @republicSeeLess.
  ///
  /// In en, this message translates to:
  /// **'See less'**
  String get republicSeeLess;

  /// No description provided for @republicMenuCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get republicMenuCopyLink;

  /// No description provided for @republicMenuSave.
  ///
  /// In en, this message translates to:
  /// **'Save post'**
  String get republicMenuSave;

  /// No description provided for @republicMenuUnsave.
  ///
  /// In en, this message translates to:
  /// **'Unsave'**
  String get republicMenuUnsave;

  /// No description provided for @republicMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get republicMenuEdit;

  /// No description provided for @republicMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get republicMenuDelete;

  /// No description provided for @republicMenuHide.
  ///
  /// In en, this message translates to:
  /// **'Hide post'**
  String get republicMenuHide;

  /// No description provided for @republicMenuReport.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get republicMenuReport;

  /// No description provided for @republicLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get republicLinkCopied;

  /// No description provided for @republicSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get republicSaved;

  /// No description provided for @republicUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get republicUnsaved;

  /// No description provided for @republicUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get republicUndo;

  /// No description provided for @republicHidden.
  ///
  /// In en, this message translates to:
  /// **'Post hidden'**
  String get republicHidden;

  /// No description provided for @republicDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get republicDeleted;

  /// No description provided for @republicEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get republicEditTitle;

  /// No description provided for @republicEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get republicEditSave;

  /// No description provided for @republicUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated'**
  String get republicUpdated;

  /// No description provided for @republicDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get republicDeleteTitle;

  /// No description provided for @republicDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get republicDeleteBody;

  /// No description provided for @republicDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get republicDeleteConfirm;

  /// No description provided for @republicCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get republicCancel;

  /// No description provided for @republicMenuBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String republicMenuBlock(String name);

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see each other\'s posts and they cannot message you. You can unblock them any time in Settings.'**
  String get blockBody;

  /// No description provided for @blockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockConfirm;

  /// No description provided for @blockDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked.'**
  String blockDone(String name);

  /// No description provided for @blockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not block them. Try again.'**
  String get blockFailed;

  /// No description provided for @foxerMenuBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get foxerMenuBlock;

  /// No description provided for @foxerMenuReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get foxerMenuReport;

  /// No description provided for @citizenNotFound.
  ///
  /// In en, this message translates to:
  /// **'Citizen profile not found'**
  String get citizenNotFound;

  /// No description provided for @citizenNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This citizen may not exist, has changed their handle, or their passport is private.'**
  String get citizenNotFoundBody;

  /// No description provided for @citizenShare.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get citizenShare;

  /// No description provided for @citizenLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Profile link copied.'**
  String get citizenLinkCopied;

  /// No description provided for @citizenMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get citizenMessage;

  /// No description provided for @citizenMessageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the chat. Try again.'**
  String get citizenMessageFailed;

  /// No description provided for @citizenPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner Foxer'**
  String get citizenPartner;

  /// No description provided for @citizenSince.
  ///
  /// In en, this message translates to:
  /// **'Citizen since {year}'**
  String citizenSince(String year);

  /// No description provided for @citizenFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get citizenFollowers;

  /// No description provided for @citizenFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get citizenFollowing;

  /// No description provided for @citizenStatStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get citizenStatStamps;

  /// No description provided for @citizenStatBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get citizenStatBadges;

  /// No description provided for @citizenStatPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get citizenStatPosts;

  /// No description provided for @citizenTabStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get citizenTabStamps;

  /// No description provided for @citizenTabBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get citizenTabBadges;

  /// No description provided for @citizenTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get citizenTabActivity;

  /// No description provided for @citizenTabPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get citizenTabPosts;

  /// No description provided for @citizenMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get citizenMore;

  /// No description provided for @citizenTabOfferings.
  ///
  /// In en, this message translates to:
  /// **'Offerings'**
  String get citizenTabOfferings;

  /// Screen reader label for a passport stamp; details is the place and the date or city.
  ///
  /// In en, this message translates to:
  /// **'Passport stamp: {details}'**
  String foxStampLabel(String details);

  /// No description provided for @citizenNoStamps.
  ///
  /// In en, this message translates to:
  /// **'No venue stamps yet'**
  String get citizenNoStamps;

  /// No description provided for @citizenNoStampsBody.
  ///
  /// In en, this message translates to:
  /// **'Going to events at verified Republic venues earns collectible passport stamps.'**
  String get citizenNoStampsBody;

  /// No description provided for @citizenNoBadges.
  ///
  /// In en, this message translates to:
  /// **'No badges earned yet'**
  String get citizenNoBadges;

  /// No description provided for @citizenNoBadgesBody.
  ///
  /// In en, this message translates to:
  /// **'Badges come from exploring venues and posting in the community.'**
  String get citizenNoBadgesBody;

  /// No description provided for @citizenNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No Republic posts yet'**
  String get citizenNoPosts;

  /// No description provided for @citizenAddBio.
  ///
  /// In en, this message translates to:
  /// **'Add a bio'**
  String get citizenAddBio;

  /// No description provided for @citizenLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that link.'**
  String get citizenLinkFailed;

  /// No description provided for @citizenLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get citizenLoadMore;

  /// No description provided for @citizenComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String citizenComments(int count);

  /// No description provided for @citizenNoPostsBody.
  ///
  /// In en, this message translates to:
  /// **'This citizen has not shared anything in the Republic feed yet.'**
  String get citizenNoPostsBody;

  /// No description provided for @citizenUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked {date}'**
  String citizenUnlocked(String date);

  /// No description provided for @citizenVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues hosted'**
  String get citizenVenues;

  /// No description provided for @citizenServices.
  ///
  /// In en, this message translates to:
  /// **'Talent and services'**
  String get citizenServices;

  /// No description provided for @citizenGear.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get citizenGear;

  /// No description provided for @reportUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this Foxer'**
  String get reportUserTitle;

  /// No description provided for @reportVenueTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this venue'**
  String get reportVenueTitle;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Try again.'**
  String get reportFailed;

  /// No description provided for @venueReport.
  ///
  /// In en, this message translates to:
  /// **'Report this venue'**
  String get venueReport;

  /// No description provided for @republicActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get republicActionFailed;

  /// No description provided for @republicSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved posts'**
  String get republicSavedTitle;

  /// No description provided for @republicSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Save a post from its menu.'**
  String get republicSavedEmpty;

  /// No description provided for @republicReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this post'**
  String get republicReportTitle;

  /// No description provided for @republicReported.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we\'ll take a look.'**
  String get republicReported;

  /// No description provided for @republicReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get republicReasonSpam;

  /// No description provided for @republicReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get republicReasonHarassment;

  /// No description provided for @republicReasonHate.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get republicReasonHate;

  /// No description provided for @republicReasonNudity.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual content'**
  String get republicReasonNudity;

  /// No description provided for @republicReasonViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence or dangerous content'**
  String get republicReasonViolence;

  /// No description provided for @republicReasonMisinfo.
  ///
  /// In en, this message translates to:
  /// **'Misinformation'**
  String get republicReasonMisinfo;

  /// No description provided for @republicReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get republicReasonOther;

  /// No description provided for @republicComposePrompt.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get republicComposePrompt;

  /// No description provided for @republicLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get republicLike;

  /// No description provided for @republicReactLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get republicReactLove;

  /// No description provided for @republicReactHaha.
  ///
  /// In en, this message translates to:
  /// **'Haha'**
  String get republicReactHaha;

  /// No description provided for @republicReactWow.
  ///
  /// In en, this message translates to:
  /// **'Wow'**
  String get republicReactWow;

  /// No description provided for @republicReactSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get republicReactSad;

  /// No description provided for @republicReactAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get republicReactAngry;

  /// No description provided for @republicReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get republicReactions;

  /// No description provided for @republicHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Slide, then let go'**
  String get republicHoldHint;

  /// No description provided for @republicWhoAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String republicWhoAll(int count);

  /// No description provided for @republicSearchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 post} other{{count} posts}}'**
  String republicSearchCount(int count);

  /// No description provided for @republicSearchTagged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 post tagged {tag}} other{{count} posts tagged {tag}}}'**
  String republicSearchTagged(int count, String tag);

  /// No description provided for @republicSearchRelated.
  ///
  /// In en, this message translates to:
  /// **'Related tags'**
  String get republicSearchRelated;

  /// No description provided for @republicSearchMeta.
  ///
  /// In en, this message translates to:
  /// **'{time} · {count, plural, =1{1 reaction} other{{count} reactions}}'**
  String republicSearchMeta(String time, int count);

  /// No description provided for @republicSearchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get republicSearchClose;

  /// No description provided for @republicTabPartners.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get republicTabPartners;

  /// No description provided for @republicSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the Republic'**
  String get republicSearchHint;

  /// No description provided for @republicSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts match “{query}”.'**
  String republicSearchEmpty(String query);

  /// No description provided for @republicClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get republicClearSearch;

  /// No description provided for @republicShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get republicShare;

  /// No description provided for @republicRepost.
  ///
  /// In en, this message translates to:
  /// **'Repost'**
  String get republicRepost;

  /// No description provided for @republicRepostTitle.
  ///
  /// In en, this message translates to:
  /// **'Repost to your feed'**
  String get republicRepostTitle;

  /// No description provided for @republicRepostHint.
  ///
  /// In en, this message translates to:
  /// **'Say something about this…'**
  String get republicRepostHint;

  /// No description provided for @republicReposted.
  ///
  /// In en, this message translates to:
  /// **'Reposted to your feed.'**
  String get republicReposted;

  /// No description provided for @republicSendInMessage.
  ///
  /// In en, this message translates to:
  /// **'Send in message'**
  String get republicSendInMessage;

  /// No description provided for @republicSendPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Send post'**
  String get republicSendPostTitle;

  /// No description provided for @republicSendSearch.
  ///
  /// In en, this message translates to:
  /// **'Search your chats'**
  String get republicSendSearch;

  /// No description provided for @republicSendCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a message…'**
  String get republicSendCaptionHint;

  /// No description provided for @republicSendNoChats.
  ///
  /// In en, this message translates to:
  /// **'No chats to send to. Start a chat first.'**
  String get republicSendNoChats;

  /// No description provided for @republicPostSent.
  ///
  /// In en, this message translates to:
  /// **'Post sent.'**
  String get republicPostSent;

  /// No description provided for @republicPostSentMany.
  ///
  /// In en, this message translates to:
  /// **'Post sent to {count} chats.'**
  String republicPostSentMany(int count);

  /// No description provided for @republicSendPostFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send that post. Try again.'**
  String get republicSendPostFailed;

  /// No description provided for @republicVerifiedStamp.
  ///
  /// In en, this message translates to:
  /// **'Verified Venue Stamp'**
  String get republicVerifiedStamp;

  /// No description provided for @republicVerifiedBooking.
  ///
  /// In en, this message translates to:
  /// **'Verified booking'**
  String get republicVerifiedBooking;

  /// No description provided for @republicVotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String republicVotesCount(int count);

  /// No description provided for @republicVoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Your vote didn\'t go through.'**
  String get republicVoteFailed;

  /// No description provided for @republicPinned.
  ///
  /// In en, this message translates to:
  /// **'Featured in Republic'**
  String get republicPinned;

  /// No description provided for @republicFromEarlier.
  ///
  /// In en, this message translates to:
  /// **'From earlier'**
  String get republicFromEarlier;

  /// No description provided for @republicVenueSpotlight.
  ///
  /// In en, this message translates to:
  /// **'Venue spotlight'**
  String get republicVenueSpotlight;

  /// No description provided for @republicSortPosts.
  ///
  /// In en, this message translates to:
  /// **'Sort posts'**
  String get republicSortPosts;

  /// No description provided for @republicSortForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get republicSortForYou;

  /// No description provided for @republicSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get republicSortRecent;

  /// No description provided for @republicNewPosts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new post} other{{count} new posts}}'**
  String republicNewPosts(int count);

  /// No description provided for @republicBookVenue.
  ///
  /// In en, this message translates to:
  /// **'Book venue'**
  String get republicBookVenue;

  /// No description provided for @republicRentGear.
  ///
  /// In en, this message translates to:
  /// **'Rent gear'**
  String get republicRentGear;

  /// No description provided for @republicBookService.
  ///
  /// In en, this message translates to:
  /// **'Book service'**
  String get republicBookService;

  /// No description provided for @republicGetTickets.
  ///
  /// In en, this message translates to:
  /// **'Get tickets'**
  String get republicGetTickets;

  /// No description provided for @republicMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get republicMessage;

  /// No description provided for @republicPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Official Partner Foxer opportunity'**
  String get republicPartnerTitle;

  /// No description provided for @republicPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'Available for funding, package allocations and co-host production.'**
  String get republicPartnerBody;

  /// No description provided for @republicContactPartner.
  ///
  /// In en, this message translates to:
  /// **'Contact partner'**
  String get republicContactPartner;

  /// No description provided for @republicSharedPost.
  ///
  /// In en, this message translates to:
  /// **'Shared a post'**
  String get republicSharedPost;

  /// No description provided for @commentsCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get commentsCreator;

  /// No description provided for @commentsAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment…'**
  String get commentsAddHint;

  /// No description provided for @commentsMention.
  ///
  /// In en, this message translates to:
  /// **'Mention someone'**
  String get commentsMention;

  /// No description provided for @commentsViewMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{View 1 more reply} other{View {count} more replies}}'**
  String commentsViewMore(int count);

  /// No description provided for @commentsHideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide replies'**
  String get commentsHideReplies;

  /// No description provided for @commentsCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get commentsCopyText;

  /// No description provided for @commentsCopied.
  ///
  /// In en, this message translates to:
  /// **'Comment copied'**
  String get commentsCopied;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTitle;

  /// No description provided for @shareSendInMessages.
  ///
  /// In en, this message translates to:
  /// **'Send in Messages'**
  String get shareSendInMessages;

  /// No description provided for @shareOnFoxPassport.
  ///
  /// In en, this message translates to:
  /// **'On FoxPassport'**
  String get shareOnFoxPassport;

  /// No description provided for @shareOutside.
  ///
  /// In en, this message translates to:
  /// **'Share outside FoxPassport'**
  String get shareOutside;

  /// No description provided for @sharePlanLike.
  ///
  /// In en, this message translates to:
  /// **'Plan one like this'**
  String get sharePlanLike;

  /// No description provided for @shareTextMessage.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get shareTextMessage;

  /// No description provided for @shareEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get shareEmail;

  /// No description provided for @shareNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get shareNotInterested;

  /// No description provided for @shareSendTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send to 1} other{Send to {count}}}'**
  String shareSendTo(int count);

  /// No description provided for @shareReposted.
  ///
  /// In en, this message translates to:
  /// **'Reposted to your profile · Your followers will see it in Following'**
  String get shareReposted;

  /// No description provided for @shareUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shareUndo;

  /// No description provided for @shareRepostUndone.
  ///
  /// In en, this message translates to:
  /// **'Repost removed'**
  String get shareRepostUndone;

  /// No description provided for @republicTypeStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get republicTypeStory;

  /// No description provided for @republicTypePoll.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get republicTypePoll;

  /// No description provided for @republicTypeVenue.
  ///
  /// In en, this message translates to:
  /// **'Spotlight'**
  String get republicTypeVenue;

  /// No description provided for @republicVisibility.
  ///
  /// In en, this message translates to:
  /// **'Who can see this'**
  String get republicVisibility;

  /// No description provided for @republicVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get republicVisibilityPublic;

  /// No description provided for @republicVisibilityFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get republicVisibilityFollowers;

  /// No description provided for @republicVisibilityOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get republicVisibilityOnlyMe;

  /// No description provided for @republicPosting.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get republicPosting;

  /// No description provided for @republicPostingPercent.
  ///
  /// In en, this message translates to:
  /// **'Posting… {percent}%'**
  String republicPostingPercent(int percent);

  /// No description provided for @republicPollHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the Republic a question…'**
  String get republicPollHint;

  /// No description provided for @republicPollOption.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String republicPollOption(int n);

  /// No description provided for @republicAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get republicAddOption;

  /// No description provided for @republicAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get republicAddPhotos;

  /// No description provided for @republicPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} photos'**
  String republicPhotoCount(int count, int max);

  /// No description provided for @republicComposeNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Fill at least 2 options to post.'**
  String get republicComposeNeedTwo;

  /// No description provided for @republicComposePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos {count} of {max}'**
  String republicComposePhotos(int count, int max);

  /// No description provided for @republicComposeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get republicComposeVideo;

  /// No description provided for @republicComposeTrayNote.
  ///
  /// In en, this message translates to:
  /// **'Videos up to 100 MB. Video posts also show up in Home.'**
  String get republicComposeTrayNote;

  /// No description provided for @republicComposeCitizenLimit.
  ///
  /// In en, this message translates to:
  /// **'A post can have up to {count} photos, or one video.'**
  String republicComposeCitizenLimit(int count);

  /// No description provided for @republicChooseVenue.
  ///
  /// In en, this message translates to:
  /// **'Choose a venue'**
  String get republicChooseVenue;

  /// No description provided for @republicNoVenues.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a venue to spotlight yet.'**
  String get republicNoVenues;

  /// No description provided for @republicReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get republicReply;

  /// No description provided for @republicReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String republicReplyingTo(String name);

  /// No description provided for @republicEditingComment.
  ///
  /// In en, this message translates to:
  /// **'Editing your comment'**
  String get republicEditingComment;

  /// No description provided for @republicEditComment.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get republicEditComment;

  /// No description provided for @republicDeleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get republicDeleteComment;

  /// No description provided for @republicDeleteCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get republicDeleteCommentTitle;

  /// No description provided for @republicNoReactions.
  ///
  /// In en, this message translates to:
  /// **'No reactions yet.'**
  String get republicNoReactions;

  /// No description provided for @republicCommentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String republicCommentsCount(int count);

  /// No description provided for @republicRepostsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} repost} other{{n} reposts}}'**
  String republicRepostsCount(int count, String n);

  /// No description provided for @republicViewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} view} other{{n} views}}'**
  String republicViewsCount(int count, String n);

  /// No description provided for @republicSendsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} sent'**
  String republicSendsCount(String n);

  /// No description provided for @republicSharesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} share} other{{n} shares}}'**
  String republicSharesCount(int count, String n);

  /// No description provided for @republicDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String republicDaysAgo(int count);

  /// No description provided for @passportTabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get passportTabProgress;

  /// No description provided for @passportTabStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get passportTabStamps;

  /// No description provided for @passportTabMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get passportTabMatches;

  /// No description provided for @passportTabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get passportTabSaved;

  /// No description provided for @passportShareProfile.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get passportShareProfile;

  /// No description provided for @passportMenu.
  ///
  /// In en, this message translates to:
  /// **'Passport menu'**
  String get passportMenu;

  /// No description provided for @passportSavedPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you can see what you saved'**
  String get passportSavedPrivate;

  /// No description provided for @passportMenuWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get passportMenuWallet;

  /// No description provided for @passportMenuRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get passportMenuRewards;

  /// No description provided for @passportMenuMatches.
  ///
  /// In en, this message translates to:
  /// **'Match requests'**
  String get passportMenuMatches;

  /// No description provided for @passportMenuBecomeFoxer.
  ///
  /// In en, this message translates to:
  /// **'Become a Foxer'**
  String get passportMenuBecomeFoxer;

  /// No description provided for @passportMenuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings and privacy'**
  String get passportMenuSettings;

  /// No description provided for @passportMenuQr.
  ///
  /// In en, this message translates to:
  /// **'My QR code'**
  String get passportMenuQr;

  /// No description provided for @passportMenuYours.
  ///
  /// In en, this message translates to:
  /// **'Yours only'**
  String get passportMenuYours;

  /// No description provided for @passportMenuGrow.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get passportMenuGrow;

  /// No description provided for @passportMenuAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get passportMenuAccount;

  /// No description provided for @passportMenuHandle.
  ///
  /// In en, this message translates to:
  /// **'@{handle} · Citizen'**
  String passportMenuHandle(String handle);

  /// No description provided for @passportMenuWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Your Tokens and history'**
  String get passportMenuWalletSub;

  /// No description provided for @passportMenuRewardsSub.
  ///
  /// In en, this message translates to:
  /// **'Milestones, challenges and what Tokens buy'**
  String get passportMenuRewardsSub;

  /// No description provided for @passportMenuPlacesSub.
  ///
  /// In en, this message translates to:
  /// **'Places you\'ve added'**
  String get passportMenuPlacesSub;

  /// No description provided for @passportMenuMatchesSub.
  ///
  /// In en, this message translates to:
  /// **'Also in Bookings'**
  String get passportMenuMatchesSub;

  /// No description provided for @passportMenuBecomeFoxerSub.
  ///
  /// In en, this message translates to:
  /// **'Host, list a venue, gear or talent'**
  String get passportMenuBecomeFoxerSub;

  /// No description provided for @passportTabEarn.
  ///
  /// In en, this message translates to:
  /// **'Earn'**
  String get passportTabEarn;

  /// No description provided for @passportSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved posts yet.'**
  String get passportSavedEmpty;

  /// No description provided for @passportSavedAction.
  ///
  /// In en, this message translates to:
  /// **'Browse Republic'**
  String get passportSavedAction;

  /// No description provided for @passportEarnIntro.
  ///
  /// In en, this message translates to:
  /// **'Apply to become a Foxer — hosts, venues, gear and talent keep FoxPassport running.'**
  String get passportEarnIntro;

  /// No description provided for @passportEarnApply.
  ///
  /// In en, this message translates to:
  /// **'Apply on web'**
  String get passportEarnApply;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to log in again to use FoxPassport.'**
  String get signOutConfirmBody;

  /// No description provided for @signOutStay.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get signOutStay;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you out. Try again.'**
  String get signOutFailed;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsernameLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneLabel;

  /// No description provided for @profileBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBioLabel;

  /// No description provided for @profileSocialTitle.
  ///
  /// In en, this message translates to:
  /// **'Social links'**
  String get profileSocialTitle;

  /// No description provided for @profileSocialHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile, so people can find you elsewhere.'**
  String get profileSocialHint;

  /// No description provided for @profileSocialAdd.
  ///
  /// In en, this message translates to:
  /// **'Add social link'**
  String get profileSocialAdd;

  /// No description provided for @profileSocialRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get profileSocialRemove;

  /// No description provided for @profileSocialDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get profileSocialDone;

  /// No description provided for @profileSocialHandleHint.
  ///
  /// In en, this message translates to:
  /// **'@yourname or a link'**
  String get profileSocialHandleHint;

  /// No description provided for @profileSocialWebsiteHint.
  ///
  /// In en, this message translates to:
  /// **'https://your-site.com'**
  String get profileSocialWebsiteHint;

  /// No description provided for @profilePrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Private profile'**
  String get profilePrivateTitle;

  /// No description provided for @profilePrivateBody.
  ///
  /// In en, this message translates to:
  /// **'New followers must be approved by you. Your followers and following lists are hidden from everyone else.'**
  String get profilePrivateBody;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your photo was updated.'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update your photo. Try again.'**
  String get profilePhotoFailed;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile was updated.'**
  String get profileUpdated;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update your profile. Try again.'**
  String get profileUpdateFailed;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your full profile, so this shows what we have.'**
  String get profileLoadFailed;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get profileVerify;

  /// No description provided for @identityTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get identityTitle;

  /// No description provided for @identityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your verification.'**
  String get identityLoadFailed;

  /// No description provided for @identityIntro.
  ///
  /// In en, this message translates to:
  /// **'Optional. Send a photo of a government ID and an admin will review it. Approval adds a Verified badge to your profile. You can book without it.'**
  String get identityIntro;

  /// No description provided for @identityKind.
  ///
  /// In en, this message translates to:
  /// **'WHAT ARE YOU SENDING?'**
  String get identityKind;

  /// No description provided for @identityTypePassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get identityTypePassport;

  /// No description provided for @identityTypeLicense.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s license'**
  String get identityTypeLicense;

  /// No description provided for @identityTypeNational.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get identityTypeNational;

  /// No description provided for @identityTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get identityTypeOther;

  /// No description provided for @identityIdPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of your ID'**
  String get identityIdPhoto;

  /// No description provided for @identitySelfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie (optional)'**
  String get identitySelfie;

  /// No description provided for @identityChosen.
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get identityChosen;

  /// No description provided for @identitySubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get identitySubmit;

  /// No description provided for @identitySent.
  ///
  /// In en, this message translates to:
  /// **'Sent. We\'ll review it soon.'**
  String get identitySent;

  /// No description provided for @identityFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your ID. Try again.'**
  String get identityFailed;

  /// No description provided for @identityVerified.
  ///
  /// In en, this message translates to:
  /// **'Your identity is verified.'**
  String get identityVerified;

  /// No description provided for @identityPending.
  ///
  /// In en, this message translates to:
  /// **'Your ID is being reviewed. Sent {date}.'**
  String identityPending(String date);

  /// No description provided for @identityRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last submission was not approved. You can send another.'**
  String get identityRejected;

  /// No description provided for @identityRejectedWhy.
  ///
  /// In en, this message translates to:
  /// **'Your last submission was not approved: {reason}'**
  String identityRejectedWhy(String reason);

  /// No description provided for @a11yDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease {thing}'**
  String a11yDecrease(String thing);

  /// No description provided for @a11yIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase {thing}'**
  String a11yIncrease(String thing);

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// No description provided for @bidsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get bidsTitle;

  /// No description provided for @openSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open event slots'**
  String get openSlotsTitle;

  /// No description provided for @openSlotsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No open slots right now'**
  String get openSlotsEmpty;

  /// No description provided for @openSlotsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Events looking for a service show here.'**
  String get openSlotsEmptyBody;

  /// No description provided for @openSlotsAnySlot.
  ///
  /// In en, this message translates to:
  /// **'A service'**
  String get openSlotsAnySlot;

  /// No description provided for @openSlotsAnyGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get openSlotsAnyGear;

  /// No description provided for @openSlotsGear.
  ///
  /// In en, this message translates to:
  /// **'Your gear'**
  String get openSlotsGear;

  /// No description provided for @openSlotsNoGear.
  ///
  /// In en, this message translates to:
  /// **'List some gear first.'**
  String get openSlotsNoGear;

  /// No description provided for @openSlotsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get openSlotsApply;

  /// No description provided for @openSlotsApplyTo.
  ///
  /// In en, this message translates to:
  /// **'Apply to {event}'**
  String openSlotsApplyTo(String event);

  /// No description provided for @openSlotsService.
  ///
  /// In en, this message translates to:
  /// **'Your service'**
  String get openSlotsService;

  /// No description provided for @openSlotsPrice.
  ///
  /// In en, this message translates to:
  /// **'Your price ({currency})'**
  String openSlotsPrice(String currency);

  /// No description provided for @openSlotsPitch.
  ///
  /// In en, this message translates to:
  /// **'Tell them why you fit'**
  String get openSlotsPitch;

  /// No description provided for @openSlotsSend.
  ///
  /// In en, this message translates to:
  /// **'Send application'**
  String get openSlotsSend;

  /// No description provided for @openSlotsApplied.
  ///
  /// In en, this message translates to:
  /// **'Application sent.'**
  String get openSlotsApplied;

  /// No description provided for @openSlotsNoService.
  ///
  /// In en, this message translates to:
  /// **'List a service first.'**
  String get openSlotsNoService;

  /// No description provided for @openSlotsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Try again.'**
  String get openSlotsFailed;

  /// No description provided for @bidsIntro.
  ///
  /// In en, this message translates to:
  /// **'Foxers who applied to supply your events. Accepting one adds them to the event.'**
  String get bidsIntro;

  /// No description provided for @bidsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get bidsEmpty;

  /// No description provided for @bidsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When a Foxer offers a service or gear for this event, it shows here.'**
  String get bidsEmptyBody;

  /// No description provided for @bidFor.
  ///
  /// In en, this message translates to:
  /// **'For: {slot}'**
  String bidFor(String slot);

  /// No description provided for @bidAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get bidAccept;

  /// No description provided for @bidReject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get bidReject;

  /// No description provided for @bidLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get bidLowest;

  /// No description provided for @bidAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted. They are on the event.'**
  String get bidAccepted;

  /// No description provided for @bidRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined.'**
  String get bidRejected;

  /// No description provided for @bidActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not answer. Try again.'**
  String get bidActionFailed;

  /// No description provided for @bidStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get bidStatusAccepted;

  /// No description provided for @bidStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get bidStatusRejected;

  /// No description provided for @bidStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get bidStatusWithdrawn;

  /// No description provided for @teamIntro.
  ///
  /// In en, this message translates to:
  /// **'Add Organizers and Check-in Helpers to what you run. Prices, payouts, refunds and the team itself stay with you.'**
  String get teamIntro;

  /// No description provided for @teamYourVenues.
  ///
  /// In en, this message translates to:
  /// **'Your venues'**
  String get teamYourVenues;

  /// No description provided for @teamYourEvents.
  ///
  /// In en, this message translates to:
  /// **'Your upcoming events'**
  String get teamYourEvents;

  /// No description provided for @teamNoVenues.
  ///
  /// In en, this message translates to:
  /// **'You have no venues yet.'**
  String get teamNoVenues;

  /// No description provided for @teamNoEvents.
  ///
  /// In en, this message translates to:
  /// **'You have no upcoming events.'**
  String get teamNoEvents;

  /// No description provided for @teamAcceptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept requests from Organizers'**
  String get teamAcceptsTitle;

  /// No description provided for @teamAcceptsBody.
  ///
  /// In en, this message translates to:
  /// **'Approved Organizers can ask to join. You decide on every request.'**
  String get teamAcceptsBody;

  /// No description provided for @teamRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests to join'**
  String get teamRequests;

  /// No description provided for @teamAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get teamAccept;

  /// No description provided for @teamDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get teamDecline;

  /// No description provided for @teamKindOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get teamKindOrganizer;

  /// No description provided for @teamKindHelper.
  ///
  /// In en, this message translates to:
  /// **'Check-in Helper'**
  String get teamKindHelper;

  /// No description provided for @teamHintOrganizer.
  ///
  /// In en, this message translates to:
  /// **'An approved Organizer who helps you run this. Find them by name or city, or type their email. They must accept, and the invitation expires after 14 days.'**
  String get teamHintOrganizer;

  /// No description provided for @teamHintHelper.
  ///
  /// In en, this message translates to:
  /// **'Anyone, added straight away, who can only check guests in at the door.'**
  String get teamHintHelper;

  /// No description provided for @teamFieldOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Search by name or city, or type an email'**
  String get teamFieldOrganizer;

  /// No description provided for @teamFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Their email address'**
  String get teamFieldHelper;

  /// No description provided for @teamSendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get teamSendInvite;

  /// No description provided for @teamAddHelper.
  ///
  /// In en, this message translates to:
  /// **'Add helper'**
  String get teamAddHelper;

  /// No description provided for @teamSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching Organizers…'**
  String get teamSearching;

  /// No description provided for @teamNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No approved Organizers match. You can still invite someone by email.'**
  String get teamNoMatches;

  /// No description provided for @teamInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get teamInvite;

  /// No description provided for @teamOnTeamAlready.
  ///
  /// In en, this message translates to:
  /// **'On the team'**
  String get teamOnTeamAlready;

  /// No description provided for @teamOnTheTeam.
  ///
  /// In en, this message translates to:
  /// **'On the team'**
  String get teamOnTheTeam;

  /// No description provided for @teamWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get teamWaiting;

  /// No description provided for @teamSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String teamSince(String date);

  /// No description provided for @teamExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String teamExpires(String date);

  /// No description provided for @teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one else yet. Only you can run this.'**
  String get teamEmpty;

  /// No description provided for @teamLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your team.'**
  String get teamLoadFailed;

  /// No description provided for @teamRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teamRemove;

  /// No description provided for @teamWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get teamWithdraw;

  /// No description provided for @teamRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String teamRemoveTitle(String name);

  /// No description provided for @teamRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They will no longer be on this team.'**
  String get teamRemoveBody;

  /// No description provided for @teamWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw the invitation to {name}?'**
  String teamWithdrawTitle(String name);

  /// No description provided for @teamWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'They will no longer be able to accept it.'**
  String get teamWithdrawBody;

  /// No description provided for @teamPast.
  ///
  /// In en, this message translates to:
  /// **'Past ({count})'**
  String teamPast(int count);

  /// No description provided for @teamPastExpired.
  ///
  /// In en, this message translates to:
  /// **'Invitation expired'**
  String get teamPastExpired;

  /// No description provided for @teamPastDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get teamPastDeclined;

  /// No description provided for @teamPastFinished.
  ///
  /// In en, this message translates to:
  /// **'Event over'**
  String get teamPastFinished;

  /// No description provided for @teamPastLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get teamPastLeft;

  /// No description provided for @teamPastRevoked.
  ///
  /// In en, this message translates to:
  /// **'Organizer role removed'**
  String get teamPastRevoked;

  /// No description provided for @teamPastRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get teamPastRemoved;

  /// No description provided for @teamInvited.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get teamInvited;

  /// No description provided for @teamHelperAdded.
  ///
  /// In en, this message translates to:
  /// **'Helper added'**
  String get teamHelperAdded;

  /// No description provided for @teamRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the team'**
  String get teamRemoved;

  /// No description provided for @teamWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Invitation withdrawn'**
  String get teamWithdrawn;

  /// No description provided for @teamRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get teamRequestAccepted;

  /// No description provided for @teamRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get teamRequestDeclined;

  /// No description provided for @teamActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get teamActionFailed;

  /// No description provided for @roleApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get roleApplyTitle;

  /// No description provided for @roleApplyAbout.
  ///
  /// In en, this message translates to:
  /// **'About what you offer'**
  String get roleApplyAbout;

  /// No description provided for @roleApplyBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business or trade name'**
  String get roleApplyBusiness;

  /// No description provided for @roleApplyProviderTypes.
  ///
  /// In en, this message translates to:
  /// **'Gear, services, or performances you offer'**
  String get roleApplyProviderTypes;

  /// No description provided for @roleApplyServiceTypes.
  ///
  /// In en, this message translates to:
  /// **'Services you offer'**
  String get roleApplyServiceTypes;

  /// No description provided for @roleApplyCommaHint.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas'**
  String get roleApplyCommaHint;

  /// No description provided for @roleApplyExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get roleApplyExperience;

  /// No description provided for @roleApplyPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Links to your work'**
  String get roleApplyPortfolio;

  /// No description provided for @profileSpecialties.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get profileSpecialties;

  /// No description provided for @profileSpecialtiesHint.
  ///
  /// In en, this message translates to:
  /// **'What you offer. Choose at least one.'**
  String get profileSpecialtiesHint;

  /// No description provided for @profileSpecialtiesRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one specialty.'**
  String get profileSpecialtiesRequired;

  /// No description provided for @roleApplySpecializationsProvider.
  ///
  /// In en, this message translates to:
  /// **'Specializations (choose at least one)'**
  String get roleApplySpecializationsProvider;

  /// No description provided for @roleApplySpecializationsOther.
  ///
  /// In en, this message translates to:
  /// **'Specializations (up to 3)'**
  String get roleApplySpecializationsOther;

  /// No description provided for @roleApplySuggestSpecialtyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest a category'**
  String get roleApplySuggestSpecialtyPrompt;

  /// No description provided for @roleApplySuggestSpecialtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get roleApplySuggestSpecialtyLabel;

  /// No description provided for @roleApplySuggestSpecialtySend.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get roleApplySuggestSpecialtySend;

  /// No description provided for @roleApplySuggestSpecialtySent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! \"{name}\" was sent for review. Pick from the list for now.'**
  String roleApplySuggestSpecialtySent(String name);

  /// No description provided for @roleApplySuggestSpecialtyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your suggestion. Try again.'**
  String get roleApplySuggestSpecialtyFailed;

  /// No description provided for @roleApplySuggestLead.
  ///
  /// In en, this message translates to:
  /// **'Don\'t see yours?'**
  String get roleApplySuggestLead;

  /// No description provided for @roleApplySuggestClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get roleApplySuggestClose;

  /// No description provided for @roleApplySuggestHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Drone photography'**
  String get roleApplySuggestHint;

  /// No description provided for @roleApplySuggestHelp.
  ///
  /// In en, this message translates to:
  /// **'Our team reviews it. It\'s not added to your picks.'**
  String get roleApplySuggestHelp;

  /// No description provided for @provApplyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Provider Foxer'**
  String get provApplyEyebrow;

  /// Above the switch between the Provider application and the Event Coordinator application, both reached from Provider Foxer.
  ///
  /// In en, this message translates to:
  /// **'What kind of work do you do?'**
  String get applyWorkKindQuestion;

  /// Switch tab: renting out gear, offering a service or performing (the Provider Foxer application).
  ///
  /// In en, this message translates to:
  /// **'Gear & services'**
  String get applyWorkKindGear;

  /// Switch tab: running an event's logistics on the day (the Event Coordinator application).
  ///
  /// In en, this message translates to:
  /// **'Event coordination'**
  String get applyWorkKindCoordination;

  /// No description provided for @provApplyIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Rent out gear or offer a service at events'**
  String get provApplyIntroTitle;

  /// No description provided for @provApplyIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you do. Citizens and Event Foxers find you by the categories you pick, so choose every one you really work in.'**
  String get provApplyIntroBody;

  /// No description provided for @provApplyStepBusiness.
  ///
  /// In en, this message translates to:
  /// **'Your business'**
  String get provApplyStepBusiness;

  /// No description provided for @provApplyStepBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Name, area, experience'**
  String get provApplyStepBusinessHint;

  /// No description provided for @provApplyStepCategories.
  ///
  /// In en, this message translates to:
  /// **'Your categories'**
  String get provApplyStepCategories;

  /// No description provided for @provApplyStepCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'What you offer, and your main one'**
  String get provApplyStepCategoriesHint;

  /// No description provided for @provApplyStepDetails.
  ///
  /// In en, this message translates to:
  /// **'About each category'**
  String get provApplyStepDetails;

  /// No description provided for @provApplyStepDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'A short line and photos of your work'**
  String get provApplyStepDetailsHint;

  /// No description provided for @provApplyStepDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get provApplyStepDocuments;

  /// No description provided for @provApplyStepDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'ID, clearance, tax ID, business permit, selfie'**
  String get provApplyStepDocumentsHint;

  /// No description provided for @provApplyDuration.
  ///
  /// In en, this message translates to:
  /// **'Takes about 10 minutes.'**
  String get provApplyDuration;

  /// No description provided for @provApplyStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get provApplyStart;

  /// No description provided for @provApplyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get provApplyClose;

  /// No description provided for @provApplyBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get provApplyBack;

  /// No description provided for @provApplyStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {total}'**
  String provApplyStepOf(int number, int total);

  /// No description provided for @provApplyBusinessNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile and listings. Your own name is fine.'**
  String get provApplyBusinessNameHelp;

  /// No description provided for @provApplyBasedIn.
  ///
  /// In en, this message translates to:
  /// **'Where you\'re based'**
  String get provApplyBasedIn;

  /// No description provided for @provApplyBasedInHint.
  ///
  /// In en, this message translates to:
  /// **'City, Province'**
  String get provApplyBasedInHint;

  /// No description provided for @provApplyLocateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your city. Try again, or type it.'**
  String get provApplyLocateFailed;

  /// No description provided for @provApplyTravel.
  ///
  /// In en, this message translates to:
  /// **'How far you\'ll travel for an event'**
  String get provApplyTravel;

  /// No description provided for @provApplyTravelCity.
  ///
  /// In en, this message translates to:
  /// **'My city only'**
  String get provApplyTravelCity;

  /// No description provided for @provApplyTravelProvince.
  ///
  /// In en, this message translates to:
  /// **'My province'**
  String get provApplyTravelProvince;

  /// No description provided for @provApplyTravelAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get provApplyTravelAnywhere;

  /// No description provided for @provApplyYears.
  ///
  /// In en, this message translates to:
  /// **'Years doing events'**
  String get provApplyYears;

  /// No description provided for @expWholeYears.
  ///
  /// In en, this message translates to:
  /// **'Enter whole years (0–{max})'**
  String expWholeYears(int max);

  /// No description provided for @expMaxYears.
  ///
  /// In en, this message translates to:
  /// **'Maximum is {max} years. More than that? Tick the box below.'**
  String expMaxYears(int max);

  /// No description provided for @expMaxYearsClaim.
  ///
  /// In en, this message translates to:
  /// **'Maximum is {max} years'**
  String expMaxYearsClaim(int max);

  /// No description provided for @expClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'I have more than {years} years of experience'**
  String expClaimTitle(int years);

  /// No description provided for @expClaimHint.
  ///
  /// In en, this message translates to:
  /// **'You can then enter up to {max} years, with a CV that proves them.'**
  String expClaimHint(int max);

  /// No description provided for @expClaimBracket.
  ///
  /// In en, this message translates to:
  /// **'{years} years counts as {bracket}. Experience over 30 is grouped: 30+, 35+, 40+, 45+, 50.'**
  String expClaimBracket(int years, String bracket);

  /// No description provided for @expClaimCvRules.
  ///
  /// In en, this message translates to:
  /// **'Your CV must be a PDF. It must list every role behind the years you\'re claiming, with dates, and at least 2 references (name, relationship, phone or email) who can confirm them. Our team will contact them before your application is approved.'**
  String get expClaimCvRules;

  /// No description provided for @expClaimCvLabel.
  ///
  /// In en, this message translates to:
  /// **'CV with references (PDF)'**
  String get expClaimCvLabel;

  /// No description provided for @expClaimTooFew.
  ///
  /// In en, this message translates to:
  /// **'Enter more than {years} years, or untick the box'**
  String expClaimTooFew(int years);

  /// No description provided for @expClaimCvPdf.
  ///
  /// In en, this message translates to:
  /// **'Upload your CV as a PDF'**
  String get expClaimCvPdf;

  /// No description provided for @expClaimReview.
  ///
  /// In en, this message translates to:
  /// **'{bracket} (CV attached)'**
  String expClaimReview(String bracket);

  /// No description provided for @provApplyLinks.
  ///
  /// In en, this message translates to:
  /// **'Links to your work (optional)'**
  String get provApplyLinks;

  /// No description provided for @provApplyLinksHelp.
  ///
  /// In en, this message translates to:
  /// **'Add any you have. Typing facebook.com/yourpage is enough.'**
  String get provApplyLinksHelp;

  /// No description provided for @provLinkFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get provLinkFacebook;

  /// No description provided for @provLinkInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get provLinkInstagram;

  /// No description provided for @provLinkTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get provLinkTiktok;

  /// No description provided for @provLinkYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get provLinkYoutube;

  /// No description provided for @provLinkWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get provLinkWebsite;

  /// No description provided for @provLinkFacebookHint.
  ///
  /// In en, this message translates to:
  /// **'facebook.com/yourpage'**
  String get provLinkFacebookHint;

  /// No description provided for @provLinkInstagramHint.
  ///
  /// In en, this message translates to:
  /// **'instagram.com/yourname'**
  String get provLinkInstagramHint;

  /// No description provided for @provLinkTiktokHint.
  ///
  /// In en, this message translates to:
  /// **'tiktok.com/@yourname'**
  String get provLinkTiktokHint;

  /// No description provided for @provLinkYoutubeHint.
  ///
  /// In en, this message translates to:
  /// **'youtube.com/@yourchannel'**
  String get provLinkYoutubeHint;

  /// No description provided for @provLinkWebsiteHint.
  ///
  /// In en, this message translates to:
  /// **'yourwebsite.com'**
  String get provLinkWebsiteHint;

  /// No description provided for @provLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a web address'**
  String get provLinkInvalid;

  /// No description provided for @provLinkWrongSite.
  ///
  /// In en, this message translates to:
  /// **'That link isn\'t on {site}'**
  String provLinkWrongSite(String site);

  /// No description provided for @provApplyNextCategories.
  ///
  /// In en, this message translates to:
  /// **'Next: categories'**
  String get provApplyNextCategories;

  /// No description provided for @provApplyCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you offer?'**
  String get provApplyCategoriesTitle;

  /// No description provided for @provApplyCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Under each main category, tap everything you do. Use the star to mark your main one.'**
  String get provApplyCategoriesBody;

  /// No description provided for @provApplyGroupEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Main category'**
  String get provApplyGroupEyebrow;

  /// No description provided for @provApplyGroupOther.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get provApplyGroupOther;

  /// No description provided for @provApplyGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to pick from} other{{count} to pick from}}'**
  String provApplyGroupCount(int count);

  /// No description provided for @provApplyGroupPicked.
  ///
  /// In en, this message translates to:
  /// **'{count} picked'**
  String provApplyGroupPicked(int count);

  /// No description provided for @provApplyGroupSemantics.
  ///
  /// In en, this message translates to:
  /// **'Main category {name}, {picked} picked'**
  String provApplyGroupSemantics(String name, int picked);

  /// No description provided for @provApplyMain.
  ///
  /// In en, this message translates to:
  /// **'MAIN'**
  String get provApplyMain;

  /// No description provided for @provApplyPicked.
  ///
  /// In en, this message translates to:
  /// **'Picked'**
  String get provApplyPicked;

  /// No description provided for @provApplyMakeMain.
  ///
  /// In en, this message translates to:
  /// **'Make {name} your main category'**
  String provApplyMakeMain(String name);

  /// No description provided for @provApplyIsMain.
  ///
  /// In en, this message translates to:
  /// **'{name} is your main category'**
  String provApplyIsMain(String name);

  /// No description provided for @provApplyNothingPicked.
  ///
  /// In en, this message translates to:
  /// **'Nothing picked yet'**
  String get provApplyNothingPicked;

  /// No description provided for @provApplyPickedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} picked · {main} is your main'**
  String provApplyPickedSummary(int count, String main);

  /// No description provided for @provApplyNextDetails.
  ///
  /// In en, this message translates to:
  /// **'Next: about each one'**
  String get provApplyNextDetails;

  /// No description provided for @provApplyPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get provApplyPickOne;

  /// No description provided for @provApplyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about each one'**
  String get provApplyDetailsTitle;

  /// No description provided for @provApplyDetailsBody.
  ///
  /// In en, this message translates to:
  /// **'A line and a few photos per category help us approve it.'**
  String get provApplyDetailsBody;

  /// No description provided for @provApplyWhatYouOffer.
  ///
  /// In en, this message translates to:
  /// **'What you offer'**
  String get provApplyWhatYouOffer;

  /// No description provided for @provApplyPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of your work'**
  String get provApplyPhotos;

  /// No description provided for @provApplyPhotosMax.
  ///
  /// In en, this message translates to:
  /// **'(up to {max})'**
  String provApplyPhotosMax(int max);

  /// No description provided for @provApplyAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get provApplyAddPhoto;

  /// No description provided for @provApplyRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get provApplyRemovePhoto;

  /// No description provided for @provApplyDetailDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Done · 1 photo} other{Done · {count} photos}}'**
  String provApplyDetailDone(num count);

  /// No description provided for @provApplyDetailTodo.
  ///
  /// In en, this message translates to:
  /// **'Add a line and at least 1 photo'**
  String get provApplyDetailTodo;

  /// No description provided for @provApplyNextDocuments.
  ///
  /// In en, this message translates to:
  /// **'Next: documents'**
  String get provApplyNextDocuments;

  /// No description provided for @provApplyDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get provApplyDocumentsTitle;

  /// No description provided for @provApplyDocumentsBody.
  ///
  /// In en, this message translates to:
  /// **'Only our review team sees these. Clear photos speed up approval.'**
  String get provApplyDocumentsBody;

  /// No description provided for @provApplyDocId.
  ///
  /// In en, this message translates to:
  /// **'Valid government ID'**
  String get provApplyDocId;

  /// No description provided for @provApplyDocNbi.
  ///
  /// In en, this message translates to:
  /// **'Police or background clearance'**
  String get provApplyDocNbi;

  /// No description provided for @provApplyDocTin.
  ///
  /// In en, this message translates to:
  /// **'Tax ID document'**
  String get provApplyDocTin;

  /// No description provided for @kycDocTaxNote.
  ///
  /// In en, this message translates to:
  /// **'A card, certificate or official letter is fine.'**
  String get kycDocTaxNote;

  /// No description provided for @provApplyDocBir.
  ///
  /// In en, this message translates to:
  /// **'Business registration or permit'**
  String get provApplyDocBir;

  /// No description provided for @provApplyDocSelfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie holding your ID'**
  String get provApplyDocSelfie;

  /// No description provided for @provApplyRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get provApplyRequired;

  /// No description provided for @provApplyUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get provApplyUpload;

  /// No description provided for @provApplyReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get provApplyReplace;

  /// No description provided for @provApplyTake.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get provApplyTake;

  /// No description provided for @provApplyForCategories.
  ///
  /// In en, this message translates to:
  /// **'For your categories'**
  String get provApplyForCategories;

  /// No description provided for @provApplyForCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Some categories ask for more, like a food safety permit for catering. We\'ll tell you if yours do.'**
  String get provApplyForCategoriesBody;

  /// No description provided for @provApplyDocsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document still to add} other{{count} documents still to add}}'**
  String provApplyDocsLeft(num count);

  /// No description provided for @provApplyReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review application'**
  String get provApplyReviewButton;

  /// No description provided for @provApplyReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get provApplyReview;

  /// No description provided for @provApplyCheckAndSend.
  ///
  /// In en, this message translates to:
  /// **'Check and send'**
  String get provApplyCheckAndSend;

  /// No description provided for @provApplyBusinessSection.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get provApplyBusinessSection;

  /// No description provided for @provApplyCategoriesSection.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get provApplyCategoriesSection;

  /// No description provided for @provApplyDocumentsSection.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get provApplyDocumentsSection;

  /// No description provided for @provApplyEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get provApplyEdit;

  /// No description provided for @provApplyYearsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String provApplyYearsCount(num count);

  /// No description provided for @provApplyEachDescribed.
  ///
  /// In en, this message translates to:
  /// **'Each with a description and photos.'**
  String get provApplyEachDescribed;

  /// No description provided for @provApplyAllDocs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document added} other{{count} documents added}}'**
  String provApplyAllDocs(int count);

  /// No description provided for @provApplyAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Provider Terms and confirm my details and documents are true.'**
  String get provApplyAgree;

  /// No description provided for @provApplyReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Our team checks your documents and categories before you go live.'**
  String get provApplyReviewNote;

  /// No description provided for @provApplySentTitle.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get provApplySentTitle;

  /// No description provided for @provApplySentBody.
  ///
  /// In en, this message translates to:
  /// **'We usually reply within 1 to 3 days. We\'ll notify you when it\'s checked.'**
  String get provApplySentBody;

  /// No description provided for @provApplySentStep1.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get provApplySentStep1;

  /// No description provided for @provApplySentToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String provApplySentToday(String time);

  /// No description provided for @provApplySentStep2.
  ///
  /// In en, this message translates to:
  /// **'We check your documents and each category'**
  String get provApplySentStep2;

  /// No description provided for @provApplyInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get provApplyInProgress;

  /// No description provided for @provApplySentStep3.
  ///
  /// In en, this message translates to:
  /// **'Approved categories go live'**
  String get provApplySentStep3;

  /// No description provided for @provApplySentStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'You show up in search, and can list items in them'**
  String get provApplySentStep3Hint;

  /// No description provided for @provApplyUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get provApplyUnderReview;

  /// No description provided for @provApplyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get provApplyDone;

  /// No description provided for @provApplyOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get provApplyOptional;

  /// No description provided for @roleWizStepAboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get roleWizStepAboutYou;

  /// No description provided for @roleWizAboutYouHint.
  ///
  /// In en, this message translates to:
  /// **'Your experience and where you work'**
  String get roleWizAboutYouHint;

  /// No description provided for @roleWizAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get roleWizAboutSection;

  /// No description provided for @roleWizDuration.
  ///
  /// In en, this message translates to:
  /// **'Takes about 5 minutes.'**
  String get roleWizDuration;

  /// No description provided for @roleWizVenueIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'List your venue for events'**
  String get roleWizVenueIntroTitle;

  /// No description provided for @roleWizVenueIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your business. Citizens and Event Foxers find your venues by the categories you pick.'**
  String get roleWizVenueIntroBody;

  /// No description provided for @roleWizVenueAboutHint.
  ///
  /// In en, this message translates to:
  /// **'Name, contact, address, tax ID'**
  String get roleWizVenueAboutHint;

  /// No description provided for @roleWizVenueCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'The kinds of venue you run, up to 3'**
  String get roleWizVenueCategoriesHint;

  /// No description provided for @roleWizVenueCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What kind of venues?'**
  String get roleWizVenueCategoriesTitle;

  /// No description provided for @roleWizEventIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Create and run events on FoxPassport'**
  String get roleWizEventIntroTitle;

  /// No description provided for @roleWizEventIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your experience. Citizens find your events by the categories you pick.'**
  String get roleWizEventIntroBody;

  /// No description provided for @roleWizEventCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'The events you run, up to 3'**
  String get roleWizEventCategoriesHint;

  /// No description provided for @roleWizEventCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What events do you run?'**
  String get roleWizEventCategoriesTitle;

  /// No description provided for @roleWizEventDocsHint.
  ///
  /// In en, this message translates to:
  /// **'ID, clearance, tax ID, business permit, selfie, portfolio'**
  String get roleWizEventDocsHint;

  /// No description provided for @roleWizCoordIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Run the logistics on event day'**
  String get roleWizCoordIntroTitle;

  /// No description provided for @roleWizCoordIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your experience. Hosts and Event Foxers bring you in to manage on-site operations.'**
  String get roleWizCoordIntroBody;

  /// Coordinator intro for someone who is not a Provider Foxer yet (api#527).
  ///
  /// In en, this message translates to:
  /// **'Event coordination is a Provider Foxer specialty. Apply as a Provider Foxer and pick Event coordinators; it asks for a police or background clearance.'**
  String get roleWizCoordNeedsProviderBody;

  /// No description provided for @roleWizCoordCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Events and venues you\'ve helped run, up to 3'**
  String get roleWizCoordCategoriesHint;

  /// No description provided for @roleWizCoordCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What have you helped run?'**
  String get roleWizCoordCategoriesTitle;

  /// No description provided for @roleWizCoordDocsHint.
  ///
  /// In en, this message translates to:
  /// **'ID, background clearance, selfie'**
  String get roleWizCoordDocsHint;

  /// No description provided for @roleWizCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max}.'**
  String roleWizCategoriesBody(int max);

  /// No description provided for @roleWizPickedOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} picked'**
  String roleWizPickedOf(int count, int max);

  /// No description provided for @roleWizYearsOptional.
  ///
  /// In en, this message translates to:
  /// **'Years doing events (optional)'**
  String get roleWizYearsOptional;

  /// No description provided for @roleWizPortfolioFile.
  ///
  /// In en, this message translates to:
  /// **'Portfolio or resume'**
  String get roleWizPortfolioFile;

  /// No description provided for @roleApplyIds.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get roleApplyIds;

  /// No description provided for @roleApplyIdsHint.
  ///
  /// In en, this message translates to:
  /// **'An admin checks these. They are kept private.'**
  String get roleApplyIdsHint;

  /// No description provided for @roleApplyNbiNumber.
  ///
  /// In en, this message translates to:
  /// **'Clearance number'**
  String get roleApplyNbiNumber;

  /// No description provided for @roleApplyTin.
  ///
  /// In en, this message translates to:
  /// **'Tax ID (optional)'**
  String get roleApplyTin;

  /// No description provided for @roleApplyDocId.
  ///
  /// In en, this message translates to:
  /// **'Primary valid ID'**
  String get roleApplyDocId;

  /// No description provided for @roleApplyDocNbi.
  ///
  /// In en, this message translates to:
  /// **'Police or background clearance'**
  String get roleApplyDocNbi;

  /// No description provided for @roleApplyDocTin.
  ///
  /// In en, this message translates to:
  /// **'Tax ID document'**
  String get roleApplyDocTin;

  /// No description provided for @roleApplyDocBir.
  ///
  /// In en, this message translates to:
  /// **'Business registration or permit'**
  String get roleApplyDocBir;

  /// No description provided for @roleApplyDocSelfie.
  ///
  /// In en, this message translates to:
  /// **'Verification selfie'**
  String get roleApplyDocSelfie;

  /// No description provided for @roleApplyDocClearance.
  ///
  /// In en, this message translates to:
  /// **'Police or background clearance'**
  String get roleApplyDocClearance;

  /// No description provided for @roleResubmitHeading.
  ///
  /// In en, this message translates to:
  /// **'Fix your application'**
  String get roleResubmitHeading;

  /// No description provided for @roleResubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix your {role} application'**
  String roleResubmitTitle(String role);

  /// No description provided for @roleResubmitIntro.
  ///
  /// In en, this message translates to:
  /// **'Only the documents below were flagged. Everything else you sent stays as it is.'**
  String get roleResubmitIntro;

  /// No description provided for @roleResubmitNote.
  ///
  /// In en, this message translates to:
  /// **'Reviewer note'**
  String get roleResubmitNote;

  /// No description provided for @roleResubmitSend.
  ///
  /// In en, this message translates to:
  /// **'Send documents'**
  String get roleResubmitSend;

  /// No description provided for @roleResubmitSent.
  ///
  /// In en, this message translates to:
  /// **'Documents sent. Your application is back in review.'**
  String get roleResubmitSent;

  /// No description provided for @roleResubmitNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix here'**
  String get roleResubmitNothing;

  /// No description provided for @roleResubmitNothingBody.
  ///
  /// In en, this message translates to:
  /// **'This application no longer needs changes, or could not be found.'**
  String get roleResubmitNothingBody;

  /// No description provided for @roleResubmitBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get roleResubmitBack;

  /// No description provided for @roleApplyChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get roleApplyChoose;

  /// No description provided for @roleApplyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get roleApplyChange;

  /// No description provided for @roleApplyRemoveDoc.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roleApplyRemoveDoc;

  /// No description provided for @roleApplyTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get roleApplyTakePhoto;

  /// No description provided for @roleApplyFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get roleApplyFromGallery;

  /// No description provided for @roleApplyCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in Settings, or choose a photo from the gallery.'**
  String get roleApplyCameraDenied;

  /// No description provided for @roleApplyCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No camera found on this device. Choose a photo from the gallery.'**
  String get roleApplyCameraUnavailable;

  /// No description provided for @roleApplyPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get that photo. Try again.'**
  String get roleApplyPhotoFailed;

  /// No description provided for @roleApplySubmit.
  ///
  /// In en, this message translates to:
  /// **'Send application'**
  String get roleApplySubmit;

  /// No description provided for @roleApplySent.
  ///
  /// In en, this message translates to:
  /// **'Application sent. We will let you know.'**
  String get roleApplySent;

  /// No description provided for @roleApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Try again.'**
  String get roleApplyFailed;

  /// No description provided for @roleApplyBio.
  ///
  /// In en, this message translates to:
  /// **'About you and your event experience'**
  String get roleApplyBio;

  /// No description provided for @roleApplyPortfolioFile.
  ///
  /// In en, this message translates to:
  /// **'Portfolio or resume (optional)'**
  String get roleApplyPortfolioFile;

  /// No description provided for @roleApplyPortfolioFormats.
  ///
  /// In en, this message translates to:
  /// **'PDF, DOC or DOCX, up to 15 MB'**
  String get roleApplyPortfolioFormats;

  /// No description provided for @roleApplyDocUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Use a PDF or Word document (.pdf, .doc, .docx).'**
  String get roleApplyDocUnsupported;

  /// No description provided for @roleApplyDocTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is over 15 MB. Choose a smaller one.'**
  String get roleApplyDocTooLarge;

  /// No description provided for @roleApplyDocFailed.
  ///
  /// In en, this message translates to:
  /// **'That file couldn\'t be opened. Try again.'**
  String get roleApplyDocFailed;

  /// No description provided for @roleApplyPortfolioLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Full web addresses, separated by commas'**
  String get roleApplyPortfolioLinksHint;

  /// No description provided for @roleApplyPortfolioLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'\"{link}\" isn\'t a full web address. Start it with https://'**
  String roleApplyPortfolioLinkInvalid(String link);

  /// No description provided for @roleApplyPortfolioTooMany.
  ///
  /// In en, this message translates to:
  /// **'Add at most {max} links.'**
  String roleApplyPortfolioTooMany(int max);

  /// No description provided for @roleSpecCorporate.
  ///
  /// In en, this message translates to:
  /// **'Corporate'**
  String get roleSpecCorporate;

  /// No description provided for @roleSpecBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get roleSpecBirthday;

  /// No description provided for @roleSpecWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get roleSpecWedding;

  /// No description provided for @roleSpecSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get roleSpecSocial;

  /// No description provided for @roleApplyVenueName.
  ///
  /// In en, this message translates to:
  /// **'Business or venue name'**
  String get roleApplyVenueName;

  /// No description provided for @roleApplyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get roleApplyContact;

  /// No description provided for @roleApplyAddress.
  ///
  /// In en, this message translates to:
  /// **'Complete address'**
  String get roleApplyAddress;

  /// No description provided for @roleApplyDescription.
  ///
  /// In en, this message translates to:
  /// **'About your venues (optional)'**
  String get roleApplyDescription;

  /// No description provided for @roleApplyTinRequired.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get roleApplyTinRequired;

  /// No description provided for @roleApplyCountryHelp.
  ///
  /// In en, this message translates to:
  /// **'Sets the format of your contact number and tax ID.'**
  String get roleApplyCountryHelp;

  /// No description provided for @roleApplyTaxId.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get roleApplyTaxId;

  /// Tax number field label with what that country calls it, e.g. Tax ID (TIN).
  ///
  /// In en, this message translates to:
  /// **'Tax ID ({name})'**
  String roleApplyTaxIdNamed(String name);

  /// No description provided for @roleApplyTaxIdExample.
  ///
  /// In en, this message translates to:
  /// **'For example {example}'**
  String roleApplyTaxIdExample(String example);

  /// No description provided for @roleApplyTaxIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a tax ID from this country. For example {example}'**
  String roleApplyTaxIdInvalid(String example);

  /// No description provided for @roleApplyTaxIdInvalidAny.
  ///
  /// In en, this message translates to:
  /// **'Use 4 to 20 letters or digits.'**
  String get roleApplyTaxIdInvalidAny;

  /// No description provided for @roleSpecIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get roleSpecIndoor;

  /// No description provided for @roleSpecOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get roleSpecOutdoor;

  /// No description provided for @roleSpecHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get roleSpecHotel;

  /// No description provided for @roleSpecBeachResort.
  ///
  /// In en, this message translates to:
  /// **'Beach resort'**
  String get roleSpecBeachResort;

  /// No description provided for @roleSpecGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get roleSpecGarden;

  /// No description provided for @roleSpecMix.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get roleSpecMix;

  /// No description provided for @roleSpecDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get roleSpecDesign;

  /// No description provided for @roleSpecCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get roleSpecCatering;

  /// No description provided for @roleSpecStaff.
  ///
  /// In en, this message translates to:
  /// **'Service staff'**
  String get roleSpecStaff;

  /// No description provided for @roleSpecPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get roleSpecPhotography;

  /// No description provided for @roleSpecVideography.
  ///
  /// In en, this message translates to:
  /// **'Videography'**
  String get roleSpecVideography;

  /// No description provided for @roleSpecDj.
  ///
  /// In en, this message translates to:
  /// **'DJ'**
  String get roleSpecDj;

  /// No description provided for @roleSpecLiveBand.
  ///
  /// In en, this message translates to:
  /// **'Live band'**
  String get roleSpecLiveBand;

  /// No description provided for @roleSpecMc.
  ///
  /// In en, this message translates to:
  /// **'MC'**
  String get roleSpecMc;

  /// No description provided for @roleSpecFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get roleSpecFurniture;

  /// No description provided for @roleSpecSound.
  ///
  /// In en, this message translates to:
  /// **'Sound system'**
  String get roleSpecSound;

  /// No description provided for @roleSpecDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get roleSpecDecorations;

  /// No description provided for @roleSpecOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get roleSpecOther;

  /// No description provided for @studioCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get studioCover;

  /// No description provided for @studioPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} photos'**
  String studioPhotoCount(int n, int max);

  /// No description provided for @studioStepMedia.
  ///
  /// In en, this message translates to:
  /// **'Photos & video'**
  String get studioStepMedia;

  /// No description provided for @studioStepOffer.
  ///
  /// In en, this message translates to:
  /// **'What you offer'**
  String get studioStepOffer;

  /// No description provided for @studioPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get studioPhotoRemove;

  /// No description provided for @studioVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get studioVideoTitle;

  /// No description provided for @studioVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. One clip up to 30 seconds, played at the top of your page. The cover stays a photo.'**
  String get studioVideoHint;

  /// No description provided for @studioAddVideo.
  ///
  /// In en, this message translates to:
  /// **'Add a video'**
  String get studioAddVideo;

  /// No description provided for @studioVideoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading your video. This can take a minute.'**
  String get studioVideoUploading;

  /// No description provided for @studioVideoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get studioVideoRemove;

  /// No description provided for @studioVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'The video didn\'t upload. Try again.'**
  String get studioVideoFailed;

  /// No description provided for @studioVideoFailedWhy.
  ///
  /// In en, this message translates to:
  /// **'The video didn\'t upload: {why}'**
  String studioVideoFailedWhy(String why);

  /// No description provided for @studioVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That video is over 100 MB. Pick a shorter one.'**
  String get studioVideoTooLarge;

  /// Review card line: how many people the event takes.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} guests'**
  String esGuestsLine(int count);

  /// No description provided for @listingDraftNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Add a name and a category to save a draft.'**
  String get listingDraftNeedsName;

  /// No description provided for @listingVideoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get listingVideoPlay;

  /// No description provided for @esCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get esCardDetails;

  /// No description provided for @esCardGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests and policy'**
  String get esCardGuests;

  /// No description provided for @esAddTalent.
  ///
  /// In en, this message translates to:
  /// **'Talent'**
  String get esAddTalent;

  /// No description provided for @esAddServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get esAddServices;

  /// No description provided for @esAddEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get esAddEquipment;

  /// No description provided for @esAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add to your package'**
  String get esAddHint;

  /// No description provided for @esYourPrice.
  ///
  /// In en, this message translates to:
  /// **'Price to sell at'**
  String get esYourPrice;

  /// No description provided for @esPackageItems.
  ///
  /// In en, this message translates to:
  /// **'What is included'**
  String get esPackageItems;

  /// No description provided for @spaceSwitched.
  ///
  /// In en, this message translates to:
  /// **'Now in the {space} space'**
  String spaceSwitched(String space);

  /// No description provided for @spaceGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get spaceGear;

  /// No description provided for @spaceGearHint.
  ///
  /// In en, this message translates to:
  /// **'Your gear and the requests for it'**
  String get spaceGearHint;

  /// No description provided for @spaceServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get spaceServices;

  /// No description provided for @spaceServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Your services and the requests for them'**
  String get spaceServicesHint;

  /// No description provided for @requestsIntroGear.
  ///
  /// In en, this message translates to:
  /// **'People adding your gear to their events. Confirm the ones you can supply.'**
  String get requestsIntroGear;

  /// No description provided for @inviteTabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get inviteTabBookings;

  /// No description provided for @inviteTabInvites.
  ///
  /// In en, this message translates to:
  /// **'Package invites'**
  String get inviteTabInvites;

  /// No description provided for @inviteTabCount.
  ///
  /// In en, this message translates to:
  /// **'{label} · {count}'**
  String inviteTabCount(String label, int count);

  /// No description provided for @invitesInPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages you\'re in'**
  String get invitesInPackages;

  /// No description provided for @invitePerEvent.
  ///
  /// In en, this message translates to:
  /// **'{price} per event'**
  String invitePerEvent(String price);

  /// No description provided for @inviteReview.
  ///
  /// In en, this message translates to:
  /// **'Review invite'**
  String get inviteReview;

  /// No description provided for @invitePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Package request'**
  String get invitePageTitle;

  /// No description provided for @inviteEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Join a package'**
  String get inviteEyebrow;

  /// No description provided for @inviteHeadline.
  ///
  /// In en, this message translates to:
  /// **'{host} wants your {item} in {package}'**
  String inviteHeadline(String host, String item, String package);

  /// No description provided for @inviteHeadlineNoHost.
  ///
  /// In en, this message translates to:
  /// **'You\'re invited to add {item} to {package}'**
  String inviteHeadlineNoHost(String item, String package);

  /// No description provided for @invitePackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get invitePackage;

  /// No description provided for @inviteArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get inviteArea;

  /// No description provided for @inviteDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inviteDate;

  /// No description provided for @inviteDateGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests choose'**
  String get inviteDateGuests;

  /// No description provided for @inviteOffered.
  ///
  /// In en, this message translates to:
  /// **'Offered per event'**
  String get inviteOffered;

  /// No description provided for @inviteTheirNote.
  ///
  /// In en, this message translates to:
  /// **'Their note'**
  String get inviteTheirNote;

  /// No description provided for @inviteAcceptHint.
  ///
  /// In en, this message translates to:
  /// **'Joining means you\'re booked when a guest books this package on a day you\'re free. Keep your busy days blocked.'**
  String get inviteAcceptHint;

  /// No description provided for @invitePlanGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get invitePlanGuests;

  /// No description provided for @invitePlanGuestsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {count}'**
  String invitePlanGuestsUpTo(int count);

  /// No description provided for @invitePlanNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get invitePlanNotSet;

  /// No description provided for @invitePlanCancellation.
  ///
  /// In en, this message translates to:
  /// **'Cancellation'**
  String get invitePlanCancellation;

  /// No description provided for @invitePlanNoPolicy.
  ///
  /// In en, this message translates to:
  /// **'No policy'**
  String get invitePlanNoPolicy;

  /// No description provided for @invitePlanAbout.
  ///
  /// In en, this message translates to:
  /// **'About the event'**
  String get invitePlanAbout;

  /// No description provided for @invitePlanAlsoIn.
  ///
  /// In en, this message translates to:
  /// **'Also in this package'**
  String get invitePlanAlsoIn;

  /// No description provided for @invitePlanOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Nothing else yet: yours is the first item.'**
  String get invitePlanOnlyYou;

  /// No description provided for @invitePlanLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The rest of the plan couldn\'t be loaded.'**
  String get invitePlanLoadFailed;

  /// No description provided for @invitePlanAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get invitePlanAgreed;

  /// No description provided for @invitePlanWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get invitePlanWaiting;

  /// No description provided for @invitePlanDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get invitePlanDeclined;

  /// No description provided for @invitePlanExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get invitePlanExpired;

  /// No description provided for @invitePlanOpen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get invitePlanOpen;

  /// No description provided for @invitePlanOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get invitePlanOptional;

  /// No description provided for @invitePlanKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get invitePlanKindVenue;

  /// No description provided for @invitePlanKindGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get invitePlanKindGear;

  /// No description provided for @invitePlanKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get invitePlanKindService;

  /// No description provided for @inviteDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get inviteDecline;

  /// No description provided for @inviteJoin.
  ///
  /// In en, this message translates to:
  /// **'Join package'**
  String get inviteJoin;

  /// No description provided for @inviteJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {package}.'**
  String inviteJoined(String package);

  /// No description provided for @inviteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invite declined.'**
  String get inviteDeclined;

  /// No description provided for @inviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your answer. Try again.'**
  String get inviteFailed;

  /// No description provided for @inviteDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Why not join this package?'**
  String get inviteDeclineTitle;

  /// No description provided for @inviteDeclineNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional, required for Other)'**
  String get inviteDeclineNoteLabel;

  /// No description provided for @inviteDeclineNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a note for Other.'**
  String get inviteDeclineNoteRequired;

  /// No description provided for @inviteDeclineSeen.
  ///
  /// In en, this message translates to:
  /// **'The Event Foxer sees your reason.'**
  String get inviteDeclineSeen;

  /// No description provided for @inviteDeclineSend.
  ///
  /// In en, this message translates to:
  /// **'Decline request'**
  String get inviteDeclineSend;

  /// No description provided for @inviteBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get inviteBack;

  /// No description provided for @inviteReasonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on that day'**
  String get inviteReasonUnavailable;

  /// No description provided for @inviteReasonPrice.
  ///
  /// In en, this message translates to:
  /// **'Price too low'**
  String get inviteReasonPrice;

  /// No description provided for @inviteReasonKind.
  ///
  /// In en, this message translates to:
  /// **'I don\'t do this kind of event'**
  String get inviteReasonKind;

  /// No description provided for @inviteReasonFar.
  ///
  /// In en, this message translates to:
  /// **'Too far from where I work'**
  String get inviteReasonFar;

  /// No description provided for @inviteReasonCapacity.
  ///
  /// In en, this message translates to:
  /// **'I can\'t take on more packages'**
  String get inviteReasonCapacity;

  /// No description provided for @inviteReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get inviteReasonOther;

  /// No description provided for @requestsEmptyGear.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. When someone adds your gear to their event, it shows up here.'**
  String get requestsEmptyGear;

  /// No description provided for @requestsIntroServices.
  ///
  /// In en, this message translates to:
  /// **'People adding your services to their events. Confirm the ones you can do.'**
  String get requestsIntroServices;

  /// No description provided for @requestsEmptyServices.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. When someone adds your service to their event, it shows up here.'**
  String get requestsEmptyServices;

  /// No description provided for @providerGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get providerGear;

  /// No description provided for @providerServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get providerServices;

  /// No description provided for @providerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your listings'**
  String get providerSearchHint;

  /// No description provided for @providerEmptyGear.
  ///
  /// In en, this message translates to:
  /// **'You have no gear listed yet.'**
  String get providerEmptyGear;

  /// No description provided for @providerEmptyServices.
  ///
  /// In en, this message translates to:
  /// **'You have no services listed yet.'**
  String get providerEmptyServices;

  /// No description provided for @providerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get providerAdd;

  /// No description provided for @providerListingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get providerListingEdit;

  /// No description provided for @providerSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} is available'**
  String providerSwitchLabel(String name);

  /// No description provided for @providerPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off {name}?'**
  String providerPauseTitle(String name);

  /// No description provided for @providerPauseBody.
  ///
  /// In en, this message translates to:
  /// **'Event Foxers who use it in a package are told it is no longer available. You can turn it back on any time.'**
  String get providerPauseBody;

  /// No description provided for @providerPauseKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it on'**
  String get providerPauseKeep;

  /// No description provided for @providerPauseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get providerPauseConfirm;

  /// No description provided for @providerNeedsText.
  ///
  /// In en, this message translates to:
  /// **'Event Foxers and Citizens want what you supply. Answer in time or the request expires.'**
  String get providerNeedsText;

  /// No description provided for @providerReviewRequests.
  ///
  /// In en, this message translates to:
  /// **'Review requests'**
  String get providerReviewRequests;

  /// No description provided for @providerOpenPackagesRow.
  ///
  /// In en, this message translates to:
  /// **'Open packages: apply with a listing you already have'**
  String get providerOpenPackagesRow;

  /// No description provided for @studioStepPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get studioStepPrice;

  /// No description provided for @providerSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change that. Check your connection and try again.'**
  String get providerSwitchFailed;

  /// No description provided for @listingTitleNewService.
  ///
  /// In en, this message translates to:
  /// **'Add a service'**
  String get listingTitleNewService;

  /// No description provided for @listingTitleNewGear.
  ///
  /// In en, this message translates to:
  /// **'Add gear'**
  String get listingTitleNewGear;

  /// No description provided for @listingTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get listingTitleEdit;

  /// No description provided for @listingLiveNote.
  ///
  /// In en, this message translates to:
  /// **'This listing is live. Your changes show to guests as soon as you save.'**
  String get listingLiveNote;

  /// No description provided for @listingCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get listingCategory;

  /// No description provided for @listingName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get listingName;

  /// No description provided for @listingDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get listingDescription;

  /// No description provided for @listingTravel.
  ///
  /// In en, this message translates to:
  /// **'I will travel to the event'**
  String get listingTravel;

  /// No description provided for @listingPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get listingPriceTitle;

  /// No description provided for @listingPrice.
  ///
  /// In en, this message translates to:
  /// **'Price ({currency})'**
  String listingPrice(String currency);

  /// No description provided for @listingBilling.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get listingBilling;

  /// No description provided for @listingQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many do you have?'**
  String get listingQuantity;

  /// No description provided for @listingQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'We stop bookings when they are all out.'**
  String get listingQuantityHint;

  /// No description provided for @listingQuantityLess.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get listingQuantityLess;

  /// No description provided for @listingQuantityMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get listingQuantityMore;

  /// No description provided for @listingCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get listingCondition;

  /// No description provided for @listingWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get listingWhere;

  /// No description provided for @listingWhereGearHint.
  ///
  /// In en, this message translates to:
  /// **'Optional for gear. It helps people nearby find it.'**
  String get listingWhereGearHint;

  /// No description provided for @listingMissingPlace.
  ///
  /// In en, this message translates to:
  /// **'Town and country'**
  String get listingMissingPlace;

  /// No description provided for @listingPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get listingPreview;

  /// No description provided for @listingPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview, not yet published. This is how guests will see your listing.'**
  String get listingPreviewBanner;

  /// No description provided for @listingPreviewUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled listing'**
  String get listingPreviewUntitled;

  /// No description provided for @listingPreviewAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get listingPreviewAbout;

  /// No description provided for @listingPreviewNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get listingPreviewNoDescription;

  /// No description provided for @listingPreviewNoPlace.
  ///
  /// In en, this message translates to:
  /// **'No place yet.'**
  String get listingPreviewNoPlace;

  /// No description provided for @listingPreviewTravels.
  ///
  /// In en, this message translates to:
  /// **'Willing to travel to the event'**
  String get listingPreviewTravels;

  /// No description provided for @listingPreviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String listingPreviewAvailable(int count);

  /// No description provided for @listingPreviewPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get listingPreviewPhotos;

  /// No description provided for @listingPreviewBookOff.
  ///
  /// In en, this message translates to:
  /// **'Guests book here once your listing is published.'**
  String get listingPreviewBookOff;

  /// No description provided for @listingCatDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get listingCatDesign;

  /// No description provided for @listingCatCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get listingCatCatering;

  /// No description provided for @listingCatStaff.
  ///
  /// In en, this message translates to:
  /// **'Service staff'**
  String get listingCatStaff;

  /// No description provided for @listingCatPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get listingCatPhotography;

  /// No description provided for @listingCatVideography.
  ///
  /// In en, this message translates to:
  /// **'Videography'**
  String get listingCatVideography;

  /// No description provided for @listingCatDj.
  ///
  /// In en, this message translates to:
  /// **'DJ'**
  String get listingCatDj;

  /// No description provided for @listingCatLiveBand.
  ///
  /// In en, this message translates to:
  /// **'Live band'**
  String get listingCatLiveBand;

  /// No description provided for @listingCatMc.
  ///
  /// In en, this message translates to:
  /// **'MC'**
  String get listingCatMc;

  /// No description provided for @listingCatFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get listingCatFurniture;

  /// No description provided for @listingCatSound.
  ///
  /// In en, this message translates to:
  /// **'Sound system'**
  String get listingCatSound;

  /// No description provided for @listingCatDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get listingCatDecorations;

  /// No description provided for @listingCatEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get listingCatEquipment;

  /// No description provided for @listingCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get listingCatOther;

  /// No description provided for @listingRateHourly.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get listingRateHourly;

  /// No description provided for @listingRateDaily.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get listingRateDaily;

  /// No description provided for @listingRateWeekly.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get listingRateWeekly;

  /// No description provided for @listingRateMonthly.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get listingRateMonthly;

  /// No description provided for @listingRateYearly.
  ///
  /// In en, this message translates to:
  /// **'Per year'**
  String get listingRateYearly;

  /// No description provided for @listingRateOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get listingRateOneTime;

  /// Gear charged one price for the booking, whatever the quantity (api#859).
  ///
  /// In en, this message translates to:
  /// **'Flat rate'**
  String get listingRateFlat;

  /// No description provided for @listingConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get listingConditionNew;

  /// No description provided for @listingConditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get listingConditionGood;

  /// No description provided for @listingConditionFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get listingConditionFair;

  /// No description provided for @listingConditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get listingConditionRefurbished;

  /// No description provided for @providerListingView.
  ///
  /// In en, this message translates to:
  /// **'View public page'**
  String get providerListingView;

  /// No description provided for @providerStatLive.
  ///
  /// In en, this message translates to:
  /// **'Listings live'**
  String get providerStatLive;

  /// No description provided for @providerStatJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs, next 30 days'**
  String get providerStatJobs;

  /// No description provided for @providerComingUp.
  ///
  /// In en, this message translates to:
  /// **'Confirmed and coming up'**
  String get providerComingUp;

  /// No description provided for @providerNothingComing.
  ///
  /// In en, this message translates to:
  /// **'Nothing confirmed yet.'**
  String get providerNothingComing;

  /// No description provided for @providerRequestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request needs your reply} other{{count} requests need your reply}}'**
  String providerRequestsWaiting(int count);

  /// No description provided for @openByIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'That page is not available any more.'**
  String get openByIdNotFound;

  /// No description provided for @openByIdToSearch.
  ///
  /// In en, this message translates to:
  /// **'Go to Search'**
  String get openByIdToSearch;

  /// No description provided for @ticketsOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing the tickets saved {when}.'**
  String ticketsOfflineNote(String when);

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tourDone;

  /// No description provided for @tourTake.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get tourTake;

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Foxer'**
  String get tourWelcomeTitle;

  /// No description provided for @tourWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A quick look at what is in your space. It takes under a minute.'**
  String get tourWelcomeBody;

  /// No description provided for @tourFirstStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get tourFirstStepsTitle;

  /// No description provided for @tourFirstStepsBody.
  ///
  /// In en, this message translates to:
  /// **'Your first steps. Each one ticks itself off, and the list goes away once you have a live listing or a booking.'**
  String get tourFirstStepsBody;

  /// No description provided for @tourVenuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your venues'**
  String get tourVenuesTitle;

  /// No description provided for @tourVenuesBody.
  ///
  /// In en, this message translates to:
  /// **'Add venues with photos and prices. A venue goes live once it has been reviewed.'**
  String get tourVenuesBody;

  /// No description provided for @tourEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your events'**
  String get tourEventsTitle;

  /// No description provided for @tourEventsBody.
  ///
  /// In en, this message translates to:
  /// **'Build an event, then publish it. Open a card to edit it or see where it stands.'**
  String get tourEventsBody;

  /// No description provided for @tourGearTitle.
  ///
  /// In en, this message translates to:
  /// **'Your gear'**
  String get tourGearTitle;

  /// No description provided for @tourGearBody.
  ///
  /// In en, this message translates to:
  /// **'List the gear you rent out, with a daily rate and how many you have.'**
  String get tourGearBody;

  /// No description provided for @tourListingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your listings'**
  String get tourListingsTitle;

  /// No description provided for @tourListingsBody.
  ///
  /// In en, this message translates to:
  /// **'List what you offer, with packages and prices.'**
  String get tourListingsBody;

  /// No description provided for @tourCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tourCalendarTitle;

  /// No description provided for @tourCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'Your bookings by date, so you can spot clashes and close the days you are not free.'**
  String get tourCalendarBody;

  /// No description provided for @tourEarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get tourEarningsTitle;

  /// No description provided for @tourEarningsBody.
  ///
  /// In en, this message translates to:
  /// **'What you have been paid and what is on its way. Connect your payout account here.'**
  String get tourEarningsBody;

  /// No description provided for @tourMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tourMoreTitle;

  /// No description provided for @tourMoreBody.
  ///
  /// In en, this message translates to:
  /// **'Requests, messages, your team, check in and the rest.'**
  String get tourMoreBody;

  /// No description provided for @tourCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get tourCheckInTitle;

  /// No description provided for @tourCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'Scan a guest QR code at the door.'**
  String get tourCheckInBody;

  /// No description provided for @tourMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get tourMessagesTitle;

  /// No description provided for @tourMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Talk with your guests and partners.'**
  String get tourMessagesBody;

  /// No description provided for @tourStepOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String tourStepOf(int n, int total);

  /// No description provided for @tourCitizenHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find what\'s on'**
  String get tourCitizenHomeTitle;

  /// No description provided for @tourCitizenHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Search events, venues and Foxers, and see your next booking.'**
  String get tourCitizenHomeBody;

  /// No description provided for @tourCitizenRepublicTitle.
  ///
  /// In en, this message translates to:
  /// **'Join the conversation'**
  String get tourCitizenRepublicTitle;

  /// No description provided for @tourCitizenRepublicBody.
  ///
  /// In en, this message translates to:
  /// **'Read and post what\'s happening.'**
  String get tourCitizenRepublicBody;

  /// No description provided for @tourCitizenBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your tickets live here'**
  String get tourCitizenBookingsTitle;

  /// No description provided for @tourCitizenBookingsBody.
  ///
  /// In en, this message translates to:
  /// **'Tickets, requests and your calendar, with a badge when something needs you.'**
  String get tourCitizenBookingsBody;

  /// No description provided for @tourCitizenMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to Foxers'**
  String get tourCitizenMessagesTitle;

  /// No description provided for @tourCitizenMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a venue or a Foxer a question before you book.'**
  String get tourCitizenMessagesBody;

  /// No description provided for @tourCitizenPassportTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get tourCitizenPassportTitle;

  /// No description provided for @tourCitizenPassportBody.
  ///
  /// In en, this message translates to:
  /// **'Your stamps and badges. Attend an event to earn your first stamp.'**
  String get tourCitizenPassportBody;

  /// No description provided for @settingsTakeTour.
  ///
  /// In en, this message translates to:
  /// **'Take the app tour again'**
  String get settingsTakeTour;

  /// No description provided for @earningsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total earnings'**
  String get earningsTotal;

  /// No description provided for @earningsChartLater.
  ///
  /// In en, this message translates to:
  /// **'Your earnings will chart here after your first payouts'**
  String get earningsChartLater;

  /// No description provided for @overviewMyVenues.
  ///
  /// In en, this message translates to:
  /// **'My venues'**
  String get overviewMyVenues;

  /// No description provided for @venueViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get venueViewAll;

  /// No description provided for @firstStepsNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String firstStepsNext(String step);

  /// No description provided for @earningsPendingAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} pending'**
  String earningsPendingAmount(String amount);

  /// No description provided for @earningsChange.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs last month'**
  String earningsChange(int percent);

  /// No description provided for @earningsLastWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last {weeks} weeks'**
  String earningsLastWeeks(int weeks);

  /// No description provided for @eventKpiLive.
  ///
  /// In en, this message translates to:
  /// **'Events live'**
  String get eventKpiLive;

  /// No description provided for @overviewMyEvents.
  ///
  /// In en, this message translates to:
  /// **'My events'**
  String get overviewMyEvents;

  /// No description provided for @overviewYourPackages.
  ///
  /// In en, this message translates to:
  /// **'Your packages'**
  String get overviewYourPackages;

  /// No description provided for @eventNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 supplier needs a swap} other{{count} suppliers need a swap}}'**
  String eventNeedsTitle(int count);

  /// No description provided for @eventNeedsFix.
  ///
  /// In en, this message translates to:
  /// **'Fix the package'**
  String get eventNeedsFix;

  /// No description provided for @pkgSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get pkgSwap;

  /// No description provided for @pkgLockedSwap.
  ///
  /// In en, this message translates to:
  /// **'Locked: {name} said no. Swap them first.'**
  String pkgLockedSwap(String name);

  /// No description provided for @pkgLockedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Locked: waiting for {name} to answer.'**
  String pkgLockedWaiting(String name);

  /// No description provided for @spaceOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get spaceOrganizer;

  /// No description provided for @spaceOrganizerHint.
  ///
  /// In en, this message translates to:
  /// **'The venues and events you help run'**
  String get spaceOrganizerHint;

  /// No description provided for @organizerInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get organizerInvitations;

  /// No description provided for @organizerRoleOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get organizerRoleOrganizer;

  /// No description provided for @organizerRoleHelper.
  ///
  /// In en, this message translates to:
  /// **'Check-in helper'**
  String get organizerRoleHelper;

  /// No description provided for @organizerNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get organizerNextUp;

  /// No description provided for @organizerYouOrganize.
  ///
  /// In en, this message translates to:
  /// **'You organize'**
  String get organizerYouOrganize;

  /// No description provided for @organizerOrganizing.
  ///
  /// In en, this message translates to:
  /// **'Organizing'**
  String get organizerOrganizing;

  /// No description provided for @organizerNothingNext.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up yet.'**
  String get organizerNothingNext;

  /// No description provided for @organizerNoTeams.
  ///
  /// In en, this message translates to:
  /// **'The teams you join show up here once you accept an invitation.'**
  String get organizerNoTeams;

  /// No description provided for @organizerNoInvitations.
  ///
  /// In en, this message translates to:
  /// **'No invitations right now.'**
  String get organizerNoInvitations;

  /// No description provided for @organizerAnswerFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your answer. Try again.'**
  String get organizerAnswerFailed;

  /// No description provided for @organizerInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String organizerInvitedBy(String name);

  /// No description provided for @providerAddGear.
  ///
  /// In en, this message translates to:
  /// **'Add gear'**
  String get providerAddGear;

  /// No description provided for @providerAddService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get providerAddService;

  /// No description provided for @overviewMyGear.
  ///
  /// In en, this message translates to:
  /// **'My gear'**
  String get overviewMyGear;

  /// No description provided for @overviewMyServices.
  ///
  /// In en, this message translates to:
  /// **'My services'**
  String get overviewMyServices;

  /// No description provided for @tourActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shortcuts'**
  String get tourActionsTitle;

  /// No description provided for @tourActionsBody.
  ///
  /// In en, this message translates to:
  /// **'Add something new from here. Your calendar is in the bar below.'**
  String get tourActionsBody;

  /// No description provided for @tourNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get tourNeedsTitle;

  /// No description provided for @tourNeedsBody.
  ///
  /// In en, this message translates to:
  /// **'Requests and invitations waiting for your answer come first, so nothing is missed.'**
  String get tourNeedsBody;

  /// No description provided for @tourEarningsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Your earnings'**
  String get tourEarningsCardTitle;

  /// No description provided for @tourEarningsCardBody.
  ///
  /// In en, this message translates to:
  /// **'What you have been paid, how it changed since last month, and the last eight weeks.'**
  String get tourEarningsCardBody;

  /// No description provided for @settingsHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How Tokens work'**
  String get settingsHowItWorks;

  /// No description provided for @howItWorksTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorksTitle;

  /// No description provided for @howItWorksIntro.
  ///
  /// In en, this message translates to:
  /// **'Tokens are what you earn for using FoxPassport. Here is how they work.'**
  String get howItWorksIntro;

  /// No description provided for @howItWorksCoinsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tokens are your wallet'**
  String get howItWorksCoinsTitle;

  /// No description provided for @howItWorksCoinsBody.
  ///
  /// In en, this message translates to:
  /// **'You earn them from the events you attend and the reviews you leave. Spend them on booking discounts: 5 Tokens is ₱1 off. Tokens are never cash, and they never expire.'**
  String get howItWorksCoinsBody;

  /// No description provided for @howItWorksEarnTitle.
  ///
  /// In en, this message translates to:
  /// **'How to earn'**
  String get howItWorksEarnTitle;

  /// No description provided for @howItWorksEarnBody.
  ///
  /// In en, this message translates to:
  /// **'Attend an event and the host checks you in. Leave a review for a booking you attended, and share it as a post.'**
  String get howItWorksEarnBody;

  /// No description provided for @howItWorksSpendTitle.
  ///
  /// In en, this message translates to:
  /// **'How to spend'**
  String get howItWorksSpendTitle;

  /// No description provided for @howItWorksSpendBody.
  ///
  /// In en, this message translates to:
  /// **'Open Rewards from your Wallet and redeem a voucher. Each reward says what size of booking it works on, and a voucher belongs to your account only.'**
  String get howItWorksSpendBody;

  /// No description provided for @rewardsWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get rewardsWalletTitle;

  /// No description provided for @rewardsOpenWallet.
  ///
  /// In en, this message translates to:
  /// **'Open your Wallet'**
  String get rewardsOpenWallet;

  /// No description provided for @rewardsCoins.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get rewardsCoins;

  /// No description provided for @rewardsBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get rewardsBalanceLabel;

  /// No description provided for @rewardsPending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String rewardsPending(String count);

  /// No description provided for @rewardsPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Pending Tokens can be spent once the booking is safe from a refund.'**
  String get rewardsPendingHint;

  /// No description provided for @rewardsRedeemRewards.
  ///
  /// In en, this message translates to:
  /// **'Redeem rewards'**
  String get rewardsRedeemRewards;

  /// No description provided for @rewardsTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up Tokens'**
  String get rewardsTopUp;

  /// No description provided for @rewardsTopUpShort.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get rewardsTopUpShort;

  /// No description provided for @rewardsBalanceSplit.
  ///
  /// In en, this message translates to:
  /// **'{bought} bought, for voice messages · {earned} earned, for rewards'**
  String rewardsBalanceSplit(String bought, String earned);

  /// No description provided for @rewardsEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Earned, for rewards'**
  String get rewardsEarnedLabel;

  /// No description provided for @rewardsBoughtOn.
  ///
  /// In en, this message translates to:
  /// **'Bought Tokens · {date}'**
  String rewardsBoughtOn(String date);

  /// No description provided for @rewardsBoughtTopUp.
  ///
  /// In en, this message translates to:
  /// **'Topped up Tokens'**
  String get rewardsBoughtTopUp;

  /// No description provided for @rewardsVoiceMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 voice message} other{{count} voice messages}}'**
  String rewardsVoiceMessages(int count);

  /// No description provided for @rewardsVoiceRequest.
  ///
  /// In en, this message translates to:
  /// **'Voice request'**
  String get rewardsVoiceRequest;

  /// No description provided for @rewardsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get rewardsHistory;

  /// No description provided for @rewardsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Tokens yet'**
  String get rewardsEmptyTitle;

  /// No description provided for @rewardsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Attend an event or book one and your Tokens show up here. You can spend them on discounts.'**
  String get rewardsEmptyBody;

  /// No description provided for @rewardsFindEvent.
  ///
  /// In en, this message translates to:
  /// **'Find an event'**
  String get rewardsFindEvent;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsNextReward.
  ///
  /// In en, this message translates to:
  /// **'Next reward'**
  String get rewardsNextReward;

  /// No description provided for @rewardsNextTo.
  ///
  /// In en, this message translates to:
  /// **'{more} to {track}'**
  String rewardsNextTo(String more, String track);

  /// No description provided for @rewardsLeaderboardSub.
  ///
  /// In en, this message translates to:
  /// **'See who leads this month'**
  String get rewardsLeaderboardSub;

  /// No description provided for @rewardsMilestonesSub.
  ///
  /// In en, this message translates to:
  /// **'{reached} of {total} reached'**
  String rewardsMilestonesSub(int reached, int total);

  /// No description provided for @rewardsChallengesSub.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String rewardsChallengesSub(int count);

  /// No description provided for @rewardsAchievementsSub.
  ///
  /// In en, this message translates to:
  /// **'{earned} earned · {locked} locked'**
  String rewardsAchievementsSub(int earned, int locked);

  /// No description provided for @rewardsActiveChallenges.
  ///
  /// In en, this message translates to:
  /// **'Active challenges'**
  String get rewardsActiveChallenges;

  /// No description provided for @rewardsChallengeTokens.
  ///
  /// In en, this message translates to:
  /// **'+{tokens}'**
  String rewardsChallengeTokens(int tokens);

  /// No description provided for @rewardsBalanceTokens.
  ///
  /// In en, this message translates to:
  /// **'{balance} Tokens'**
  String rewardsBalanceTokens(String balance);

  /// No description provided for @rewardsOpenWalletShort.
  ///
  /// In en, this message translates to:
  /// **'Open wallet'**
  String get rewardsOpenWalletShort;

  /// No description provided for @rewardsSpendTitle.
  ///
  /// In en, this message translates to:
  /// **'Spend your Tokens'**
  String get rewardsSpendTitle;

  /// No description provided for @rewardsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rewardsFilterAll;

  /// No description provided for @rewardsFilterDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get rewardsFilterDiscounts;

  /// No description provided for @rewardsFilterPerks.
  ///
  /// In en, this message translates to:
  /// **'Perks'**
  String get rewardsFilterPerks;

  /// No description provided for @rewardsNoneHere.
  ///
  /// In en, this message translates to:
  /// **'No rewards here yet'**
  String get rewardsNoneHere;

  /// No description provided for @rewardsRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get rewardsRedeem;

  /// No description provided for @rewardsToGo.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens to go'**
  String rewardsToGo(String count);

  /// No description provided for @rewardsOffPhp.
  ///
  /// In en, this message translates to:
  /// **'₱{amount} off'**
  String rewardsOffPhp(String amount);

  /// No description provided for @rewardsOffPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String rewardsOffPercent(String percent);

  /// No description provided for @rewardsRedeemSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem reward'**
  String get rewardsRedeemSheetTitle;

  /// No description provided for @rewardsYourBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get rewardsYourBalance;

  /// No description provided for @rewardsThisReward.
  ///
  /// In en, this message translates to:
  /// **'This reward'**
  String get rewardsThisReward;

  /// No description provided for @rewardsAfterRedeeming.
  ///
  /// In en, this message translates to:
  /// **'After redeeming'**
  String get rewardsAfterRedeeming;

  /// No description provided for @rewardsRedeemFor.
  ///
  /// In en, this message translates to:
  /// **'Redeem for {cost} Tokens'**
  String rewardsRedeemFor(String cost);

  /// No description provided for @rewardsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get rewardsCancel;

  /// No description provided for @rewardsRedeemFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t redeem that right now.'**
  String get rewardsRedeemFailed;

  /// No description provided for @rewardsVoucherReady.
  ///
  /// In en, this message translates to:
  /// **'Your voucher is ready'**
  String get rewardsVoucherReady;

  /// No description provided for @rewardsVoucherHint.
  ///
  /// In en, this message translates to:
  /// **'Use it when you pay for a booking. It belongs to your account only.'**
  String get rewardsVoucherHint;

  /// No description provided for @rewardsVoucherCode.
  ///
  /// In en, this message translates to:
  /// **'Voucher code'**
  String get rewardsVoucherCode;

  /// No description provided for @rewardsCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get rewardsCopyCode;

  /// No description provided for @rewardsCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get rewardsCodeCopied;

  /// No description provided for @rewardsValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String rewardsValidUntil(String date);

  /// No description provided for @rewardsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rewardsDone;

  /// No description provided for @perksMine.
  ///
  /// In en, this message translates to:
  /// **'My perks'**
  String get perksMine;

  /// No description provided for @perksMineReady.
  ///
  /// In en, this message translates to:
  /// **'My perks · {count} ready'**
  String perksMineReady(int count);

  /// No description provided for @perksOffered.
  ///
  /// In en, this message translates to:
  /// **'Offered perks'**
  String get perksOffered;

  /// No description provided for @perksOfferedByVenue.
  ///
  /// In en, this message translates to:
  /// **'Offered by venue'**
  String get perksOfferedByVenue;

  /// No description provided for @perksOfferedByHost.
  ///
  /// In en, this message translates to:
  /// **'Offered by host'**
  String get perksOfferedByHost;

  /// No description provided for @perksLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String perksLeft(int count);

  /// No description provided for @perksView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get perksView;

  /// No description provided for @perksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No perks yet. Venues and event hosts add them here.'**
  String get perksEmpty;

  /// No description provided for @perksHeldNote.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens held until your first paid booking'**
  String perksHeldNote(String count);

  /// No description provided for @perkUseItOn.
  ///
  /// In en, this message translates to:
  /// **'Use it on'**
  String get perkUseItOn;

  /// No description provided for @perkChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get perkChange;

  /// No description provided for @perkHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get perkHowItWorks;

  /// No description provided for @perkStep1.
  ///
  /// In en, this message translates to:
  /// **'Confirm, and your code appears.'**
  String get perkStep1;

  /// No description provided for @perkStep2.
  ///
  /// In en, this message translates to:
  /// **'Show it to staff when you arrive.'**
  String get perkStep2;

  /// No description provided for @perkStep3.
  ///
  /// In en, this message translates to:
  /// **'Staff scan it and the perk is yours.'**
  String get perkStep3;

  /// No description provided for @perkRule.
  ///
  /// In en, this message translates to:
  /// **'Only works for the booking you pick. If you cancel that booking or it goes unused, your Tokens come back.'**
  String get perkRule;

  /// No description provided for @perkYouHave.
  ///
  /// In en, this message translates to:
  /// **'You have {count}'**
  String perkYouHave(String count);

  /// No description provided for @perkRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get perkRedeem;

  /// No description provided for @perkPickBooking.
  ///
  /// In en, this message translates to:
  /// **'Pick a booking'**
  String get perkPickBooking;

  /// No description provided for @perkNoBooking.
  ///
  /// In en, this message translates to:
  /// **'No booking this perk works for yet. Book it first, then come back to use this perk.'**
  String get perkNoBooking;

  /// No description provided for @perkUseTokens.
  ///
  /// In en, this message translates to:
  /// **'Use {count} Tokens?'**
  String perkUseTokens(String count);

  /// No description provided for @perkUseTokensBody.
  ///
  /// In en, this message translates to:
  /// **'You get a code for {title}, for the booking below.'**
  String perkUseTokensBody(String title);

  /// No description provided for @perkBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get perkBookingLabel;

  /// No description provided for @perkCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get perkCostLabel;

  /// No description provided for @perkLeftAfter.
  ///
  /// In en, this message translates to:
  /// **'Left after'**
  String get perkLeftAfter;

  /// No description provided for @perkConfirmNote.
  ///
  /// In en, this message translates to:
  /// **'If the booking is cancelled or the perk goes unused, your Tokens come back.'**
  String get perkConfirmNote;

  /// No description provided for @perkConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Use {count} Tokens'**
  String perkConfirmButton(String count);

  /// No description provided for @perkCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get perkCancel;

  /// No description provided for @perkRedeemFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not redeem that perk. Try again.'**
  String get perkRedeemFailed;

  /// No description provided for @perkYourPerk.
  ///
  /// In en, this message translates to:
  /// **'Your perk'**
  String get perkYourPerk;

  /// No description provided for @perkReadyToUse.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get perkReadyToUse;

  /// No description provided for @perkNewCodeIn.
  ///
  /// In en, this message translates to:
  /// **'New code in {time}'**
  String perkNewCodeIn(String time);

  /// No description provided for @perkCodeChanges.
  ///
  /// In en, this message translates to:
  /// **'The code changes every 30 seconds, so a screenshot will not work.'**
  String get perkCodeChanges;

  /// No description provided for @perkValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get perkValidUntil;

  /// No description provided for @perkPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get perkPaid;

  /// No description provided for @perkPaidTokens.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens'**
  String perkPaidTokens(String count);

  /// No description provided for @perkShowStaff.
  ///
  /// In en, this message translates to:
  /// **'Show this to staff when you arrive. If it expires unused, your {count} Tokens come back.'**
  String perkShowStaff(String count);

  /// No description provided for @perkBackToRewards.
  ///
  /// In en, this message translates to:
  /// **'Back to Rewards'**
  String get perkBackToRewards;

  /// No description provided for @perkCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This perk can no longer be used.'**
  String get perkCodeUnavailable;

  /// No description provided for @perksSectionReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get perksSectionReady;

  /// No description provided for @perksSectionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get perksSectionUsed;

  /// No description provided for @perksSectionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get perksSectionExpired;

  /// No description provided for @perkUsedOn.
  ///
  /// In en, this message translates to:
  /// **'Used {date}'**
  String perkUsedOn(String date);

  /// No description provided for @perkExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String perkExpiredOn(String date);

  /// No description provided for @perkUseBy.
  ///
  /// In en, this message translates to:
  /// **'Use by {date}'**
  String perkUseBy(String date);

  /// No description provided for @perkTokensReturned.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens returned to your wallet'**
  String perkTokensReturned(String count);

  /// No description provided for @perkShowCode.
  ///
  /// In en, this message translates to:
  /// **'Show code'**
  String get perkShowCode;

  /// No description provided for @perkReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get perkReady;

  /// No description provided for @perksMineEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no perks yet.'**
  String get perksMineEmpty;

  /// No description provided for @perksYours.
  ///
  /// In en, this message translates to:
  /// **'Your perks'**
  String get perksYours;

  /// No description provided for @perksAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a perk'**
  String get perksAdd;

  /// No description provided for @perksOfferedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You are not offering any perks yet.'**
  String get perksOfferedEmpty;

  /// No description provided for @perksBought.
  ///
  /// In en, this message translates to:
  /// **'{count} bought'**
  String perksBought(int count);

  /// No description provided for @perksOff.
  ///
  /// In en, this message translates to:
  /// **'Taken down'**
  String get perksOff;

  /// No description provided for @perksTakeDown.
  ///
  /// In en, this message translates to:
  /// **'Take down'**
  String get perksTakeDown;

  /// No description provided for @perksTakeDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Take this perk down?'**
  String get perksTakeDownTitle;

  /// No description provided for @perksTakeDownBody.
  ///
  /// In en, this message translates to:
  /// **'No one can buy it any more. Anyone who bought it and has not used it gets their Tokens back.'**
  String get perksTakeDownBody;

  /// No description provided for @perksTakenDown.
  ///
  /// In en, this message translates to:
  /// **'Taken down. Tokens went back to anyone holding it.'**
  String get perksTakenDown;

  /// No description provided for @perksTakeDownFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not take that down. Try again.'**
  String get perksTakeDownFailed;

  /// No description provided for @perkAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a perk'**
  String get perkAddTitle;

  /// No description provided for @perkForWhich.
  ///
  /// In en, this message translates to:
  /// **'For which event or venue'**
  String get perkForWhich;

  /// No description provided for @perkWhatYouGive.
  ///
  /// In en, this message translates to:
  /// **'What you give'**
  String get perkWhatYouGive;

  /// No description provided for @perkTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Free welcome drink'**
  String get perkTitleHint;

  /// No description provided for @perkDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'One drink at the bar when you arrive.'**
  String get perkDescriptionHint;

  /// No description provided for @perkWorthLabel.
  ///
  /// In en, this message translates to:
  /// **'Worth (₱)'**
  String get perkWorthLabel;

  /// No description provided for @perkHowManyLabel.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get perkHowManyLabel;

  /// No description provided for @perkCitizensPay.
  ///
  /// In en, this message translates to:
  /// **'Citizens pay'**
  String get perkCitizensPay;

  /// No description provided for @perkRateNote.
  ///
  /// In en, this message translates to:
  /// **'Set from the peso value, at 5 Tokens = ₱1, so the price is fair at every event.'**
  String get perkRateNote;

  /// No description provided for @perkHostNote.
  ///
  /// In en, this message translates to:
  /// **'You provide this perk, so it costs you and not the platform. If you cancel the event or take the perk down, anyone who bought it gets their Tokens back.'**
  String get perkHostNote;

  /// No description provided for @perkAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add perk'**
  String get perkAddButton;

  /// No description provided for @perkAddFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not add that perk. Try again.'**
  String get perkAddFailed;

  /// No description provided for @perkNoTargets.
  ///
  /// In en, this message translates to:
  /// **'You have no event packages or venues to add a perk to yet.'**
  String get perkNoTargets;

  /// No description provided for @perkRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get perkRequired;

  /// No description provided for @perkScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a perk code'**
  String get perkScanTitle;

  /// No description provided for @perkScanIntro.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the customer\'s code, or type it.'**
  String get perkScanIntro;

  /// No description provided for @perkScanCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with the camera'**
  String get perkScanCamera;

  /// No description provided for @perkScanType.
  ///
  /// In en, this message translates to:
  /// **'or type the code'**
  String get perkScanType;

  /// No description provided for @perkCodeHint.
  ///
  /// In en, this message translates to:
  /// **'FP-XXXX-XXXX'**
  String get perkCodeHint;

  /// No description provided for @perkCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get perkCheck;

  /// No description provided for @perkScanFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not check that code. Try again.'**
  String get perkScanFailed;

  /// No description provided for @perkValidTitle.
  ///
  /// In en, this message translates to:
  /// **'Valid perk'**
  String get perkValidTitle;

  /// No description provided for @perkValidBody.
  ///
  /// In en, this message translates to:
  /// **'Safe to give. Mark it used once you have.'**
  String get perkValidBody;

  /// No description provided for @perkUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already used'**
  String get perkUsedTitle;

  /// No description provided for @perkUsedBody.
  ///
  /// In en, this message translates to:
  /// **'Do not give the perk. This code was used before.'**
  String get perkUsedBody;

  /// No description provided for @perkExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get perkExpiredTitle;

  /// No description provided for @perkExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Do not give the perk. This code can no longer be used.'**
  String get perkExpiredBody;

  /// No description provided for @perkFieldPerk.
  ///
  /// In en, this message translates to:
  /// **'Perk'**
  String get perkFieldPerk;

  /// No description provided for @perkFieldGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get perkFieldGuest;

  /// No description provided for @perkFieldUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get perkFieldUsed;

  /// No description provided for @perkFieldAt.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get perkFieldAt;

  /// No description provided for @perkMarkUsed.
  ///
  /// In en, this message translates to:
  /// **'Mark as used'**
  String get perkMarkUsed;

  /// No description provided for @perkMarkUsedNote.
  ///
  /// In en, this message translates to:
  /// **'Once marked, this code cannot be used again.'**
  String get perkMarkUsedNote;

  /// No description provided for @perkMarkedUsed.
  ///
  /// In en, this message translates to:
  /// **'Marked as used'**
  String get perkMarkedUsed;

  /// No description provided for @perkScanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan another'**
  String get perkScanAnother;

  /// No description provided for @perkForThisEvent.
  ///
  /// In en, this message translates to:
  /// **'Perks for this event'**
  String get perkForThisEvent;

  /// No description provided for @perkForEventEmpty.
  ///
  /// In en, this message translates to:
  /// **'No perks for this event yet.'**
  String get perkForEventEmpty;

  /// No description provided for @rewardsLifeRelease.
  ///
  /// In en, this message translates to:
  /// **'Tokens released'**
  String get rewardsLifeRelease;

  /// No description provided for @rewardsLifeRedemption.
  ///
  /// In en, this message translates to:
  /// **'Redeemed a reward'**
  String get rewardsLifeRedemption;

  /// No description provided for @rewardsLifeReversal.
  ///
  /// In en, this message translates to:
  /// **'Tokens reversed'**
  String get rewardsLifeReversal;

  /// No description provided for @rewardsLifeVoucherReturn.
  ///
  /// In en, this message translates to:
  /// **'Voucher expired, Tokens returned'**
  String get rewardsLifeVoucherReturn;

  /// No description provided for @foxerPassportPerks.
  ///
  /// In en, this message translates to:
  /// **'Perks'**
  String get foxerPassportPerks;

  /// No description provided for @foxerPassportNoPerks.
  ///
  /// In en, this message translates to:
  /// **'No perks yet.'**
  String get foxerPassportNoPerks;

  /// No description provided for @foxerPassportNoBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges you earn in this role show up here.'**
  String get foxerPassportNoBadges;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardMostBooked.
  ///
  /// In en, this message translates to:
  /// **'Most booked'**
  String get leaderboardMostBooked;

  /// No description provided for @leaderboardRoleVenue.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get leaderboardRoleVenue;

  /// No description provided for @leaderboardRoleEvent.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get leaderboardRoleEvent;

  /// No description provided for @leaderboardRoleProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get leaderboardRoleProviders;

  /// No description provided for @leaderboardAllCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get leaderboardAllCities;

  /// No description provided for @leaderboardCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get leaderboardCityLabel;

  /// No description provided for @leaderboardCityApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get leaderboardCityApply;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed bookings yet this month. Check back soon.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get leaderboardYou;

  /// No description provided for @leaderboardYouName.
  ///
  /// In en, this message translates to:
  /// **'You · {name}'**
  String leaderboardYouName(String name);

  /// No description provided for @leaderboardPillVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get leaderboardPillVenue;

  /// No description provided for @leaderboardPillEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get leaderboardPillEvent;

  /// No description provided for @leaderboardPillProviders.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get leaderboardPillProviders;

  /// No description provided for @leaderboardTabTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get leaderboardTabTopRated;

  /// No description provided for @leaderboardTabRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get leaderboardTabRising;

  /// No description provided for @leaderboardNote.
  ///
  /// In en, this message translates to:
  /// **'Top rated ranks by Paws with a fair average, so one 5-star review cannot beat many good ones. A Foxer needs a few completed bookings to appear. Rising shows newer Foxers. There is no Citizens leaderboard.'**
  String get leaderboardNote;

  /// No description provided for @dailyLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily login'**
  String get dailyLoginLabel;

  /// No description provided for @dailyLoginClaimShort.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get dailyLoginClaimShort;

  /// No description provided for @dailyLoginReward.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Tokens'**
  String dailyLoginReward(int amount);

  /// No description provided for @dailyLoginStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String dailyLoginStreak(int count);

  /// No description provided for @dailyLoginClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim +{amount} Tokens'**
  String dailyLoginClaim(int amount);

  /// No description provided for @dailyLoginClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed today'**
  String get dailyLoginClaimed;

  /// No description provided for @dailyLoginComeBack.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for +{amount} Tokens.'**
  String dailyLoginComeBack(int amount);

  /// No description provided for @dailyLoginDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String dailyLoginDayOf(int day, int total);

  /// No description provided for @dailyLoginDayDone.
  ///
  /// In en, this message translates to:
  /// **'Day {day} done'**
  String dailyLoginDayDone(int day);

  /// No description provided for @dailyLoginClaimedBadge.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get dailyLoginClaimedBadge;

  /// No description provided for @dailyLoginExplain.
  ///
  /// In en, this message translates to:
  /// **'Log in every day to build your streak.'**
  String get dailyLoginExplain;

  /// No description provided for @dailyLoginDay7.
  ///
  /// In en, this message translates to:
  /// **'Day 7 pays +{amount}.'**
  String dailyLoginDay7(int amount);

  /// No description provided for @dailyLoginDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dailyLoginDone;

  /// No description provided for @dailyLoginNewBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get dailyLoginNewBalance;

  /// No description provided for @dailyLoginBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get dailyLoginBalance;

  /// No description provided for @dailyLoginBalanceTokens.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens'**
  String dailyLoginBalanceTokens(String count);

  /// No description provided for @dailyLoginDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, {amount} Tokens'**
  String dailyLoginDayLabel(int day, int amount);

  /// No description provided for @dailyLoginVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to claim your daily Tokens.'**
  String get dailyLoginVerifyEmail;

  /// No description provided for @dailyLoginCapReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached this month\'s limit for daily login Tokens. It starts again next month.'**
  String get dailyLoginCapReached;

  /// No description provided for @dailyLoginNeedsBooking.
  ///
  /// In en, this message translates to:
  /// **'Daily login Tokens unlock once you have attended a paid booking this month.'**
  String get dailyLoginNeedsBooking;

  /// No description provided for @dailyLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t claim that right now. Try again.'**
  String get dailyLoginFailed;

  /// No description provided for @milestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestonesTitle;

  /// No description provided for @milestonesClosest.
  ///
  /// In en, this message translates to:
  /// **'Closest reward'**
  String get milestonesClosest;

  /// No description provided for @milestonesTokensReward.
  ///
  /// In en, this message translates to:
  /// **'+{tokens} Tokens'**
  String milestonesTokensReward(int tokens);

  /// No description provided for @milestonesBadgeReward.
  ///
  /// In en, this message translates to:
  /// **'{name} badge'**
  String milestonesBadgeReward(String name);

  /// No description provided for @milestonesFindEvent.
  ///
  /// In en, this message translates to:
  /// **'Find an event to book'**
  String get milestonesFindEvent;

  /// No description provided for @milestonesTracks.
  ///
  /// In en, this message translates to:
  /// **'Your tracks'**
  String get milestonesTracks;

  /// No description provided for @milestonesTracksNote.
  ///
  /// In en, this message translates to:
  /// **'Tiers add up: reaching 10 also pays 1 and 5.'**
  String get milestonesTracksNote;

  /// No description provided for @milestonesTierOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} / {total}'**
  String milestonesTierOfTotal(int tier, int total);

  /// No description provided for @milestonesToReachTier.
  ///
  /// In en, this message translates to:
  /// **'{more} to reach tier {tier}'**
  String milestonesToReachTier(String more, int tier);

  /// No description provided for @milestonesMoreToBadge.
  ///
  /// In en, this message translates to:
  /// **'{more} to {badge}'**
  String milestonesMoreToBadge(String more, String badge);

  /// No description provided for @milestonesWordBooked.
  ///
  /// In en, this message translates to:
  /// **'booked'**
  String get milestonesWordBooked;

  /// No description provided for @milestonesWordAttended.
  ///
  /// In en, this message translates to:
  /// **'attended'**
  String get milestonesWordAttended;

  /// No description provided for @milestonesWordCities.
  ///
  /// In en, this message translates to:
  /// **'cities'**
  String get milestonesWordCities;

  /// No description provided for @milestonesWordVenues.
  ///
  /// In en, this message translates to:
  /// **'venues'**
  String get milestonesWordVenues;

  /// No description provided for @milestonesWordReviews.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get milestonesWordReviews;

  /// No description provided for @milestonesWordSpent.
  ///
  /// In en, this message translates to:
  /// **'spent'**
  String get milestonesWordSpent;

  /// No description provided for @milestonesMoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String milestonesMoreCount(String count);

  /// No description provided for @milestonesAllReached.
  ///
  /// In en, this message translates to:
  /// **'Every tier reached'**
  String get milestonesAllReached;

  /// No description provided for @milestonesJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get milestonesJourney;

  /// No description provided for @milestonesJourneyTotal.
  ///
  /// In en, this message translates to:
  /// **'All tiers pay {tokens} Tokens'**
  String milestonesJourneyTotal(int tokens);

  /// No description provided for @milestonesReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get milestonesReached;

  /// No description provided for @milestonesNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get milestonesNextUp;

  /// No description provided for @milestonesLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get milestonesLocked;

  /// No description provided for @milestonesTierPosition.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} of {total}'**
  String milestonesTierPosition(int tier, int total);

  /// No description provided for @milestonesSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe, or tap a dot, to see other tiers. Reaching a tier also pays the ones below it.'**
  String get milestonesSwipeHint;

  /// No description provided for @milestonesPaidNote.
  ///
  /// In en, this message translates to:
  /// **'Cancelled and refunded bookings do not count.'**
  String get milestonesPaidNote;

  /// No description provided for @milestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet. Check back soon.'**
  String get milestonesEmpty;

  /// No description provided for @milestonesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String milestonesTabLabel(String name);

  /// No description provided for @milestonesUnitBooked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} booking} other{{count} bookings}}'**
  String milestonesUnitBooked(int count);

  /// No description provided for @milestonesUnitAttended.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event attended} other{{count} events attended}}'**
  String milestonesUnitAttended(int count);

  /// No description provided for @milestonesUnitCities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} city} other{{count} cities}}'**
  String milestonesUnitCities(int count);

  /// No description provided for @milestonesUnitVenues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} venue} other{{count} venues}}'**
  String milestonesUnitVenues(int count);

  /// No description provided for @milestonesUnitReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} review} other{{count} reviews}}'**
  String milestonesUnitReviews(int count);

  /// No description provided for @milestonesUnitSpend.
  ///
  /// In en, this message translates to:
  /// **'₱{amount}'**
  String milestonesUnitSpend(String amount);

  /// No description provided for @milestonesMoreBooked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more booking} other{{count} more bookings}}'**
  String milestonesMoreBooked(int count);

  /// No description provided for @milestonesMoreAttended.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more event} other{{count} more events}}'**
  String milestonesMoreAttended(int count);

  /// No description provided for @milestonesMoreCities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more city} other{{count} more cities}}'**
  String milestonesMoreCities(int count);

  /// No description provided for @milestonesMoreVenues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more venue} other{{count} more venues}}'**
  String milestonesMoreVenues(int count);

  /// No description provided for @milestonesMoreReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more review} other{{count} more reviews}}'**
  String milestonesMoreReviews(int count);

  /// No description provided for @milestonesMoreSpend.
  ///
  /// In en, this message translates to:
  /// **'₱{amount} more'**
  String milestonesMoreSpend(String amount);

  /// No description provided for @challengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challengesTitle;

  /// No description provided for @challengesBookingSection.
  ///
  /// In en, this message translates to:
  /// **'Booking challenges'**
  String get challengesBookingSection;

  /// No description provided for @challengesPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Tokens stay pending until the bookings are attended.'**
  String get challengesPendingNote;

  /// No description provided for @challengesPeriodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get challengesPeriodDay;

  /// No description provided for @challengesPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get challengesPeriodWeek;

  /// No description provided for @challengesPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get challengesPeriodMonth;

  /// No description provided for @challengesProgress.
  ///
  /// In en, this message translates to:
  /// **'{period} · {count} of {target} {target, plural, one{booking} other{bookings}}'**
  String challengesProgress(String period, int count, int target);

  /// No description provided for @challengesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get challengesDone;

  /// No description provided for @challengesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No challenges right now. Check back soon.'**
  String get challengesEmpty;

  /// No description provided for @challengesOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String challengesOpen(String name);

  /// No description provided for @replacementFind.
  ///
  /// In en, this message translates to:
  /// **'Find a replacement'**
  String get replacementFind;

  /// No description provided for @replacementPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {item}'**
  String replacementPickTitle(String item);

  /// No description provided for @replacementPickBody.
  ///
  /// In en, this message translates to:
  /// **'Listings like it that are free on the event\'s dates. The citizen accepts or declines your choice.'**
  String get replacementPickBody;

  /// No description provided for @replacementNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing like it is free on those dates.'**
  String get replacementNone;

  /// No description provided for @replacementPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get replacementPartner;

  /// No description provided for @replacementPriceBeforeFees.
  ///
  /// In en, this message translates to:
  /// **'{price} before fees'**
  String replacementPriceBeforeFees(String price);

  /// No description provided for @replacementConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Propose {item}?'**
  String replacementConfirmTitle(String item);

  /// No description provided for @replacementConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The citizen is told and answers. Nothing changes until they accept.'**
  String get replacementConfirmBody;

  /// No description provided for @replacementPropose.
  ///
  /// In en, this message translates to:
  /// **'Propose'**
  String get replacementPropose;

  /// No description provided for @replacementProposed.
  ///
  /// In en, this message translates to:
  /// **'Sent. The citizen will answer.'**
  String get replacementProposed;

  /// No description provided for @replacementWaiting.
  ///
  /// In en, this message translates to:
  /// **'Replacement sent, waiting for the citizen'**
  String get replacementWaiting;

  /// No description provided for @replacementWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get replacementWithdraw;

  /// No description provided for @replacementWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Proposal withdrawn.'**
  String get replacementWithdrawn;

  /// No description provided for @proposalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your host proposes a change'**
  String get proposalTitle;

  /// No description provided for @proposalBody.
  ///
  /// In en, this message translates to:
  /// **'{old} can\'t be part of your event. Your host proposes {replacement} instead.'**
  String proposalBody(String old, String replacement);

  /// No description provided for @proposalPriceUp.
  ///
  /// In en, this message translates to:
  /// **'Your total goes up by {amount}.'**
  String proposalPriceUp(String amount);

  /// No description provided for @proposalPriceDown.
  ///
  /// In en, this message translates to:
  /// **'Your total goes down by {amount}.'**
  String proposalPriceDown(String amount);

  /// No description provided for @proposalPriceSame.
  ///
  /// In en, this message translates to:
  /// **'Your total stays the same.'**
  String get proposalPriceSame;

  /// No description provided for @proposalAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get proposalAccept;

  /// No description provided for @proposalDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get proposalDecline;

  /// No description provided for @proposalAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The new Supplier will confirm.'**
  String get proposalAccepted;

  /// No description provided for @proposalDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined. Your host was told.'**
  String get proposalDeclined;

  /// No description provided for @bookedReplaceBy.
  ///
  /// In en, this message translates to:
  /// **'Replace by {when}, or the citizen can cancel for a full refund.'**
  String bookedReplaceBy(String when);

  /// No description provided for @bookedReplacePast.
  ///
  /// In en, this message translates to:
  /// **'Past the deadline. The citizen can cancel for a full refund.'**
  String get bookedReplacePast;

  /// No description provided for @replacementNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'A Supplier can\'t make it'**
  String get replacementNoticeTitle;

  /// No description provided for @replacementNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'{items} can\'t be part of your event. Your host has until {when} to find a replacement. If they don\'t, you can cancel for a full refund.'**
  String replacementNoticeBody(String items, String when);

  /// No description provided for @replacementAskHost.
  ///
  /// In en, this message translates to:
  /// **'Ask the host'**
  String get replacementAskHost;

  /// No description provided for @replacementSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get replacementSuppliers;

  /// No description provided for @replacementSupplierAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get replacementSupplierAgreed;

  /// No description provided for @replacementSupplierWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get replacementSupplierWaiting;

  /// No description provided for @replacementSupplierOut.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make it'**
  String get replacementSupplierOut;

  /// No description provided for @replacementNextTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get replacementNextTitle;

  /// No description provided for @replacementNextSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Your host picks someone free on your date.\n2. You accept or decline their pick.\n3. The new Supplier confirms, then you\'re set.'**
  String get replacementNextSteps;

  /// No description provided for @replacementIfAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'If you accept'**
  String get replacementIfAcceptTitle;

  /// No description provided for @replacementIfAcceptBody.
  ///
  /// In en, this message translates to:
  /// **'The new Supplier is asked to confirm. Nothing changes until you accept. If you decline, your host can pick someone else before the deadline.'**
  String get replacementIfAcceptBody;

  /// No description provided for @replacementNoticeFullRefund.
  ///
  /// In en, this message translates to:
  /// **'Your host didn\'t find a replacement in time. You can cancel this booking for a full refund.'**
  String get replacementNoticeFullRefund;

  /// No description provided for @bookAwaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Suppliers'**
  String get bookAwaitingTitle;

  /// No description provided for @bookAwaitingSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Supplier in this package confirms first} other{{count} Suppliers in this package confirm first}}. Nothing has been charged yet.'**
  String bookAwaitingSub(int count);

  /// No description provided for @bookAwaitingNext.
  ///
  /// In en, this message translates to:
  /// **'Each has 24 hours to answer, and you\'ll be told. Once they confirm, pay from your booking in Bookings.'**
  String get bookAwaitingNext;

  /// No description provided for @bookAmountToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay once confirmed'**
  String get bookAmountToPay;

  /// No description provided for @bookAgreedCount.
  ///
  /// In en, this message translates to:
  /// **'{agreed} of {total} agreed'**
  String bookAgreedCount(int agreed, int total);

  /// No description provided for @bookSupplierAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get bookSupplierAgreed;

  /// No description provided for @bookSupplierDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get bookSupplierDeclined;

  /// No description provided for @bookSupplierWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get bookSupplierWaiting;

  /// No description provided for @bookSupplierWaitingLeft.
  ///
  /// In en, this message translates to:
  /// **'Waiting · {hours} h left'**
  String bookSupplierWaitingLeft(int hours);

  /// No description provided for @bookKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get bookKindVenue;

  /// No description provided for @bookKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get bookKindService;

  /// No description provided for @bookKindGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get bookKindGear;

  /// No description provided for @bookCommission.
  ///
  /// In en, this message translates to:
  /// **'Host commission'**
  String get bookCommission;

  /// No description provided for @bookCommissionPct.
  ///
  /// In en, this message translates to:
  /// **'Host commission ({pct}%)'**
  String bookCommissionPct(String pct);

  /// No description provided for @bookFoxPassportFee.
  ///
  /// In en, this message translates to:
  /// **'FoxPassport fee'**
  String get bookFoxPassportFee;

  /// No description provided for @bookProcessingFee.
  ///
  /// In en, this message translates to:
  /// **'Processing fee'**
  String get bookProcessingFee;

  /// No description provided for @bookProcessingFeePct.
  ///
  /// In en, this message translates to:
  /// **'Processing fee ({pct}%)'**
  String bookProcessingFeePct(String pct);

  /// No description provided for @bookStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get bookStartTime;

  /// No description provided for @bookRunsHours.
  ///
  /// In en, this message translates to:
  /// **'Runs {hours} hours: {start} to {end}.'**
  String bookRunsHours(int hours, String start, String end);

  /// No description provided for @ticketAwaitingSuppliers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Waiting for 1 Supplier to confirm} other{Waiting for {count} Suppliers to confirm}}. You can pay once they do.'**
  String ticketAwaitingSuppliers(int count);

  /// No description provided for @ticketPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String ticketPayNow(String amount);

  /// No description provided for @ticketPayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {when}'**
  String ticketPayBy(String when);

  /// No description provided for @ticketPayByNote.
  ///
  /// In en, this message translates to:
  /// **'Pay by {when}. If it isn\'t paid by then, the booking is cancelled.'**
  String ticketPayByNote(String when);

  /// No description provided for @ticketPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid. You\'re booked.'**
  String get ticketPaid;

  /// No description provided for @proposalAcceptAndPay.
  ///
  /// In en, this message translates to:
  /// **'Accept and pay {amount}'**
  String proposalAcceptAndPay(String amount);

  /// No description provided for @proposalPayDifference.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to confirm'**
  String proposalPayDifference(String amount);

  /// No description provided for @proposalRefundBack.
  ///
  /// In en, this message translates to:
  /// **'Your total goes down by {amount}, refunded to your card.'**
  String proposalRefundBack(String amount);

  /// No description provided for @accountSetupHeadline.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your account'**
  String get accountSetupHeadline;

  /// No description provided for @accountSetupBodyBoth.
  ///
  /// In en, this message translates to:
  /// **'Choose a username and a password. You can then also sign in with your email and password.'**
  String get accountSetupBodyBoth;

  /// No description provided for @accountSetupBodyUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username to continue.'**
  String get accountSetupBodyUsername;

  /// No description provided for @accountSetupBodyPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password, so you can also sign in with your email and password.'**
  String get accountSetupBodyPassword;

  /// No description provided for @accountSetupUsernameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters: letters, numbers, dots and underscores'**
  String get accountSetupUsernameHelper;

  /// No description provided for @accountSetupChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get accountSetupChecking;

  /// No description provided for @accountSetupAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get accountSetupAvailable;

  /// No description provided for @accountSetupTaken.
  ///
  /// In en, this message translates to:
  /// **'Already taken'**
  String get accountSetupTaken;

  /// No description provided for @accountSetupPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountSetupPassword;

  /// No description provided for @accountSetupPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters with upper and lower case letters, a number and a special character.'**
  String get accountSetupPasswordHelper;

  /// No description provided for @accountSetupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get accountSetupContinue;

  /// No description provided for @accountSetupDone.
  ///
  /// In en, this message translates to:
  /// **'Your account is all set'**
  String get accountSetupDone;

  /// No description provided for @bookingDeclineTitleVenue.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t {venue} host this?'**
  String bookingDeclineTitleVenue(String venue);

  /// No description provided for @bookingDeclineTitleItem.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t you take this?'**
  String get bookingDeclineTitleItem;

  /// No description provided for @bookingDeclineReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get bookingDeclineReasonLabel;

  /// No description provided for @bookingReasonAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Already booked that day'**
  String get bookingReasonAlreadyBooked;

  /// No description provided for @bookingReasonClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed that day'**
  String get bookingReasonClosed;

  /// No description provided for @bookingReasonClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Repairs, a holiday, a private use'**
  String get bookingReasonClosedHint;

  /// No description provided for @bookingReasonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available that day'**
  String get bookingReasonUnavailable;

  /// No description provided for @bookingReasonNotSuitable.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t suit this event'**
  String get bookingReasonNotSuitable;

  /// No description provided for @bookingReasonNotSuitableHint.
  ///
  /// In en, this message translates to:
  /// **'Size, hours, noise or setup'**
  String get bookingReasonNotSuitableHint;

  /// No description provided for @bookingReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get bookingReasonOther;

  /// No description provided for @bookingDeclineBlockDay.
  ///
  /// In en, this message translates to:
  /// **'Also block {date} on my calendar'**
  String bookingDeclineBlockDay(String date);

  /// No description provided for @bookingDeclineKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get bookingDeclineKeep;

  /// No description provided for @bookingDeclineBlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Declined, but the day wasn\'t blocked. Block it from your calendar.'**
  String get bookingDeclineBlockFailed;

  /// No description provided for @bookingDeclineNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get bookingDeclineNoteLabel;

  /// No description provided for @bookingDeclineNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell them why'**
  String get bookingDeclineNoteRequired;

  /// No description provided for @bookingDeclineNoteHint.
  ///
  /// In en, this message translates to:
  /// **'The event host sees this'**
  String get bookingDeclineNoteHint;

  /// No description provided for @bookedDeclineAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Declined: already booked that day'**
  String get bookedDeclineAlreadyBooked;

  /// No description provided for @bookedDeclineClosedVenue.
  ///
  /// In en, this message translates to:
  /// **'Declined: closed that day'**
  String get bookedDeclineClosedVenue;

  /// No description provided for @bookedDeclineClosedItem.
  ///
  /// In en, this message translates to:
  /// **'Declined: not available that day'**
  String get bookedDeclineClosedItem;

  /// No description provided for @bookedDeclineNotSuitable.
  ///
  /// In en, this message translates to:
  /// **'Declined: the event doesn\'t suit them'**
  String get bookedDeclineNotSuitable;

  /// No description provided for @bookedDeclineOther.
  ///
  /// In en, this message translates to:
  /// **'Declined: another reason'**
  String get bookedDeclineOther;

  /// No description provided for @bookedDeclineNote.
  ///
  /// In en, this message translates to:
  /// **'“{note}”'**
  String bookedDeclineNote(String note);

  /// No description provided for @pkgAgreedOf.
  ///
  /// In en, this message translates to:
  /// **'{accepted} of {total} Suppliers agreed'**
  String pkgAgreedOf(int accepted, int total);

  /// No description provided for @pkgToSwapCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to replace'**
  String pkgToSwapCount(int count);

  /// No description provided for @pkgWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String pkgWaitingCount(int count);

  /// No description provided for @pkgLineNoSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No Suppliers added yet'**
  String get pkgLineNoSuppliers;

  /// No description provided for @pkgLineReady.
  ///
  /// In en, this message translates to:
  /// **'Every Supplier agreed · ready to send for review'**
  String get pkgLineReady;

  /// No description provided for @pkgLineInReview.
  ///
  /// In en, this message translates to:
  /// **'Sent · the admin is checking it'**
  String get pkgLineInReview;

  /// No description provided for @pkgLineLive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Live for guests} =1{1 Supplier agreed · live for guests} other{{count} Suppliers agreed · live for guests}}'**
  String pkgLineLive(int count);

  /// No description provided for @pkgLineRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved · edit it and send it again'**
  String get pkgLineRejected;

  /// No description provided for @pkgSeeStatus.
  ///
  /// In en, this message translates to:
  /// **'See status'**
  String get pkgSeeStatus;

  /// No description provided for @pkgStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Package status'**
  String get pkgStatusTitle;

  /// No description provided for @pkgStatusNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not load this package.'**
  String get pkgStatusNotFound;

  /// No description provided for @pkgStageBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building the team'**
  String get pkgStageBuilding;

  /// No description provided for @pkgStageReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get pkgStageReady;

  /// No description provided for @pkgStageInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get pkgStageInReview;

  /// No description provided for @pkgStageLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get pkgStageLive;

  /// No description provided for @pkgStageRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get pkgStageRejected;

  /// No description provided for @pkgStageArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get pkgStageArchived;

  /// No description provided for @pkgHeadWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Waiting for 1 Supplier} other{Waiting for {count} Suppliers}}'**
  String pkgHeadWaiting(int count);

  /// No description provided for @pkgHeadToSwap.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Supplier to replace} other{{count} Suppliers to replace}}'**
  String pkgHeadToSwap(int count);

  /// No description provided for @pkgHeadEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your Suppliers'**
  String get pkgHeadEmpty;

  /// No description provided for @pkgBodyBuilding.
  ///
  /// In en, this message translates to:
  /// **'It can be sent for review once every required Supplier has accepted.'**
  String get pkgBodyBuilding;

  /// No description provided for @pkgHeadReady.
  ///
  /// In en, this message translates to:
  /// **'Every Supplier agreed'**
  String get pkgHeadReady;

  /// No description provided for @pkgBodyReady.
  ///
  /// In en, this message translates to:
  /// **'Send it for review. The admin checks it, then it goes live for guests.'**
  String get pkgBodyReady;

  /// No description provided for @pkgHeadInReview.
  ///
  /// In en, this message translates to:
  /// **'The admin is checking it'**
  String get pkgHeadInReview;

  /// No description provided for @pkgBodyInReview.
  ///
  /// In en, this message translates to:
  /// **'It goes live for guests as soon as it is approved.'**
  String get pkgBodyInReview;

  /// No description provided for @pkgHeadLive.
  ///
  /// In en, this message translates to:
  /// **'Guests can book it'**
  String get pkgHeadLive;

  /// No description provided for @pkgBodyLive.
  ///
  /// In en, this message translates to:
  /// **'If a required Supplier leaves, it goes back to building so you can find someone else.'**
  String get pkgBodyLive;

  /// No description provided for @pkgHeadRejected.
  ///
  /// In en, this message translates to:
  /// **'Edit it and send it again'**
  String get pkgHeadRejected;

  /// No description provided for @pkgBodyRejected.
  ///
  /// In en, this message translates to:
  /// **'Open it in the builder to fix it, then send it for review again.'**
  String get pkgBodyRejected;

  /// No description provided for @pkgHeadArchived.
  ///
  /// In en, this message translates to:
  /// **'Not shown to guests'**
  String get pkgHeadArchived;

  /// No description provided for @pkgNoLines.
  ///
  /// In en, this message translates to:
  /// **'No Suppliers yet. Add a venue, gear or a service in the builder.'**
  String get pkgNoLines;

  /// No description provided for @pkgKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get pkgKindVenue;

  /// No description provided for @pkgKindGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get pkgKindGear;

  /// No description provided for @pkgKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get pkgKindService;

  /// No description provided for @pkgOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'Optional, not needed to publish'**
  String get pkgOptionalNote;

  /// No description provided for @pkgExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t answer in 3 days'**
  String get pkgExpiredNote;

  /// No description provided for @pkgNextTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get pkgNextTitle;

  /// No description provided for @pkgStepSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Every required Supplier accepts'**
  String get pkgStepSuppliers;

  /// No description provided for @pkgStepSend.
  ///
  /// In en, this message translates to:
  /// **'You send it for review'**
  String get pkgStepSend;

  /// No description provided for @pkgStepReview.
  ///
  /// In en, this message translates to:
  /// **'The admin approves it'**
  String get pkgStepReview;

  /// No description provided for @pkgStepLive.
  ///
  /// In en, this message translates to:
  /// **'Live for guests'**
  String get pkgStepLive;

  /// No description provided for @pkgMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String pkgMessage(String name);

  /// No description provided for @pkgOpenBuilder.
  ///
  /// In en, this message translates to:
  /// **'Open in builder'**
  String get pkgOpenBuilder;

  /// No description provided for @pkgSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it for review. Try again.'**
  String get pkgSubmitFailed;

  /// No description provided for @pkgHomeWaiting.
  ///
  /// In en, this message translates to:
  /// **'{package}: waiting for {name}'**
  String pkgHomeWaiting(String package, String name);

  /// No description provided for @pkgHomeSwap.
  ///
  /// In en, this message translates to:
  /// **'{package}: replace {name}'**
  String pkgHomeSwap(String package, String name);

  /// No description provided for @pkgHomeReady.
  ///
  /// In en, this message translates to:
  /// **'{package} is ready to send for review'**
  String pkgHomeReady(String package);

  /// No description provided for @pkgHomeMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more package is waiting} other{and {count} more packages are waiting}}'**
  String pkgHomeMore(int count);

  /// No description provided for @guestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest list'**
  String get guestsTitle;

  /// No description provided for @guestsYours.
  ///
  /// In en, this message translates to:
  /// **'Your guests'**
  String get guestsYours;

  /// No description provided for @guestsOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {capacity}'**
  String guestsOf(int count, int capacity);

  /// No description provided for @guestsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a guest'**
  String get guestsAdd;

  /// No description provided for @guestsAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get guestsAddAnother;

  /// No description provided for @guestsFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get guestsFirstName;

  /// No description provided for @guestsLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get guestsLastName;

  /// No description provided for @guestsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get guestsEmail;

  /// No description provided for @guestsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get guestsNameRequired;

  /// No description provided for @guestsEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get guestsEmailInvalid;

  /// No description provided for @guestsEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already on your list'**
  String get guestsEmailTaken;

  /// No description provided for @guestsAddFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t add this guest. Try again.'**
  String get guestsAddFailed;

  /// No description provided for @guestsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String guestsRemove(String name);

  /// No description provided for @guestsRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t remove this guest. Try again.'**
  String get guestsRemoveFailed;

  /// No description provided for @guestsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the guest list'**
  String get guestsLoadFailed;

  /// No description provided for @guestsLocked.
  ///
  /// In en, this message translates to:
  /// **'This guest list is closed and can\'t be changed.'**
  String get guestsLocked;

  /// No description provided for @guestsClose.
  ///
  /// In en, this message translates to:
  /// **'Close the list'**
  String get guestsClose;

  /// No description provided for @guestsCloseHint.
  ///
  /// In en, this message translates to:
  /// **'The host sees who is coming once you close it.'**
  String get guestsCloseHint;

  /// No description provided for @guestsCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the guest list?'**
  String get guestsCloseTitle;

  /// No description provided for @guestsCloseBody.
  ///
  /// In en, this message translates to:
  /// **'The event\'s host will see the names on it, but not their emails. You can\'t add or remove guests while it is closed. You can reopen it until the event starts.'**
  String get guestsCloseBody;

  /// No description provided for @guestsReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen the list'**
  String get guestsReopen;

  /// No description provided for @guestsReopenHint.
  ///
  /// In en, this message translates to:
  /// **'The host stops seeing the names until you close it again.'**
  String get guestsReopenHint;

  /// No description provided for @guestsReopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reopen the guest list?'**
  String get guestsReopenTitle;

  /// No description provided for @guestsReopenBody.
  ///
  /// In en, this message translates to:
  /// **'You can add and remove guests again. The host won\'t see the names until you close it.'**
  String get guestsReopenBody;

  /// No description provided for @guestsLockedByYou.
  ///
  /// In en, this message translates to:
  /// **'This guest list is closed. The host can see the names.'**
  String get guestsLockedByYou;

  /// No description provided for @guestsLockFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change the guest list. Try again.'**
  String get guestsLockFailed;

  /// No description provided for @guestsSaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Save all your guests before you close the list.'**
  String get guestsSaveFirst;

  /// No description provided for @guestsHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guestsHostTitle;

  /// No description provided for @guestsHostOpen.
  ///
  /// In en, this message translates to:
  /// **'The guest list is still open. You\'ll see the names once it is closed.'**
  String get guestsHostOpen;

  /// No description provided for @guestsCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get guestsCheckedIn;

  /// No description provided for @guestsComing.
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get guestsComing;

  /// No description provided for @guestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get guestsWaiting;

  /// No description provided for @guestsSaidYes.
  ///
  /// In en, this message translates to:
  /// **'Said yes, not signed up'**
  String get guestsSaidYes;

  /// No description provided for @guestsSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get guestsSendAgain;

  /// No description provided for @guestsSendAgainLabel.
  ///
  /// In en, this message translates to:
  /// **'Send the invitation to {name} again'**
  String guestsSendAgainLabel(String name);

  /// No description provided for @guestsSentAgain.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent again to {name}'**
  String guestsSentAgain(String name);

  /// No description provided for @guestsSendAgainFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it again. Try again.'**
  String get guestsSendAgainFailed;

  /// No description provided for @guestsNotComing.
  ///
  /// In en, this message translates to:
  /// **'Not coming'**
  String get guestsNotComing;

  /// No description provided for @guestsFull.
  ///
  /// In en, this message translates to:
  /// **'Your list is full: you booked for {capacity, plural, =1{1 guest} other{{capacity} guests}}.'**
  String guestsFull(int capacity);

  /// No description provided for @guestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No guests added yet'**
  String get guestsEmpty;

  /// No description provided for @guestsOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. You can do this later.'**
  String get guestsOptional;

  /// No description provided for @guestsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest added} other{{count} guests added}}'**
  String guestsAdded(int count);

  /// No description provided for @guestsOverBooked.
  ///
  /// In en, this message translates to:
  /// **'Your guest list has {count, plural, =1{1 person} other{{count} people}}. Remove some, or book for more guests.'**
  String guestsOverBooked(int count);

  /// No description provided for @guestsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving your guest list'**
  String get guestsSaving;

  /// No description provided for @guestsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest isn\'t saved yet} other{{count} guests aren\'t saved yet}}'**
  String guestsNotSaved(int count);

  /// No description provided for @whoTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can come?'**
  String get whoTitle;

  /// No description provided for @whoLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can come'**
  String get whoLabel;

  /// No description provided for @whoPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get whoPrivate;

  /// No description provided for @whoPrivateBody.
  ///
  /// In en, this message translates to:
  /// **'Only the people you add can see it.'**
  String get whoPrivateBody;

  /// No description provided for @whoPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get whoPublic;

  /// No description provided for @whoPublicBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone on FoxPassport will be able to find it and join for free.'**
  String get whoPublicBody;

  /// No description provided for @whoPublicValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Public, 1 open spot} other{Public, {count} open spots}}'**
  String whoPublicValue(int count);

  /// No description provided for @whoName.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get whoName;

  /// No description provided for @whoAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get whoAbout;

  /// No description provided for @whoSpots.
  ///
  /// In en, this message translates to:
  /// **'Open spots'**
  String get whoSpots;

  /// No description provided for @whoSpotsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {room}'**
  String whoSpotsUpTo(int room);

  /// No description provided for @whoSpotsUpToListed.
  ///
  /// In en, this message translates to:
  /// **'{listed, plural, =1{Up to {room}. Your listed guest keeps a place.} other{Up to {room}. Your {listed} listed guests keep theirs.}}'**
  String whoSpotsUpToListed(int room, int listed);

  /// No description provided for @whoFewerSpots.
  ///
  /// In en, this message translates to:
  /// **'Fewer open spots'**
  String get whoFewerSpots;

  /// No description provided for @whoMoreSpots.
  ///
  /// In en, this message translates to:
  /// **'More open spots'**
  String get whoMoreSpots;

  /// No description provided for @whoTooManySpots.
  ///
  /// In en, this message translates to:
  /// **'{room, plural, =1{Only 1 place is free. Lower the open spots, or book for more guests.} other{Only {room} places are free. Lower the open spots, or book for more guests.}}'**
  String whoTooManySpots(int room);

  /// No description provided for @whoNoRoom.
  ///
  /// In en, this message translates to:
  /// **'Your guest list takes every place. Remove someone, or book for more guests.'**
  String get whoNoRoom;

  /// No description provided for @whoSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving who can come'**
  String get whoSaving;

  /// No description provided for @whoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your event is still private: we couldn\'t save who can come'**
  String get whoNotSaved;

  /// No description provided for @publicEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Free events to join'**
  String get publicEventsTitle;

  /// No description provided for @publicEventsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get publicEventsFree;

  /// No description provided for @publicEventsFreeSpots.
  ///
  /// In en, this message translates to:
  /// **'Free · {count, plural, =1{1 spot left} other{{count} spots left}}'**
  String publicEventsFreeSpots(int count);

  /// No description provided for @publicEventsFreeFull.
  ///
  /// In en, this message translates to:
  /// **'Free · Full'**
  String get publicEventsFreeFull;

  /// No description provided for @publicEventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No free events here yet'**
  String get publicEventsEmptyTitle;

  /// No description provided for @publicEventsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When someone opens their event to the public, it shows up here.'**
  String get publicEventsEmptyBody;

  /// No description provided for @publicEventsLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load free events.'**
  String get publicEventsLoadError;

  /// No description provided for @publicEventHostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by'**
  String get publicEventHostedBy;

  /// No description provided for @publicEventAddressAfterJoin.
  ///
  /// In en, this message translates to:
  /// **'Full address after you join'**
  String get publicEventAddressAfterJoin;

  /// No description provided for @publicEventSpotsOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open spot left} other{{count} open spots left}}'**
  String publicEventSpotsOpen(int count);

  /// No description provided for @publicEventSpotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot left} other{{count} spots left}}'**
  String publicEventSpotsLeft(int count);

  /// No description provided for @publicEventAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get publicEventAbout;

  /// No description provided for @publicEventJoin.
  ///
  /// In en, this message translates to:
  /// **'Join event'**
  String get publicEventJoin;

  /// No description provided for @publicEventFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get publicEventFull;

  /// No description provided for @publicEventFullNotice.
  ///
  /// In en, this message translates to:
  /// **'All open spots are taken.'**
  String get publicEventFullNotice;

  /// No description provided for @publicEventFullHint.
  ///
  /// In en, this message translates to:
  /// **'A spot opens again if someone can\'t go.'**
  String get publicEventFullHint;

  /// No description provided for @publicEventSeeOthers.
  ///
  /// In en, this message translates to:
  /// **'See other events'**
  String get publicEventSeeOthers;

  /// No description provided for @publicEventGoingTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get publicEventGoingTitle;

  /// No description provided for @publicEventGoingBody.
  ///
  /// In en, this message translates to:
  /// **'Show this ticket at the door.'**
  String get publicEventGoingBody;

  /// No description provided for @publicEventTicketCode.
  ///
  /// In en, this message translates to:
  /// **'Ticket code {code}'**
  String publicEventTicketCode(String code);

  /// No description provided for @publicEventCantGo.
  ///
  /// In en, this message translates to:
  /// **'I can\'t go anymore'**
  String get publicEventCantGo;

  /// No description provided for @publicEventLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give up your spot?'**
  String get publicEventLeaveTitle;

  /// No description provided for @publicEventLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your ticket stops working and the spot opens for someone else.'**
  String get publicEventLeaveBody;

  /// No description provided for @publicEventLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Give up my spot'**
  String get publicEventLeaveConfirm;

  /// No description provided for @publicEventKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my spot'**
  String get publicEventKeep;

  /// No description provided for @publicEventLeft.
  ///
  /// In en, this message translates to:
  /// **'You gave up your spot.'**
  String get publicEventLeft;

  /// No description provided for @publicEventFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get publicEventFailed;

  /// No description provided for @publicEventGone.
  ///
  /// In en, this message translates to:
  /// **'This event isn\'t available any more.'**
  String get publicEventGone;

  /// No description provided for @peoplePublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get peoplePublic;

  /// No description provided for @peoplePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get peoplePrivate;

  /// No description provided for @peopleSpotsTaken.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {total} open spots taken'**
  String peopleSpotsTaken(int taken, int total);

  /// No description provided for @peopleMakePrivate.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get peopleMakePrivate;

  /// No description provided for @peopleMakePrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Make this event private?'**
  String get peopleMakePrivateTitle;

  /// No description provided for @peopleMakePrivateBody.
  ///
  /// In en, this message translates to:
  /// **'It will no longer show in free events, and nobody new can join.'**
  String get peopleMakePrivateBody;

  /// No description provided for @peopleMakePrivateAsk.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody has joined yet.} =1{We\'ll tell the 1 person who joined and ask if they still want to come. Their spot is held until they answer.} other{We\'ll tell the {count} people who joined and ask if they still want to come. Their spots are held until they answer.}}'**
  String peopleMakePrivateAsk(int count);

  /// No description provided for @peopleKeepPublic.
  ///
  /// In en, this message translates to:
  /// **'Keep public'**
  String get peopleKeepPublic;

  /// No description provided for @peopleMadePrivate.
  ///
  /// In en, this message translates to:
  /// **'Your event is private now.'**
  String get peopleMadePrivate;

  /// No description provided for @peopleChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change who can come. Try again.'**
  String get peopleChangeFailed;

  /// No description provided for @peoplePrivateAsked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Nobody new can join. We asked the 1 person who joined.} other{Nobody new can join. We asked the {count} who joined.}}'**
  String peoplePrivateAsked(int count);

  /// No description provided for @peopleJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'People who joined'**
  String get peopleJoinedTitle;

  /// No description provided for @peopleStaying.
  ///
  /// In en, this message translates to:
  /// **'Staying'**
  String get peopleStaying;

  /// No description provided for @peopleNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get peopleNoAnswer;

  /// No description provided for @peopleJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get peopleJoined;

  /// No description provided for @publicEventStillGoingTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you still want to come?'**
  String get publicEventStillGoingTitle;

  /// No description provided for @publicEventStillGoingBody.
  ///
  /// In en, this message translates to:
  /// **'This event is now private. Nobody new can join, but you still have a spot. If you don\'t answer, you keep it.'**
  String get publicEventStillGoingBody;

  /// No description provided for @publicEventKeepSpot.
  ///
  /// In en, this message translates to:
  /// **'Keep my spot'**
  String get publicEventKeepSpot;

  /// No description provided for @publicEventLeaveEvent.
  ///
  /// In en, this message translates to:
  /// **'Leave event'**
  String get publicEventLeaveEvent;

  /// No description provided for @publicEventStaying.
  ///
  /// In en, this message translates to:
  /// **'You\'re still going. Your ticket works as before.'**
  String get publicEventStaying;

  /// No description provided for @publicEventNowPrivate.
  ///
  /// In en, this message translates to:
  /// **'This event is now private. Your spot is still yours.'**
  String get publicEventNowPrivate;

  /// No description provided for @publicEventHouseRules.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get publicEventHouseRules;

  /// No description provided for @publicRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests to go public'**
  String get publicRequestsTitle;

  /// No description provided for @requestsLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your requests.'**
  String get requestsLoadError;

  /// No description provided for @publicRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests are waiting for you.'**
  String get publicRequestsEmpty;

  /// No description provided for @requestsFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String requestsFrom(String name);

  /// No description provided for @requestsAnswerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {when}'**
  String requestsAnswerBy(String when);

  /// No description provided for @requestsGone.
  ///
  /// In en, this message translates to:
  /// **'This request was already answered.'**
  String get requestsGone;

  /// No description provided for @requestsOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to open this event to the public'**
  String requestsOwnerTitle(String name);

  /// No description provided for @requestsFoxerTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to open your package event to the public'**
  String requestsFoxerTitle(String name);

  /// No description provided for @requestsOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} pays, and it goes public, only after you agree.'**
  String requestsOwnerBody(String name);

  /// No description provided for @requestsFoxerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} pays only after you and the venue owner agree.'**
  String requestsFoxerBody(String name);

  /// No description provided for @requestsBookedGuests.
  ///
  /// In en, this message translates to:
  /// **'Booked guests'**
  String get requestsBookedGuests;

  /// No description provided for @requestsOpenToPublic.
  ///
  /// In en, this message translates to:
  /// **'Open to the public'**
  String get requestsOpenToPublic;

  /// No description provided for @requestsSpots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot} other{{count} spots}}'**
  String requestsSpots(int count);

  /// No description provided for @requestsPriceToJoin.
  ///
  /// In en, this message translates to:
  /// **'Price to join'**
  String get requestsPriceToJoin;

  /// No description provided for @requestsAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree to these terms'**
  String get requestsAgree;

  /// No description provided for @requestsChangeTerms.
  ///
  /// In en, this message translates to:
  /// **'Change terms'**
  String get requestsChangeTerms;

  /// No description provided for @requestsDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get requestsDecline;

  /// No description provided for @requestsDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline the public event?'**
  String get requestsDeclineTitle;

  /// No description provided for @requestsDeclineReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get requestsDeclineReason;

  /// No description provided for @requestsDeclineHint.
  ///
  /// In en, this message translates to:
  /// **'The host sees this. Their booking stays, as a private event.'**
  String get requestsDeclineHint;

  /// No description provided for @requestsAgreed.
  ///
  /// In en, this message translates to:
  /// **'You agreed.'**
  String get requestsAgreed;

  /// No description provided for @requestsDeclined.
  ///
  /// In en, this message translates to:
  /// **'You declined.'**
  String get requestsDeclined;

  /// No description provided for @requestsFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get requestsFailed;

  /// No description provided for @requestsYourTerms.
  ///
  /// In en, this message translates to:
  /// **'Your terms'**
  String get requestsYourTerms;

  /// No description provided for @requestsYourTermsBody.
  ///
  /// In en, this message translates to:
  /// **'{name} can accept them before paying.'**
  String requestsYourTermsBody(String name);

  /// No description provided for @requestsMostSpots.
  ///
  /// In en, this message translates to:
  /// **'Most open spots'**
  String get requestsMostSpots;

  /// No description provided for @requestsAskedFor.
  ///
  /// In en, this message translates to:
  /// **'{name} asked for {count}'**
  String requestsAskedFor(String name, int count);

  /// No description provided for @requestsFewerSpots.
  ///
  /// In en, this message translates to:
  /// **'Fewer open spots'**
  String get requestsFewerSpots;

  /// No description provided for @requestsMoreSpots.
  ///
  /// In en, this message translates to:
  /// **'More open spots'**
  String get requestsMoreSpots;

  /// No description provided for @requestsRulesHint.
  ///
  /// In en, this message translates to:
  /// **'People who join will see these rules.'**
  String get requestsRulesHint;

  /// No description provided for @requestsSendTerms.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String requestsSendTerms(String name);

  /// No description provided for @requestsTermsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}.'**
  String requestsTermsSent(String name);

  /// No description provided for @agreementSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get agreementSendRequest;

  /// No description provided for @agreementSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your request. Try again.'**
  String get agreementSendFailed;

  /// No description provided for @agreementLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load where your request stands.'**
  String get agreementLoadError;

  /// No description provided for @agreementFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get agreementFailed;

  /// No description provided for @agreementSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get agreementSent;

  /// No description provided for @agreementSentBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the venue to agree to a public event.'**
  String get agreementSentBody;

  /// No description provided for @agreementWaitingAll.
  ///
  /// In en, this message translates to:
  /// **'Waiting for everyone to agree'**
  String get agreementWaitingAll;

  /// No description provided for @agreementWaitingAllBody.
  ///
  /// In en, this message translates to:
  /// **'For a package, the venue and your host must both say yes before you pay.'**
  String get agreementWaitingAllBody;

  /// No description provided for @agreementDateHeld.
  ///
  /// In en, this message translates to:
  /// **'Your date is held'**
  String get agreementDateHeld;

  /// No description provided for @agreementDateHeldBody.
  ///
  /// In en, this message translates to:
  /// **'Nobody else can book it while you wait.'**
  String get agreementDateHeldBody;

  /// No description provided for @agreementPayAfter.
  ///
  /// In en, this message translates to:
  /// **'Pay only after everyone agrees'**
  String get agreementPayAfter;

  /// No description provided for @agreementPayAfterBody.
  ///
  /// In en, this message translates to:
  /// **'If they decline or don\'t answer, nothing is charged.'**
  String get agreementPayAfterBody;

  /// No description provided for @agreementBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get agreementBackHome;

  /// No description provided for @agreementBookPrivateInstead.
  ///
  /// In en, this message translates to:
  /// **'Book as private instead'**
  String get agreementBookPrivateInstead;

  /// No description provided for @agreementBookPrivate.
  ///
  /// In en, this message translates to:
  /// **'Book as private'**
  String get agreementBookPrivate;

  /// No description provided for @agreementOwnerChanged.
  ///
  /// In en, this message translates to:
  /// **'The venue changed the terms'**
  String get agreementOwnerChanged;

  /// No description provided for @agreementFoxerChanged.
  ///
  /// In en, this message translates to:
  /// **'Your host changed the terms'**
  String get agreementFoxerChanged;

  /// No description provided for @agreementChangedBody.
  ///
  /// In en, this message translates to:
  /// **'Accept them, then pay to go public.'**
  String get agreementChangedBody;

  /// No description provided for @agreementOpenSpots.
  ///
  /// In en, this message translates to:
  /// **'Open spots'**
  String get agreementOpenSpots;

  /// No description provided for @agreementHeldNoCharge.
  ///
  /// In en, this message translates to:
  /// **'Your date is held while you decide. You haven\'t been charged.'**
  String get agreementHeldNoCharge;

  /// No description provided for @agreementAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Accept terms'**
  String get agreementAcceptTerms;

  /// No description provided for @agreementAgreed.
  ///
  /// In en, this message translates to:
  /// **'You all agreed'**
  String get agreementAgreed;

  /// No description provided for @agreementAgreedBody.
  ///
  /// In en, this message translates to:
  /// **'Pay to confirm your booking. Your event goes public right after.'**
  String get agreementAgreedBody;

  /// No description provided for @agreementWhatAgreed.
  ///
  /// In en, this message translates to:
  /// **'What you agreed'**
  String get agreementWhatAgreed;

  /// No description provided for @agreementTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get agreementTotal;

  /// No description provided for @agreementPayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {when} or your booking is cancelled. After you pay, the venue\'s cancellation rules apply.'**
  String agreementPayBy(String when);

  /// No description provided for @agreementContinuePay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get agreementContinuePay;

  /// No description provided for @agreementPaid.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked.'**
  String get agreementPaid;

  /// No description provided for @agreementBooked.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked'**
  String get agreementBooked;

  /// No description provided for @agreementBookedBody.
  ///
  /// In en, this message translates to:
  /// **'Your event is public now. Your ticket is in the Bookings tab.'**
  String get agreementBookedBody;

  /// No description provided for @agreementWhoCanCome.
  ///
  /// In en, this message translates to:
  /// **'Who can come'**
  String get agreementWhoCanCome;

  /// No description provided for @agreementViewTicket.
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get agreementViewTicket;

  /// No description provided for @agreementDeclined.
  ///
  /// In en, this message translates to:
  /// **'Your public event was declined'**
  String get agreementDeclined;

  /// No description provided for @agreementNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer came in time'**
  String get agreementNoAnswer;

  /// No description provided for @agreementNotCharged.
  ///
  /// In en, this message translates to:
  /// **'You were not charged.'**
  String get agreementNotCharged;

  /// No description provided for @agreementStaysPrivate.
  ///
  /// In en, this message translates to:
  /// **'Your booking stays, as a private event.'**
  String get agreementStaysPrivate;

  /// No description provided for @agreementReason.
  ///
  /// In en, this message translates to:
  /// **'Their reason'**
  String get agreementReason;

  /// No description provided for @agreementCanBookPrivate.
  ///
  /// In en, this message translates to:
  /// **'You can still book it as a private event and add people to your guest list.'**
  String get agreementCanBookPrivate;

  /// No description provided for @agreementCanAskAgain.
  ///
  /// In en, this message translates to:
  /// **'You can book it as a private event if the date is still free, or ask again.'**
  String get agreementCanAskAgain;

  /// No description provided for @agreementAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get agreementAskAgain;

  /// No description provided for @agreementFindVenue.
  ///
  /// In en, this message translates to:
  /// **'Find another venue'**
  String get agreementFindVenue;

  /// No description provided for @agreementNone.
  ///
  /// In en, this message translates to:
  /// **'This booking isn\'t waiting on anyone.'**
  String get agreementNone;

  /// No description provided for @agreementVenueOwner.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get agreementVenueOwner;

  /// No description provided for @agreementEventFoxer.
  ///
  /// In en, this message translates to:
  /// **'Your host'**
  String get agreementEventFoxer;

  /// No description provided for @agreementPartyAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get agreementPartyAgreed;

  /// No description provided for @agreementPartyChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed the terms'**
  String get agreementPartyChanged;

  /// No description provided for @agreementPartyDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get agreementPartyDeclined;

  /// No description provided for @agreementPartyNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t answer'**
  String get agreementPartyNoAnswer;

  /// No description provided for @agreementPartyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get agreementPartyWaiting;

  /// No description provided for @agreementPartyWaitingUntil.
  ///
  /// In en, this message translates to:
  /// **'Waiting, until {when}'**
  String agreementPartyWaitingUntil(String when);

  /// No description provided for @publicEventsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search free events'**
  String get publicEventsSearchHint;

  /// No description provided for @publicEventsAnyCity.
  ///
  /// In en, this message translates to:
  /// **'Any city'**
  String get publicEventsAnyCity;

  /// No description provided for @publicEventsCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Which city?'**
  String get publicEventsCityTitle;

  /// No description provided for @publicEventsCityHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Davao City'**
  String get publicEventsCityHint;

  /// No description provided for @publicEventsCityAny.
  ///
  /// In en, this message translates to:
  /// **'Any city'**
  String get publicEventsCityAny;

  /// No description provided for @publicEventsCityApply.
  ///
  /// In en, this message translates to:
  /// **'Show events'**
  String get publicEventsCityApply;

  /// No description provided for @publicEventsAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get publicEventsAnyTime;

  /// No description provided for @publicEventsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get publicEventsThisWeek;

  /// No description provided for @publicEventsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get publicEventsThisMonth;

  /// No description provided for @publicEventsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No free events match'**
  String get publicEventsNoMatchTitle;

  /// No description provided for @publicEventsNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words, another city or more days.'**
  String get publicEventsNoMatchBody;

  /// No description provided for @publicEventLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Event link copied.'**
  String get publicEventLinkCopied;

  /// No description provided for @publicEventShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get publicEventShare;

  /// No description provided for @publicEventReport.
  ///
  /// In en, this message translates to:
  /// **'Report this event'**
  String get publicEventReport;

  /// No description provided for @publicEventReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this event'**
  String get publicEventReportTitle;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or a scam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe or harmful'**
  String get reportReasonUnsafe;

  /// No description provided for @reportReasonMisleading.
  ///
  /// In en, this message translates to:
  /// **'Misleading details'**
  String get reportReasonMisleading;

  /// No description provided for @peopleLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person left} other{{count} people left}}'**
  String peopleLeft(int count);

  /// No description provided for @agreementDecideBy.
  ///
  /// In en, this message translates to:
  /// **'Book it as private or ask again by {when}, or the booking is cancelled.'**
  String agreementDecideBy(String when);

  /// No description provided for @invitationInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'{host} invited you'**
  String invitationInvitedBy(String host);

  /// No description provided for @invitationTagGoing.
  ///
  /// In en, this message translates to:
  /// **'Going · FoxPassport'**
  String get invitationTagGoing;

  /// No description provided for @invitationTagAdmit.
  ///
  /// In en, this message translates to:
  /// **'Admit one · FoxPassport'**
  String get invitationTagAdmit;

  /// No description provided for @invitationInvitedYou.
  ///
  /// In en, this message translates to:
  /// **'You\'re invited'**
  String get invitationInvitedYou;

  /// No description provided for @invitationGoing.
  ///
  /// In en, this message translates to:
  /// **'I\'m going'**
  String get invitationGoing;

  /// No description provided for @invitationDecline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make it'**
  String get invitationDecline;

  /// No description provided for @invitationAddressAfterYes.
  ///
  /// In en, this message translates to:
  /// **'Exact address once you say yes'**
  String get invitationAddressAfterYes;

  /// No description provided for @invitationAddressSignIn.
  ///
  /// In en, this message translates to:
  /// **'The exact address is private. Sign in with the account that holds this invitation to see it.'**
  String get invitationAddressSignIn;

  /// No description provided for @invitationSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the address'**
  String get invitationSignInButton;

  /// No description provided for @invitationAddressLink.
  ///
  /// In en, this message translates to:
  /// **'The exact address is private. Link this invitation to your account to see it.'**
  String get invitationAddressLink;

  /// No description provided for @invitationLinkBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already said yes, so there\'s nothing to answer again. Linking makes this invitation yours, with its QR pass.'**
  String get invitationLinkBody;

  /// No description provided for @invitationLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Link to my account'**
  String get invitationLinkButton;

  /// No description provided for @invitationLinked.
  ///
  /// In en, this message translates to:
  /// **'This invitation is in your account now.'**
  String get invitationLinked;

  /// No description provided for @invitationLinkRefused.
  ///
  /// In en, this message translates to:
  /// **'This invitation can\'t be linked to this account. Check that the account\'s email is verified, or sign in with another one.'**
  String get invitationLinkRefused;

  /// No description provided for @invitationAskHost.
  ///
  /// In en, this message translates to:
  /// **'Ask the host'**
  String get invitationAskHost;

  /// No description provided for @invitationAskedHost.
  ///
  /// In en, this message translates to:
  /// **'We asked the host to approve your account.'**
  String get invitationAskedHost;

  /// No description provided for @invitationNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'This invitation was sent to a different email, so the host has to approve your account first.'**
  String get invitationNeedsApproval;

  /// No description provided for @invitationPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'We asked the host to approve your account. The rest shows here once they do.'**
  String get invitationPendingApproval;

  /// No description provided for @invitationApprovalDeclined.
  ///
  /// In en, this message translates to:
  /// **'The host didn\'t approve this account. Sign in with the email that was invited, or ask the host for a new invitation.'**
  String get invitationApprovalDeclined;

  /// No description provided for @invitationAddressIsPrivate.
  ///
  /// In en, this message translates to:
  /// **'The exact address is private.'**
  String get invitationAddressIsPrivate;

  /// No description provided for @invitationAddressPrivate.
  ///
  /// In en, this message translates to:
  /// **'The exact address is private. {note}'**
  String invitationAddressPrivate(String note);

  /// No description provided for @claimTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this {guest}?'**
  String claimTitle(String guest);

  /// No description provided for @claimBody.
  ///
  /// In en, this message translates to:
  /// **'{who} opened this invitation with a different email. If you approve, this account takes {guest}\'s place and sees the event\'s address. Not sure? Ask your guest first.'**
  String claimBody(String who, String guest);

  /// No description provided for @claimApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get claimApprove;

  /// No description provided for @claimDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get claimDecline;

  /// No description provided for @claimApproved.
  ///
  /// In en, this message translates to:
  /// **'{who} now has {guest}\'s invitation.'**
  String claimApproved(String who, String guest);

  /// No description provided for @claimDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined. The invitation is still open for your guest.'**
  String get claimDeclined;

  /// No description provided for @claimFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Try again.'**
  String get claimFailed;

  /// No description provided for @invitationLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t link the invitation. Try again.'**
  String get invitationLinkFailed;

  /// No description provided for @invitationDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get invitationDate;

  /// No description provided for @invitationTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get invitationTime;

  /// No description provided for @invitationWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get invitationWhere;

  /// No description provided for @invitationOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get invitationOpenMaps;

  /// No description provided for @invitationYoureGoing.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get invitationYoureGoing;

  /// No description provided for @invitationYoureGoingBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let {host} know you\'re coming.'**
  String invitationYoureGoingBody(String host);

  /// No description provided for @invitationNotGoing.
  ///
  /// In en, this message translates to:
  /// **'We let {host} know'**
  String invitationNotGoing(String host);

  /// No description provided for @invitationNotGoingTheHost.
  ///
  /// In en, this message translates to:
  /// **'We let the host know'**
  String get invitationNotGoingTheHost;

  /// No description provided for @invitationChangedMind.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind?'**
  String get invitationChangedMind;

  /// No description provided for @invitationChangeToGoing.
  ///
  /// In en, this message translates to:
  /// **'I\'m going after all'**
  String get invitationChangeToGoing;

  /// No description provided for @invitationChangeToNotGoing.
  ///
  /// In en, this message translates to:
  /// **'I can\'t make it after all'**
  String get invitationChangeToNotGoing;

  /// No description provided for @invitationStampGoing.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get invitationStampGoing;

  /// No description provided for @invitationStampNotGoing.
  ///
  /// In en, this message translates to:
  /// **'Not going'**
  String get invitationStampNotGoing;

  /// No description provided for @invitationStampEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get invitationStampEntry;

  /// No description provided for @invitationStampDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get invitationStampDeclined;

  /// No description provided for @invitationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This invitation link doesn\'t work any more. Ask the host to send it again.'**
  String get invitationNotFound;

  /// No description provided for @invitationStarted.
  ///
  /// In en, this message translates to:
  /// **'This event has already started.'**
  String get invitationStarted;

  /// No description provided for @invitationCancelled.
  ///
  /// In en, this message translates to:
  /// **'This event was cancelled.'**
  String get invitationCancelled;

  /// No description provided for @invitationSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your answer. Try again.'**
  String get invitationSendFailed;

  /// No description provided for @invitationSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up with {email} to get your pass'**
  String invitationSignUp(String email);

  /// No description provided for @invitationSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create your free account'**
  String get invitationSignUpButton;

  /// No description provided for @invitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get invitedTitle;

  /// No description provided for @invitedPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Past invitations'**
  String get invitedPastTitle;

  /// No description provided for @invitedUnnamed.
  ///
  /// In en, this message translates to:
  /// **'An event'**
  String get invitedUnnamed;

  /// No description provided for @invitedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your invitations.'**
  String get invitedLoadFailed;

  /// No description provided for @invitedShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get invitedShowMore;

  /// No description provided for @invitedAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get invitedAnswer;

  /// No description provided for @invitedShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show my QR'**
  String get invitedShowQr;

  /// No description provided for @invitedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your answer'**
  String get invitedWaiting;

  /// No description provided for @invitedDeclined.
  ///
  /// In en, this message translates to:
  /// **'You can\'t make it'**
  String get invitedDeclined;

  /// No description provided for @invitedCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get invitedCheckedIn;

  /// No description provided for @invitedAwaitingHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host'**
  String get invitedAwaitingHost;

  /// No description provided for @invitedAwaitingNote.
  ///
  /// In en, this message translates to:
  /// **'The invitation was sent to a different email, so the host has to approve your account.'**
  String get invitedAwaitingNote;

  /// No description provided for @invitedHostDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get invitedHostDeclined;

  /// No description provided for @invitedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get invitedCancelled;

  /// No description provided for @invitedPastNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'You didn\'t answer'**
  String get invitedPastNoAnswer;

  /// No description provided for @invitedPastYes.
  ///
  /// In en, this message translates to:
  /// **'You said yes'**
  String get invitedPastYes;

  /// No description provided for @invitedPastNo.
  ///
  /// In en, this message translates to:
  /// **'You said no'**
  String get invitedPastNo;

  /// No description provided for @guestQrFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your QR.'**
  String get guestQrFailed;

  /// No description provided for @invitationPassReady.
  ///
  /// In en, this message translates to:
  /// **'Your pass is in FoxPassport'**
  String get invitationPassReady;

  /// No description provided for @eventChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get eventChatTitle;

  /// No description provided for @eventChatBody.
  ///
  /// In en, this message translates to:
  /// **'Talk with everyone who is going. Guests send voice messages; the event\'s Foxers can also type.'**
  String get eventChatBody;

  /// No description provided for @eventChatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open group chat'**
  String get eventChatOpen;

  /// No description provided for @eventChatVoiceOnly.
  ///
  /// In en, this message translates to:
  /// **'Voice only'**
  String get eventChatVoiceOnly;

  /// No description provided for @eventChatCloses.
  ///
  /// In en, this message translates to:
  /// **'This chat closes when the event ends.'**
  String get eventChatCloses;

  /// No description provided for @eventChatPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get eventChatPinned;

  /// No description provided for @eventChatPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get eventChatPin;

  /// No description provided for @eventChatUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get eventChatUnpin;

  /// No description provided for @eventChatAdminsOnlyBar.
  ///
  /// In en, this message translates to:
  /// **'Only the event\'s Foxers can send right now.'**
  String get eventChatAdminsOnlyBar;

  /// No description provided for @eventChatAdminsOnlyNotSent.
  ///
  /// In en, this message translates to:
  /// **'A Foxer turned on \"Only Foxers can send\", so your message wasn\'t sent.'**
  String get eventChatAdminsOnlyNotSent;

  /// No description provided for @eventChatMembers.
  ///
  /// In en, this message translates to:
  /// **'People in this chat'**
  String get eventChatMembers;

  /// No description provided for @eventChatMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Who is going, and the event\'s Foxers'**
  String get eventChatMembersHint;

  /// No description provided for @eventChatAdminsOnlyTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Only Foxers can send'**
  String get eventChatAdminsOnlyTurnOn;

  /// No description provided for @eventChatAdminsOnlyTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Let everyone send'**
  String get eventChatAdminsOnlyTurnOff;

  /// No description provided for @eventChatAdminsOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Guests can still listen and react.'**
  String get eventChatAdminsOnlyHint;

  /// No description provided for @eventChatTextFoxers.
  ///
  /// In en, this message translates to:
  /// **'Text the Foxers'**
  String get eventChatTextFoxers;

  /// No description provided for @eventChatTextFoxersHint.
  ///
  /// In en, this message translates to:
  /// **'Only the event\'s Foxers see this.'**
  String get eventChatTextFoxersHint;

  /// No description provided for @foxerChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Foxers chats'**
  String get foxerChatsTitle;

  /// No description provided for @foxerChatsHint.
  ///
  /// In en, this message translates to:
  /// **'Chats for this event\'s Foxers only'**
  String get foxerChatsHint;

  /// No description provided for @foxerChatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Foxers chats yet. Start one for part of the team.'**
  String get foxerChatsEmpty;

  /// No description provided for @foxerChatNew.
  ///
  /// In en, this message translates to:
  /// **'New Foxers chat'**
  String get foxerChatNew;

  /// No description provided for @foxerChatName.
  ///
  /// In en, this message translates to:
  /// **'Chat name'**
  String get foxerChatName;

  /// No description provided for @foxerChatPeople.
  ///
  /// In en, this message translates to:
  /// **'Who\'s in it'**
  String get foxerChatPeople;

  /// No description provided for @foxerChatStart.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get foxerChatStart;

  /// No description provided for @foxerChatAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Foxers'**
  String get foxerChatAdd;

  /// No description provided for @foxerChatAddDone.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get foxerChatAddDone;

  /// No description provided for @foxerChatNoneToAdd.
  ///
  /// In en, this message translates to:
  /// **'Every Foxer of this event is already in this chat.'**
  String get foxerChatNoneToAdd;

  /// No description provided for @foxerChatClosed.
  ///
  /// In en, this message translates to:
  /// **'The event is over. This chat is read-only.'**
  String get foxerChatClosed;

  /// No description provided for @groupReadOnlyBar.
  ///
  /// In en, this message translates to:
  /// **'Group chats are for Foxers now. You can still read this chat or leave it.'**
  String get groupReadOnlyBar;

  /// No description provided for @groupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get groupLeave;

  /// No description provided for @groupLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this group? You won\'t see its messages again.'**
  String get groupLeaveConfirm;

  /// No description provided for @foxerChatClosedTag.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get foxerChatClosedTag;

  /// No description provided for @foxerChatRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Started this chat'**
  String get foxerChatRoleOwner;

  /// No description provided for @foxerChatRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get foxerChatRoleAdmin;

  /// No description provided for @foxerChatRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Take {name} out of this chat?'**
  String foxerChatRemoveConfirm(String name);

  /// No description provided for @foxerKindOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get foxerKindOrganizer;

  /// No description provided for @foxerKindTeam.
  ///
  /// In en, this message translates to:
  /// **'Organizer team'**
  String get foxerKindTeam;

  /// No description provided for @foxerKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get foxerKindVenue;

  /// No description provided for @foxerKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get foxerKindService;

  /// No description provided for @foxerKindAsset.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get foxerKindAsset;

  /// No description provided for @eventChatRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get eventChatRoleOwner;

  /// No description provided for @eventChatRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Foxer'**
  String get eventChatRoleAdmin;

  /// No description provided for @eventChatRemove.
  ///
  /// In en, this message translates to:
  /// **'Take out of chat'**
  String get eventChatRemove;

  /// No description provided for @eventChatRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Take {name} out of this chat? They stay on the guest list.'**
  String eventChatRemoveConfirm(String name);

  /// No description provided for @eventChatRecord.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get eventChatRecord;

  /// No description provided for @eventChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Everyone going joins here as they accept or join. Send the first voice message.'**
  String get eventChatEmpty;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get chatEmpty;

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @republicSendNoteLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Your note wasn\'t sent: chats between citizens are voice only.'**
  String get republicSendNoteLeftOut;

  /// No description provided for @voicePlay.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get voicePlay;

  /// No description provided for @voicePause.
  ///
  /// In en, this message translates to:
  /// **'Pause voice message'**
  String get voicePause;

  /// No description provided for @voicePlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play that voice message.'**
  String get voicePlayFailed;

  /// No description provided for @voiceRecord.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get voiceRecord;

  /// No description provided for @voiceTapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get voiceTapToRecord;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get voiceRecording;

  /// No description provided for @voiceSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get voiceSend;

  /// No description provided for @voiceMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record a voice message.'**
  String get voiceMicDenied;

  /// No description provided for @voiceRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t record that. Try again.'**
  String get voiceRecordFailed;

  /// No description provided for @voiceSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your voice message. Try again.'**
  String get voiceSendFailed;

  /// No description provided for @voiceLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 voice message left} other{{count} voice messages left}}'**
  String voiceLeft(int count);

  /// No description provided for @voiceStoppedByYou.
  ///
  /// In en, this message translates to:
  /// **'You stopped paying for this chat.'**
  String get voiceStoppedByYou;

  /// No description provided for @voiceWaitForPayer.
  ///
  /// In en, this message translates to:
  /// **'{name} is paying. You can reply after their first message.'**
  String voiceWaitForPayer(String name);

  /// No description provided for @voicePayerStopped.
  ///
  /// In en, this message translates to:
  /// **'{name} stopped paying for this chat.'**
  String voicePayerStopped(String name);

  /// No description provided for @voicePayerEmpty.
  ///
  /// In en, this message translates to:
  /// **'{name} has no messages left.'**
  String voicePayerEmpty(String name);

  /// No description provided for @voicePayerPaying.
  ///
  /// In en, this message translates to:
  /// **'{name} is paying for this chat.'**
  String voicePayerPaying(String name);

  /// No description provided for @voiceStopPaying.
  ///
  /// In en, this message translates to:
  /// **'Stop paying'**
  String get voiceStopPaying;

  /// No description provided for @voiceResumePaying.
  ///
  /// In en, this message translates to:
  /// **'Resume paying'**
  String get voiceResumePaying;

  /// No description provided for @voiceGetMore.
  ///
  /// In en, this message translates to:
  /// **'Get more'**
  String get voiceGetMore;

  /// No description provided for @voiceGetMessages.
  ///
  /// In en, this message translates to:
  /// **'Get messages'**
  String get voiceGetMessages;

  /// No description provided for @voicePayInstead.
  ///
  /// In en, this message translates to:
  /// **'Pay instead'**
  String get voicePayInstead;

  /// No description provided for @voiceActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get voiceActionFailed;

  /// No description provided for @voiceShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice messages'**
  String get voiceShopTitle;

  /// No description provided for @voiceShopBalance.
  ///
  /// In en, this message translates to:
  /// **'You have {messages} voice messages and {tokens} Tokens.'**
  String voiceShopBalance(int messages, int tokens);

  /// No description provided for @voiceShopPackage.
  ///
  /// In en, this message translates to:
  /// **'{count} messages'**
  String voiceShopPackage(int count);

  /// No description provided for @voiceShopTokens.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens'**
  String voiceShopTokens(int count);

  /// No description provided for @voiceWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 voice message left} other{You have {count} voice messages left}}'**
  String voiceWalletLeft(int count);

  /// No description provided for @voiceWalletLow.
  ///
  /// In en, this message translates to:
  /// **'Running low. Get a package to keep talking.'**
  String get voiceWalletLow;

  /// No description provided for @voiceWalletEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re out of voice messages. Get a package to keep talking.'**
  String get voiceWalletEmpty;

  /// No description provided for @voiceWalletTokens.
  ///
  /// In en, this message translates to:
  /// **'You have {tokens} Tokens.'**
  String voiceWalletTokens(int tokens);

  /// No description provided for @voiceWalletPesos.
  ///
  /// In en, this message translates to:
  /// **'₱{price}'**
  String voiceWalletPesos(num price);

  /// No description provided for @voiceWalletShow.
  ///
  /// In en, this message translates to:
  /// **'Show packages'**
  String get voiceWalletShow;

  /// No description provided for @voiceWalletHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get voiceWalletHide;

  /// No description provided for @voiceWalletTopUp.
  ///
  /// In en, this message translates to:
  /// **'Or top up Tokens with money'**
  String get voiceWalletTopUp;

  /// No description provided for @voiceWalletPayOpened.
  ///
  /// In en, this message translates to:
  /// **'Finish paying on the page that opened. Your balance updates when you come back.'**
  String get voiceWalletPayOpened;

  /// No description provided for @voiceWalletPayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the payment. Try again.'**
  String get voiceWalletPayFailed;

  /// No description provided for @voiceWalletNeedTokens.
  ///
  /// In en, this message translates to:
  /// **'Not enough Tokens for a package yet. Earn more by completing challenges.'**
  String get voiceWalletNeedTokens;

  /// No description provided for @voiceShopNotOnSale.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t on sale yet.'**
  String get voiceShopNotOnSale;

  /// No description provided for @voiceShopLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the packages.'**
  String get voiceShopLoadFailed;

  /// No description provided for @voiceShopBought.
  ///
  /// In en, this message translates to:
  /// **'{count} voice messages added.'**
  String voiceShopBought(int count);

  /// No description provided for @voiceShopHistory.
  ///
  /// In en, this message translates to:
  /// **'Your purchases'**
  String get voiceShopHistory;

  /// No description provided for @voiceShopTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up Tokens'**
  String get voiceShopTopUp;

  /// No description provided for @voiceShopCardNote.
  ///
  /// In en, this message translates to:
  /// **'Test build: pay with a Stripe test card. No real money moves.'**
  String get voiceShopCardNote;

  /// No description provided for @voiceShopPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Your balance updates in a moment.'**
  String get voiceShopPaid;

  /// No description provided for @voiceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice note, {length}'**
  String voiceNoteLabel(String length);

  /// No description provided for @voiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed {speed}'**
  String voiceSpeed(String speed);

  /// No description provided for @voiceTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get voiceTranscript;

  /// No description provided for @voiceTranscriptPending.
  ///
  /// In en, this message translates to:
  /// **'Transcript not ready yet'**
  String get voiceTranscriptPending;

  /// No description provided for @voiceShowTranscript.
  ///
  /// In en, this message translates to:
  /// **'Show transcript'**
  String get voiceShowTranscript;

  /// No description provided for @voiceQuoted.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String voiceQuoted(String text);

  /// No description provided for @voiceHoldToRecord.
  ///
  /// In en, this message translates to:
  /// **'Hold to record a voice note'**
  String get voiceHoldToRecord;

  /// No description provided for @voiceHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the mic to record. Release to send, slide left to cancel.'**
  String get voiceHoldHint;

  /// No description provided for @voicePrivateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private voice'**
  String get voicePrivateSubtitle;

  /// No description provided for @voiceChatBanner.
  ///
  /// In en, this message translates to:
  /// **'Voice only between Citizens. Never send money to someone you met here.'**
  String get voiceChatBanner;

  /// No description provided for @voiceChatAcceptedYours.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request'**
  String voiceChatAcceptedYours(String name);

  /// No description provided for @voiceChatAcceptedMine.
  ///
  /// In en, this message translates to:
  /// **'You accepted {name}’s request'**
  String voiceChatAcceptedMine(String name);

  /// No description provided for @voiceChatTapToTalk.
  ///
  /// In en, this message translates to:
  /// **'Tap to talk'**
  String get voiceChatTapToTalk;

  /// No description provided for @voiceChatNoText.
  ///
  /// In en, this message translates to:
  /// **'Or hold the mic. No text here, notes up to 30 s.'**
  String get voiceChatNoText;

  /// No description provided for @voiceHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get voiceHeard;

  /// No description provided for @commentsRecordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record a voice comment'**
  String get commentsRecordVoice;

  /// No description provided for @commentsSendVoice.
  ///
  /// In en, this message translates to:
  /// **'Send voice comment'**
  String get commentsSendVoice;

  /// No description provided for @commentsDiscardVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard voice comment?'**
  String get commentsDiscardVoiceTitle;

  /// No description provided for @commentsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commentsDiscard;

  /// No description provided for @commentsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get commentsKeep;

  /// No description provided for @commentsEmptyVoice.
  ///
  /// In en, this message translates to:
  /// **'Type below, or tap the mic to say it'**
  String get commentsEmptyVoice;

  /// No description provided for @commentsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Be the first to say something'**
  String get commentsEmptyText;

  /// No description provided for @voiceRecordingAt.
  ///
  /// In en, this message translates to:
  /// **'Recording, {time}'**
  String voiceRecordingAt(String time);

  /// No description provided for @voiceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get voiceDelete;

  /// No description provided for @voiceSlideToCancel.
  ///
  /// In en, this message translates to:
  /// **'Slide left to cancel'**
  String get voiceSlideToCancel;

  /// No description provided for @commentsPinnedByCreator.
  ///
  /// In en, this message translates to:
  /// **'Pinned by creator'**
  String get commentsPinnedByCreator;

  /// No description provided for @commentsLikedByCreator.
  ///
  /// In en, this message translates to:
  /// **'Liked by creator'**
  String get commentsLikedByCreator;

  /// No description provided for @commentsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String commentsFilterAll(int count);

  /// No description provided for @commentsFilterVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice {count}'**
  String commentsFilterVoice(int count);

  /// No description provided for @commentsFilterText.
  ///
  /// In en, this message translates to:
  /// **'Text {count}'**
  String commentsFilterText(int count);

  /// No description provided for @voiceAdultVerified.
  ///
  /// In en, this message translates to:
  /// **'18+ verified'**
  String get voiceAdultVerified;

  /// No description provided for @voiceViewPassport.
  ///
  /// In en, this message translates to:
  /// **'View Passport'**
  String get voiceViewPassport;

  /// No description provided for @voiceMoreFor.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String voiceMoreFor(String name);

  /// No description provided for @voiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Voice intro'**
  String get voiceIntro;

  /// No description provided for @voiceBothGoing.
  ///
  /// In en, this message translates to:
  /// **'You’re both going to {event}'**
  String voiceBothGoing(String event);

  /// No description provided for @voiceFriendsInCommon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend in common} other{{count} friends in common}}'**
  String voiceFriendsInCommon(int count);

  /// No description provided for @voiceAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String voiceAnd(String first, String last);

  /// No description provided for @voicePrivateButton.
  ///
  /// In en, this message translates to:
  /// **'Private voice · {price}'**
  String voicePrivateButton(int price);

  /// No description provided for @voiceCardFootnote.
  ///
  /// In en, this message translates to:
  /// **'{name} allows voice requests from adults with a verified age, and chooses whether to accept.'**
  String voiceCardFootnote(String name);

  /// No description provided for @voiceNeedVerifiedMe.
  ///
  /// In en, this message translates to:
  /// **'Private voice is for adults with a verified age. Verify your ID in Profile to send a request.'**
  String get voiceNeedVerifiedMe;

  /// No description provided for @voiceNeedVerifiedThem.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn’t verified their age yet, so they can’t take private voice requests.'**
  String voiceNeedVerifiedThem(String name);

  /// No description provided for @voiceCitizensOnly.
  ///
  /// In en, this message translates to:
  /// **'Private voice is between Citizens. Message {name} in their inbox instead.'**
  String voiceCitizensOnly(String name);

  /// No description provided for @voiceNotTakingRequests.
  ///
  /// In en, this message translates to:
  /// **'{name} isn’t taking voice requests from you right now.'**
  String voiceNotTakingRequests(String name);

  /// No description provided for @voiceBlockName.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String voiceBlockName(String name);

  /// No description provided for @voiceReportName.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String voiceReportName(String name);

  /// No description provided for @voiceReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get voiceReport;

  /// No description provided for @messageReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get messageReport;

  /// No description provided for @messageReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get messageReportTitle;

  /// No description provided for @chatMemberMore.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String chatMemberMore(String name);

  /// No description provided for @chatBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Message from someone you blocked'**
  String get chatBlockedMessage;

  /// No description provided for @chatBlockedMessageShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get chatBlockedMessageShow;

  /// No description provided for @voiceOpenCard.
  ///
  /// In en, this message translates to:
  /// **'Open {name}’s voice card'**
  String voiceOpenCard(String name);

  /// No description provided for @voiceAskToTalk.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to talk'**
  String voiceAskToTalk(String name);

  /// No description provided for @voiceRecordHelloIntro.
  ///
  /// In en, this message translates to:
  /// **'Record a short hello. They hear it before deciding. Voice only between Citizens.'**
  String get voiceRecordHelloIntro;

  /// No description provided for @voiceHelloClock.
  ///
  /// In en, this message translates to:
  /// **'{elapsed} / {max}'**
  String voiceHelloClock(String elapsed, String max);

  /// No description provided for @voiceStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording your hello'**
  String get voiceStartRecording;

  /// No description provided for @voiceStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get voiceStopRecording;

  /// No description provided for @voicePrivateChat.
  ///
  /// In en, this message translates to:
  /// **'Private voice chat'**
  String get voicePrivateChat;

  /// No description provided for @voiceTokens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Token} other{{count} Tokens}}'**
  String voiceTokens(int count);

  /// No description provided for @voiceRequestRules.
  ///
  /// In en, this message translates to:
  /// **'Opens 24 hours of voice notes with {name} once they accept. If they decline or don’t answer in 48 hours, your {price} Tokens come back.'**
  String voiceRequestRules(String name, int price);

  /// No description provided for @voiceYourBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get voiceYourBalance;

  /// No description provided for @voiceBalanceShort.
  ///
  /// In en, this message translates to:
  /// **'{balance} Tokens · need {short} more'**
  String voiceBalanceShort(int balance, int short);

  /// No description provided for @voiceTopUpAndSend.
  ///
  /// In en, this message translates to:
  /// **'Top up and send'**
  String get voiceTopUpAndSend;

  /// No description provided for @voiceSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get voiceSendRequest;

  /// No description provided for @voicePrivateButtonFree.
  ///
  /// In en, this message translates to:
  /// **'Send voice request'**
  String get voicePrivateButtonFree;

  /// No description provided for @voiceOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get voiceOpenChat;

  /// No description provided for @voiceRequestRulesFree.
  ///
  /// In en, this message translates to:
  /// **'Opens a voice chat with {name} once they accept. If they decline or don’t answer in 48 hours, the request closes. It’s free for now.'**
  String voiceRequestRulesFree(String name);

  /// No description provided for @voiceStillShort.
  ///
  /// In en, this message translates to:
  /// **'Your balance is still short. Try another pack.'**
  String get voiceStillShort;

  /// No description provided for @voiceDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You’ve sent {count} voice requests today. Try again tomorrow.'**
  String voiceDailyLimit(int count);

  /// No description provided for @voiceSamplePrices.
  ///
  /// In en, this message translates to:
  /// **'Sample prices'**
  String get voiceSamplePrices;

  /// No description provided for @voiceBalance.
  ///
  /// In en, this message translates to:
  /// **'Bought Tokens, for voice messages'**
  String get voiceBalance;

  /// No description provided for @voiceNeed.
  ///
  /// In en, this message translates to:
  /// **'Need {count}'**
  String voiceNeed(int count);

  /// No description provided for @voiceNoPacks.
  ///
  /// In en, this message translates to:
  /// **'Token packs aren’t on sale yet.'**
  String get voiceNoPacks;

  /// No description provided for @voiceSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String voiceSave(int percent);

  /// No description provided for @voicePayWithCard.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} with card'**
  String voicePayWithCard(String amount);

  /// No description provided for @voiceTopUpNote.
  ///
  /// In en, this message translates to:
  /// **'Paid with your card through Stripe.'**
  String get voiceTopUpNote;

  /// No description provided for @voiceTopUpOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Token packs are sold on the FoxPassport website for now.'**
  String get voiceTopUpOnWeb;

  /// No description provided for @voiceRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get voiceRequestSent;

  /// No description provided for @voiceRequestSentBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will hear your {length} hello. You’ll get a notification when they answer.'**
  String voiceRequestSentBody(String name, String length);

  /// No description provided for @voiceTokensOnHold.
  ///
  /// In en, this message translates to:
  /// **'{count} Tokens on hold'**
  String voiceTokensOnHold(int count);

  /// No description provided for @voiceOnHoldBody.
  ///
  /// In en, this message translates to:
  /// **'Charged only if they accept. Back in 48 hours if not.'**
  String get voiceOnHoldBody;

  /// No description provided for @voiceOnly.
  ///
  /// In en, this message translates to:
  /// **'Voice only'**
  String get voiceOnly;

  /// No description provided for @voiceOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Text is off between Citizens. Keep it friendly: notes can be reported.'**
  String get voiceOnlyBody;

  /// No description provided for @voiceSeeInMessages.
  ///
  /// In en, this message translates to:
  /// **'See it in Messages'**
  String get voiceSeeInMessages;

  /// No description provided for @voiceBackToVideo.
  ///
  /// In en, this message translates to:
  /// **'Back to the video'**
  String get voiceBackToVideo;

  /// No description provided for @voiceSheetHeadline.
  ///
  /// In en, this message translates to:
  /// **'Say hi in your own voice'**
  String get voiceSheetHeadline;

  /// No description provided for @voiceSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'Up to 30 seconds. {name} hears it first, then decides. Text is off between Citizens.'**
  String voiceSheetIntro(String name);

  /// No description provided for @voiceHintWhere.
  ///
  /// In en, this message translates to:
  /// **'Where you saw them'**
  String get voiceHintWhere;

  /// No description provided for @voiceHintEvent.
  ///
  /// In en, this message translates to:
  /// **'The event you share'**
  String get voiceHintEvent;

  /// No description provided for @voiceHintWhy.
  ///
  /// In en, this message translates to:
  /// **'Why you\'d like to talk'**
  String get voiceHintWhy;

  /// No description provided for @voiceOrHold.
  ///
  /// In en, this message translates to:
  /// **'or hold, and let go to stop'**
  String get voiceOrHold;

  /// No description provided for @voiceFreeForNow.
  ///
  /// In en, this message translates to:
  /// **'Free for now'**
  String get voiceFreeForNow;

  /// No description provided for @voiceAlsoGoing.
  ///
  /// In en, this message translates to:
  /// **'Also going to {event}'**
  String voiceAlsoGoing(String event);

  /// No description provided for @voiceReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Listen before you send. A transcript is made after sending. If {name} doesn\'t answer in 48 hours, the request closes.'**
  String voiceReviewNote(String name);

  /// No description provided for @voiceRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get voiceRedo;

  /// No description provided for @voiceDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get voiceDone;

  /// No description provided for @voiceCloseSheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get voiceCloseSheet;

  /// No description provided for @voiceDiscardHelloTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your hello?'**
  String get voiceDiscardHelloTitle;

  /// No description provided for @voiceRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice request'**
  String get voiceRequestTitle;

  /// No description provided for @voiceRequestSettings.
  ///
  /// In en, this message translates to:
  /// **'Who can send you voice requests'**
  String get voiceRequestSettings;

  /// No description provided for @voiceRequestSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can send you voice requests'**
  String get voiceRequestSettingsTitle;

  /// No description provided for @voiceRequestNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged to you. They pay only if you accept.'**
  String get voiceRequestNote;

  /// No description provided for @voiceStamps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stamp} other{{count} stamps}}'**
  String voiceStamps(int count);

  /// No description provided for @voiceFoundYouIn.
  ///
  /// In en, this message translates to:
  /// **'Found you in the comments on '**
  String get voiceFoundYouIn;

  /// No description provided for @voiceHelloFrom.
  ///
  /// In en, this message translates to:
  /// **'{name}’s hello'**
  String voiceHelloFrom(String name);

  /// No description provided for @voiceDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get voiceDecline;

  /// No description provided for @voiceAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get voiceAccept;

  /// No description provided for @voiceDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined. Their Tokens go back to them.'**
  String get voiceDeclined;

  /// No description provided for @voiceAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get voiceAudienceEveryone;

  /// No description provided for @voiceAudienceFollowing.
  ///
  /// In en, this message translates to:
  /// **'People you follow'**
  String get voiceAudienceFollowing;

  /// No description provided for @voiceAudienceNobody.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get voiceAudienceNobody;

  /// No description provided for @voiceAudienceNote.
  ///
  /// In en, this message translates to:
  /// **'Only adults with a verified age can send voice requests.'**
  String get voiceAudienceNote;

  /// No description provided for @voiceRequestsSection.
  ///
  /// In en, this message translates to:
  /// **'Voice requests'**
  String get voiceRequestsSection;

  /// No description provided for @voiceSentRequestsSection.
  ///
  /// In en, this message translates to:
  /// **'Sent requests'**
  String get voiceSentRequestsSection;

  /// No description provided for @voiceSentTo.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String voiceSentTo(String name);

  /// No description provided for @voiceSentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting · closes in {time}'**
  String voiceSentWaiting(String time);

  /// No description provided for @voiceSentDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get voiceSentDeclined;

  /// No description provided for @voiceSentNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get voiceSentNoAnswer;

  /// No description provided for @voiceRequestFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to talk'**
  String voiceRequestFrom(String name);

  /// No description provided for @voiceRequestTileSub.
  ///
  /// In en, this message translates to:
  /// **'Voice request · {length} hello'**
  String voiceRequestTileSub(Object length);

  /// No description provided for @launchSemantics.
  ///
  /// In en, this message translates to:
  /// **'FoxPassport is loading'**
  String get launchSemantics;

  /// No description provided for @launchStillLoading.
  ///
  /// In en, this message translates to:
  /// **'Still getting things ready'**
  String get launchStillLoading;

  /// No description provided for @launchOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach FoxPassport'**
  String get launchOfflineTitle;

  /// No description provided for @launchOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then try again.'**
  String get launchOfflineBody;

  /// No description provided for @launchTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get launchTryAgain;

  /// No description provided for @bookingsTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get bookingsTonight;

  /// No description provided for @bookingsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get bookingsToday;

  /// No description provided for @bookingsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get bookingsTomorrow;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @nextUpComing.
  ///
  /// In en, this message translates to:
  /// **'{coming} of {total} coming'**
  String nextUpComing(int coming, int total);

  /// No description provided for @nextUpGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get nextUpGuests;

  /// No description provided for @nextUpPerks.
  ///
  /// In en, this message translates to:
  /// **'Perks'**
  String get nextUpPerks;

  /// No description provided for @nextUpPerksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} =1{1 for this event} other{{count} for this event}}'**
  String nextUpPerksCount(int count);

  /// No description provided for @historyAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get historyAttended;

  /// No description provided for @historyRate.
  ///
  /// In en, this message translates to:
  /// **'Rate the night'**
  String get historyRate;

  /// No description provided for @historyView.
  ///
  /// In en, this message translates to:
  /// **'View booking'**
  String get historyView;

  /// No description provided for @passBookingCode.
  ///
  /// In en, this message translates to:
  /// **'Booking {code}'**
  String passBookingCode(String code);

  /// No description provided for @passAdmits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Admits 1} other{Admits {count}}}'**
  String passAdmits(int count);

  /// No description provided for @passShowHint.
  ///
  /// In en, this message translates to:
  /// **'Show this at the door.'**
  String get passShowHint;

  /// No description provided for @passShowHintGroup.
  ///
  /// In en, this message translates to:
  /// **'Show this at the door for your whole group.'**
  String get passShowHintGroup;

  /// No description provided for @passOpen.
  ///
  /// In en, this message translates to:
  /// **'Open pass'**
  String get passOpen;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get getDirections;

  /// No description provided for @groupYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get groupYou;

  /// No description provided for @groupBookedByYou.
  ///
  /// In en, this message translates to:
  /// **'Booked by you'**
  String get groupBookedByYou;

  /// No description provided for @groupInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get groupInvite;

  /// No description provided for @groupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get groupChat;

  /// No description provided for @groupComing.
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get groupComing;

  /// No description provided for @groupInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get groupInvited;

  /// No description provided for @groupNotComing.
  ///
  /// In en, this message translates to:
  /// **'Can\'t come'**
  String get groupNotComing;

  /// No description provided for @perksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 perk} other{{count} perks}}'**
  String perksCount(int count);

  /// No description provided for @perkTokens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Token} other{{count} Tokens}}'**
  String perkTokens(int count);

  /// No description provided for @manageContactHost.
  ///
  /// In en, this message translates to:
  /// **'Contact the host'**
  String get manageContactHost;

  /// No description provided for @areaSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a place, mall or barangay'**
  String get areaSearchHint;

  /// No description provided for @areaSearchNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that place. Try another name.'**
  String get areaSearchNotFound;

  /// No description provided for @areaPinSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a place'**
  String get areaPinSearchHint;

  /// No description provided for @areaAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get areaAddPlace;

  /// No description provided for @areaAddPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Gym, school…'**
  String get areaAddPlaceHint;

  /// No description provided for @areaUsedToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get areaUsedToday;

  /// No description provided for @areaUsedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get areaUsedYesterday;

  /// No description provided for @areaUsedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String areaUsedDaysAgo(int count);

  /// No description provided for @areaUsedLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get areaUsedLastWeek;

  /// No description provided for @areaUsedWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week ago} other{{count} weeks ago}}'**
  String areaUsedWeeksAgo(int count);

  /// No description provided for @areaUsedMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String areaUsedMonthsAgo(int count);

  /// No description provided for @areaSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as (optional)'**
  String get areaSaveAs;

  /// No description provided for @areaSaveHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get areaSaveHome;

  /// No description provided for @areaSaveWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get areaSaveWork;

  /// No description provided for @areaSaveOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get areaSaveOther;

  /// No description provided for @areaSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save this place, but your area is set.'**
  String get areaSaveFailed;

  /// Tooltip and label on the small map preview; opens a full-screen map that can be moved.
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get locationOpenMap;

  /// Tooltip on the close button of the full-screen map.
  ///
  /// In en, this message translates to:
  /// **'Close the map'**
  String get locationCloseMap;

  /// No description provided for @ticketPersonalQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal QR'**
  String get ticketPersonalQrTitle;

  /// No description provided for @ticketPersonalQrNote.
  ///
  /// In en, this message translates to:
  /// **'This is the QR on your profile, not one made for this event. The same code checks you in at every event.'**
  String get ticketPersonalQrNote;

  /// No description provided for @payAgreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get payAgreePrefix;

  /// No description provided for @payAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get payAgreeTerms;

  /// No description provided for @payAgreeAnd.
  ///
  /// In en, this message translates to:
  /// **'and the'**
  String get payAgreeAnd;

  /// No description provided for @payAgreeCancellation.
  ///
  /// In en, this message translates to:
  /// **'cancellation policy'**
  String get payAgreeCancellation;

  /// No description provided for @payConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your payment'**
  String get payConfirmTitle;

  /// No description provided for @payConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your card will be charged {amount} now. Cancelling later follows the cancellation policy.'**
  String payConfirmBody(String amount);

  /// No description provided for @payConfirmNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get payConfirmNotYet;

  /// No description provided for @paySuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paySuccessTitle;

  /// No description provided for @paySuccessBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid for {venue}. Your booking is confirmed.'**
  String paySuccessBody(String amount, String venue);

  /// No description provided for @paySuccessDone.
  ///
  /// In en, this message translates to:
  /// **'See my booking'**
  String get paySuccessDone;

  /// No description provided for @voiceSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get voiceSent;

  /// No description provided for @searchProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get searchProviders;

  /// No description provided for @searchCountEvents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String searchCountEvents(int count);

  /// No description provided for @searchCountVenues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 venue} other{{count} venues}}'**
  String searchCountVenues(int count);

  /// No description provided for @searchCountFoxers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Foxer} other{{count} Foxers}}'**
  String searchCountFoxers(int count);

  /// No description provided for @searchCountProviders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Provider} other{{count} Providers}}'**
  String searchCountProviders(int count);

  /// No description provided for @homeShortcutMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeShortcutMore;

  /// No description provided for @homeCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeCategoryAll;

  /// No description provided for @homeCategoryEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get homeCategoryEvents;

  /// No description provided for @homeCategoryPhotoVideo.
  ///
  /// In en, this message translates to:
  /// **'Photo & video'**
  String get homeCategoryPhotoVideo;

  /// No description provided for @homeCategorySound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get homeCategorySound;

  /// No description provided for @homeCategoryLights.
  ///
  /// In en, this message translates to:
  /// **'Lights'**
  String get homeCategoryLights;

  /// No description provided for @homeCategoryHostDj.
  ///
  /// In en, this message translates to:
  /// **'Host & DJ'**
  String get homeCategoryHostDj;

  /// No description provided for @homeCategoryDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get homeCategoryDecor;

  /// No description provided for @homeMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More categories'**
  String get homeMoreTitle;

  /// No description provided for @homeMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one to see its Foxers on Home.'**
  String get homeMoreHint;

  /// No description provided for @homeMoreGroupFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get homeMoreGroupFood;

  /// No description provided for @homeMoreGroupLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get homeMoreGroupLook;

  /// No description provided for @homeMoreGroupStage.
  ///
  /// In en, this message translates to:
  /// **'Stage & gear'**
  String get homeMoreGroupStage;

  /// No description provided for @homeMoreGroupTalent.
  ///
  /// In en, this message translates to:
  /// **'Talent'**
  String get homeMoreGroupTalent;

  /// No description provided for @homeMoreGroupCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get homeMoreGroupCoverage;

  /// No description provided for @homeMoreGroupTeam.
  ///
  /// In en, this message translates to:
  /// **'Event team'**
  String get homeMoreGroupTeam;

  /// No description provided for @homeMoreGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get homeMoreGroupOther;

  /// No description provided for @homeGridPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get homeGridPhotos;

  /// No description provided for @homeMapYou.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get homeMapYou;

  /// No description provided for @homeSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeSearchClear;

  /// No description provided for @homeGridEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No reels match “{words}”.'**
  String homeGridEmptySearch(String words);

  /// No description provided for @homeMapFoxers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Foxers here yet} =1{1 Foxer near you} other{{count} Foxers near you}}'**
  String homeMapFoxers(int count);

  /// No description provided for @homeMapNearYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing near you yet} other{{count} near you}}'**
  String homeMapNearYou(int count);

  /// No description provided for @homeMapInArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing in this area yet} other{{count} in this area}}'**
  String homeMapInArea(int count);

  /// No description provided for @homeMapFoxersInArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Foxers in this area yet} =1{1 Foxer in this area} other{{count} Foxers in this area}}'**
  String homeMapFoxersInArea(int count);

  /// No description provided for @homeMapCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get homeMapCategory;

  /// No description provided for @homeMapCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeMapCategoriesTitle;

  /// No description provided for @homeMapCategoriesTop.
  ///
  /// In en, this message translates to:
  /// **'Most booked'**
  String get homeMapCategoriesTop;

  /// No description provided for @homeMapCluster.
  ///
  /// In en, this message translates to:
  /// **'{count} places here. Tap to zoom in.'**
  String homeMapCluster(int count);

  /// No description provided for @homeMapSearchArea.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get homeMapSearchArea;

  /// No description provided for @homeMapAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String homeMapAway(String distance);

  /// No description provided for @homeMapMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String homeMapMeters(int meters);

  /// No description provided for @homeMapKilometers.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String homeMapKilometers(String km);

  /// No description provided for @homeMapPinGroup.
  ///
  /// In en, this message translates to:
  /// **'{title} and {count} more here'**
  String homeMapPinGroup(String title, int count);

  /// No description provided for @homeMapHasVideo.
  ///
  /// In en, this message translates to:
  /// **'Has a video'**
  String get homeMapHasVideo;

  /// No description provided for @homeMapLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see Foxers near you'**
  String get homeMapLocationOff;

  /// No description provided for @homeMapLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeMapLocationSettings;

  /// No description provided for @homeMapLocationDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get homeMapLocationDismiss;

  /// No description provided for @allCategoriesProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get allCategoriesProviders;

  /// No description provided for @conflictNote.
  ///
  /// In en, this message translates to:
  /// **'You already have {count, plural, =1{something} other{{count} things}} on these days: {names}{more}. This won\'t stop the booking, it\'s just a heads-up.'**
  String conflictNote(int count, String names, String more);

  /// No description provided for @conflictAndMore.
  ///
  /// In en, this message translates to:
  /// **', and more'**
  String get conflictAndMore;

  /// No description provided for @conflictVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get conflictVenue;

  /// No description provided for @conflictEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get conflictEvent;

  /// No description provided for @conflictGear.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get conflictGear;

  /// No description provided for @conflictService.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get conflictService;

  /// No description provided for @cardSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay by card'**
  String get cardSheetTitle;

  /// No description provided for @cardSheetPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get cardSheetPay;

  /// No description provided for @cardSheetPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String cardSheetPayAmount(String amount);

  /// No description provided for @cardSheetFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through. Check the card and try again.'**
  String get cardSheetFailed;

  /// No description provided for @cardSaveForNextTime.
  ///
  /// In en, this message translates to:
  /// **'Save this card for next time'**
  String get cardSaveForNextTime;

  /// No description provided for @cardSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'{brand} •••• {last4}'**
  String cardSavedLabel(String brand, String last4);

  /// No description provided for @cardExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String cardExpires(String date);

  /// No description provided for @cardExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get cardExpired;

  /// No description provided for @cardUseAnother.
  ///
  /// In en, this message translates to:
  /// **'Use another card'**
  String get cardUseAnother;

  /// No description provided for @savedCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved cards'**
  String get savedCardsTitle;

  /// No description provided for @savedCardsNote.
  ///
  /// In en, this message translates to:
  /// **'Pick one when you pay, instead of typing it in. Stripe keeps the card; we only see its last 4 digits.'**
  String get savedCardsNote;

  /// No description provided for @savedCardsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get savedCardsRemove;

  /// No description provided for @savedCardsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {card}?'**
  String savedCardsRemoveTitle(String card);

  /// No description provided for @savedCardsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll type it in again the next time you pay with it.'**
  String get savedCardsRemoveBody;

  /// No description provided for @savedCardsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get savedCardsKeep;

  /// No description provided for @savedCardsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Card removed'**
  String get savedCardsRemoved;

  /// No description provided for @savedCardsRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove the card. Try again.'**
  String get savedCardsRemoveFailed;

  /// No description provided for @apiActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get apiActionFailed;

  /// No description provided for @itemPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Your booking'**
  String get itemPassTitle;

  /// No description provided for @itemPassNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this booking.'**
  String get itemPassNotFound;

  /// No description provided for @itemPassProvider.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String itemPassProvider(String name);

  /// No description provided for @itemPassProviderUnnamed.
  ///
  /// In en, this message translates to:
  /// **'See the Provider'**
  String get itemPassProviderUnnamed;

  /// No description provided for @itemPassDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Delivered to {place}'**
  String itemPassDeliverTo(String place);

  /// No description provided for @itemPassPickUpIn.
  ///
  /// In en, this message translates to:
  /// **'Pick up in {place}'**
  String itemPassPickUpIn(String place);

  /// No description provided for @itemPassServiceAt.
  ///
  /// In en, this message translates to:
  /// **'At {place}'**
  String itemPassServiceAt(String place);

  /// No description provided for @itemPassNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String itemPassNote(String note);

  /// No description provided for @itemPassMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String itemPassMessage(String name);

  /// No description provided for @itemPassMessageProvider.
  ///
  /// In en, this message translates to:
  /// **'Message the Provider'**
  String get itemPassMessageProvider;

  /// No description provided for @itemPassMessageCitizen.
  ///
  /// In en, this message translates to:
  /// **'Message them'**
  String get itemPassMessageCitizen;

  /// No description provided for @itemPassBookedBy.
  ///
  /// In en, this message translates to:
  /// **'Booked by {name}'**
  String itemPassBookedBy(String name);

  /// No description provided for @itemPassReported.
  ///
  /// In en, this message translates to:
  /// **'Problem reported: {reason}'**
  String itemPassReported(String reason);

  /// No description provided for @itemPassSupplierCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the Provider: {reason}'**
  String itemPassSupplierCancelled(String reason);

  /// No description provided for @itemPassGearArrived.
  ///
  /// In en, this message translates to:
  /// **'It arrived'**
  String get itemPassGearArrived;

  /// No description provided for @itemPassServiceDone.
  ///
  /// In en, this message translates to:
  /// **'It was done'**
  String get itemPassServiceDone;

  /// No description provided for @itemPassRate.
  ///
  /// In en, this message translates to:
  /// **'Rate it'**
  String get itemPassRate;

  /// No description provided for @itemPassReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get itemPassReviewed;

  /// No description provided for @itemPassArrivedDone.
  ///
  /// In en, this message translates to:
  /// **'Thanks, it\'s marked as received.'**
  String get itemPassArrivedDone;

  /// No description provided for @itemPassReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get itemPassReport;

  /// No description provided for @itemPassReportTitle.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get itemPassReportTitle;

  /// No description provided for @itemPassReportDone.
  ///
  /// In en, this message translates to:
  /// **'Reported. We\'ll look into it and get back to you.'**
  String get itemPassReportDone;

  /// No description provided for @bookingProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem with this booking?'**
  String get bookingProblemTitle;

  /// No description provided for @bookingProblemLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check your reports.'**
  String get bookingProblemLoadFailed;

  /// No description provided for @bookingProblemPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tell us as soon as you can. Our team reviews it before the Foxers are paid.'**
  String get bookingProblemPrompt;

  /// No description provided for @bookingProblemReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get bookingProblemReport;

  /// No description provided for @bookingProblemDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get bookingProblemDetailsLabel;

  /// No description provided for @bookingProblemVisibilityHint.
  ///
  /// In en, this message translates to:
  /// **'The Foxers on this booking can read what you write.'**
  String get bookingProblemVisibilityHint;

  /// No description provided for @bookingProblemSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your report. Please try again.'**
  String get bookingProblemSendFailed;

  /// No description provided for @bookingProblemSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get bookingProblemSending;

  /// No description provided for @bookingProblemSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get bookingProblemSend;

  /// No description provided for @bookingProblemNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get bookingProblemNotNow;

  /// No description provided for @bookingProblemOpen.
  ///
  /// In en, this message translates to:
  /// **'Being reviewed'**
  String get bookingProblemOpen;

  /// No description provided for @bookingProblemUpheld.
  ///
  /// In en, this message translates to:
  /// **'Decided in your favor'**
  String get bookingProblemUpheld;

  /// No description provided for @bookingProblemDismissed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get bookingProblemDismissed;

  /// No description provided for @bookingProblemReportedOn.
  ///
  /// In en, this message translates to:
  /// **'Reported {date}'**
  String bookingProblemReportedOn(String date);

  /// No description provided for @bookingProblemUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing it. The Foxers aren\'t paid for this booking until it\'s decided.'**
  String get bookingProblemUnderReview;

  /// No description provided for @bookingProblemAnswer.
  ///
  /// In en, this message translates to:
  /// **'Our team\'s answer: {answer}'**
  String bookingProblemAnswer(String answer);

  /// No description provided for @itemPassCancel.
  ///
  /// In en, this message translates to:
  /// **'I can\'t deliver this'**
  String get itemPassCancel;

  /// No description provided for @itemPassCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get itemPassCancelTitle;

  /// No description provided for @itemPassCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The citizen gets all their money back. Tell them why.'**
  String get itemPassCancelBody;

  /// No description provided for @itemPassCancelDone.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The citizen gets a full refund.'**
  String get itemPassCancelDone;

  /// No description provided for @itemCitizenCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get itemCitizenCancelButton;

  /// No description provided for @itemCitizenCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get itemCitizenCancelTitle;

  /// No description provided for @itemCitizenCancelIntro.
  ///
  /// In en, this message translates to:
  /// **'Please review the cancellation terms before continuing.'**
  String get itemCitizenCancelIntro;

  /// No description provided for @itemCitizenCancelPolicyHeading.
  ///
  /// In en, this message translates to:
  /// **'Cancellation terms'**
  String get itemCitizenCancelPolicyHeading;

  /// No description provided for @itemCitizenCancelPolicyRule.
  ///
  /// In en, this message translates to:
  /// **'{hours} or more hours before the booking starts: {percent}% refund.'**
  String itemCitizenCancelPolicyRule(num hours, num percent);

  /// No description provided for @itemCitizenCancelNoMatchingRule.
  ///
  /// In en, this message translates to:
  /// **'If none of these time windows applies, no refund applies.'**
  String get itemCitizenCancelNoMatchingRule;

  /// No description provided for @itemCitizenCancelNoPolicySnapshot.
  ///
  /// In en, this message translates to:
  /// **'No cancellation policy was set when you booked. A full refund applies if you cancel before the booking starts; after it starts, no refund applies.'**
  String get itemCitizenCancelNoPolicySnapshot;

  /// No description provided for @itemCitizenCancelLegacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'This booking predates saved cancellation terms. The current listing policy applies.'**
  String get itemCitizenCancelLegacyPolicy;

  /// No description provided for @itemCitizenCancelLegacyNoPolicy.
  ///
  /// In en, this message translates to:
  /// **'This booking predates saved cancellation terms, and no policy is listed now. A full refund applies before the booking starts; after it starts, no refund applies.'**
  String get itemCitizenCancelLegacyNoPolicy;

  /// No description provided for @itemCitizenCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get itemCitizenCancelKeep;

  /// No description provided for @itemCitizenCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get itemCitizenCancelConfirm;

  /// No description provided for @itemCitizenCancelRefundSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. A refund of {amount} was issued.'**
  String itemCitizenCancelRefundSucceeded(String amount);

  /// No description provided for @itemCitizenCancelRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. Your refund is still being processed.'**
  String get itemCitizenCancelRefundPending;

  /// No description provided for @itemCitizenCancelRefundFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled, but the refund didn\'t go through. Our team will follow it up.'**
  String get itemCitizenCancelRefundFailed;

  /// No description provided for @itemCitizenCancelRefundNone.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. No refund applies under the cancellation policy.'**
  String get itemCitizenCancelRefundNone;

  /// No description provided for @itemCitizenCancelRefundUnknown.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. If a refund applies, it will show on this booking.'**
  String get itemCitizenCancelRefundUnknown;

  /// No description provided for @itemCitizenCancelNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The booking could not be confirmed as cancelled. Refresh the booking and try again.'**
  String get itemCitizenCancelNotCompleted;

  /// No description provided for @itemPassRefundFailed.
  ///
  /// In en, this message translates to:
  /// **'Your refund of {amount} didn\'t go through. Our team will follow it up.'**
  String itemPassRefundFailed(String amount);

  /// No description provided for @itemPassRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Your refund of {amount} is being processed.'**
  String itemPassRefundPending(String amount);

  /// No description provided for @itemPassRefundDone.
  ///
  /// In en, this message translates to:
  /// **'Refunded: {amount}.'**
  String itemPassRefundDone(String amount);

  /// No description provided for @itemPassRefundNone.
  ///
  /// In en, this message translates to:
  /// **'No refund applied under the cancellation policy.'**
  String get itemPassRefundNone;

  /// No description provided for @itemPassDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you saying no?'**
  String get itemPassDeclineTitle;

  /// No description provided for @itemPassChangeApproved.
  ///
  /// In en, this message translates to:
  /// **'Change approved.'**
  String get itemPassChangeApproved;

  /// No description provided for @itemPassChangeDeclined.
  ///
  /// In en, this message translates to:
  /// **'Change declined.'**
  String get itemPassChangeDeclined;

  /// No description provided for @itemPassDifferencePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid. The change is on your booking.'**
  String get itemPassDifferencePaid;

  /// No description provided for @itemPassReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Tell them why'**
  String get itemPassReasonHint;

  /// No description provided for @itemPassReasonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get itemPassReasonBack;

  /// No description provided for @itemPassReasonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get itemPassReasonSend;

  /// No description provided for @itemStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get itemStatusPending;

  /// No description provided for @itemStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get itemStatusConfirmed;

  /// No description provided for @itemStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Under way'**
  String get itemStatusActive;

  /// No description provided for @itemStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get itemStatusCompleted;

  /// No description provided for @itemStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get itemStatusCancelled;

  /// No description provided for @itemStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Problem reported'**
  String get itemStatusDisputed;

  /// No description provided for @itemChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change request'**
  String get itemChangeTitle;

  /// No description provided for @itemChangePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Provider\'s answer'**
  String get itemChangePending;

  /// No description provided for @itemChangeAwaitsPayment.
  ///
  /// In en, this message translates to:
  /// **'Approved. Pay the difference to make the change.'**
  String get itemChangeAwaitsPayment;

  /// No description provided for @itemChangeApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get itemChangeApproved;

  /// No description provided for @itemChangeDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get itemChangeDeclined;

  /// No description provided for @itemChangeClosed.
  ///
  /// In en, this message translates to:
  /// **'Ended. The booking stays as it was.'**
  String get itemChangeClosed;

  /// No description provided for @itemChangeDates.
  ///
  /// In en, this message translates to:
  /// **'New dates: {from} – {to}'**
  String itemChangeDates(String from, String to);

  /// No description provided for @itemChangeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {from} → {to}'**
  String itemChangeTotal(String from, String to);

  /// No description provided for @itemChangeDeclineReason.
  ///
  /// In en, this message translates to:
  /// **'Why: {reason}'**
  String itemChangeDeclineReason(String reason);

  /// No description provided for @itemChangeWaitsForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your answer'**
  String get itemChangeWaitsForYou;

  /// No description provided for @itemChangeAwaitsCitizen.
  ///
  /// In en, this message translates to:
  /// **'Approved. The booking changes once the citizen pays the difference.'**
  String get itemChangeAwaitsCitizen;

  /// No description provided for @itemChangePayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {when}, or the change ends.'**
  String itemChangePayBy(String when);

  /// No description provided for @itemChangeDate.
  ///
  /// In en, this message translates to:
  /// **'New date: {date}'**
  String itemChangeDate(String date);

  /// No description provided for @itemChangeLastDay.
  ///
  /// In en, this message translates to:
  /// **'New last day: {date}'**
  String itemChangeLastDay(String date);

  /// No description provided for @itemChangeQuantity.
  ///
  /// In en, this message translates to:
  /// **'New quantity: {count}'**
  String itemChangeQuantity(int count);

  /// No description provided for @itemChangeGuests.
  ///
  /// In en, this message translates to:
  /// **'New number of guests: {count}'**
  String itemChangeGuests(int count);

  /// No description provided for @venueChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking change'**
  String get venueChangeTitle;

  /// No description provided for @venueChangeNone.
  ///
  /// In en, this message translates to:
  /// **'There is no change to answer on this booking.'**
  String get venueChangeNone;

  /// No description provided for @venueChangeBookedNow.
  ///
  /// In en, this message translates to:
  /// **'Booked now: {dates}'**
  String venueChangeBookedNow(String dates);

  /// No description provided for @itemChangeApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get itemChangeApprove;

  /// No description provided for @itemChangeDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get itemChangeDecline;

  /// No description provided for @itemChangePay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String itemChangePay(String amount);

  /// No description provided for @itemBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider bookings'**
  String get itemBookingsTitle;

  /// No description provided for @itemBookingsReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get itemBookingsReceivedTitle;

  /// No description provided for @itemBookingsReceivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has booked your listings yet.'**
  String get itemBookingsReceivedEmpty;

  /// No description provided for @rescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the date'**
  String get rescheduleTitle;

  /// No description provided for @rescheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a new start. The event keeps its length and its price, and the citizen accepts or declines.'**
  String get rescheduleBody;

  /// No description provided for @reschedulePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a new date and time'**
  String get reschedulePick;

  /// No description provided for @rescheduleFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get rescheduleFree;

  /// No description provided for @rescheduleFreeReconfirm.
  ///
  /// In en, this message translates to:
  /// **'Free, will confirm'**
  String get rescheduleFreeReconfirm;

  /// No description provided for @rescheduleBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy then'**
  String get rescheduleBusy;

  /// No description provided for @rescheduleSkipped.
  ///
  /// In en, this message translates to:
  /// **'Already out of the event, so not moved: {names}'**
  String rescheduleSkipped(String names);

  /// No description provided for @rescheduleNotFree.
  ///
  /// In en, this message translates to:
  /// **'Not every Supplier is free then. Pick another time.'**
  String get rescheduleNotFree;

  /// No description provided for @rescheduleNote.
  ///
  /// In en, this message translates to:
  /// **'Why the new date? (optional)'**
  String get rescheduleNote;

  /// No description provided for @rescheduleSend.
  ///
  /// In en, this message translates to:
  /// **'Propose this date'**
  String get rescheduleSend;

  /// No description provided for @rescheduleSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. The citizen will answer.'**
  String get rescheduleSent;

  /// No description provided for @rescheduleCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check that date. Try again.'**
  String get rescheduleCheckFailed;

  /// No description provided for @rescheduleSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t propose that date. Try again.'**
  String get rescheduleSendFailed;

  /// No description provided for @proposalNewDateTitle.
  ///
  /// In en, this message translates to:
  /// **'New date proposed'**
  String get proposalNewDateTitle;

  /// No description provided for @proposalNewDateBody.
  ///
  /// In en, this message translates to:
  /// **'The host wants to move your event to {when}. It\'s now on {was}.'**
  String proposalNewDateBody(String when, String was);

  /// No description provided for @proposalNewDateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Your event moves to the new date.'**
  String get proposalNewDateAccepted;

  /// No description provided for @addItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add from Providers'**
  String get addItemsTitle;

  /// No description provided for @addItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Prices include all fees. Each one is added to your total right away, and comes off if its Supplier says no. You pay once they have all answered.'**
  String get addItemsBody;

  /// No description provided for @addItemsInTotal.
  ///
  /// In en, this message translates to:
  /// **'{price} in total'**
  String addItemsInTotal(String price);

  /// No description provided for @addItemsBeforeFees.
  ///
  /// In en, this message translates to:
  /// **'{price} before fees'**
  String addItemsBeforeFees(String price);

  /// No description provided for @addItemsPricesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the full prices. Try again.'**
  String get addItemsPricesFailed;

  /// No description provided for @addItemsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addItemsAdd;

  /// No description provided for @addItemsAdded.
  ///
  /// In en, this message translates to:
  /// **'Added. Waiting for the Supplier to confirm.'**
  String get addItemsAdded;

  /// No description provided for @addItemsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add that. Try again.'**
  String get addItemsFailed;

  /// No description provided for @addItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add here yet.'**
  String get addItemsEmpty;

  /// No description provided for @searchGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get searchGear;

  /// No description provided for @searchServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get searchServices;

  /// No description provided for @eventUnavailableItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package item is no longer available. The price reflects the current items.} other{{count} package items are no longer available. The price reflects the current items.}}'**
  String eventUnavailableItems(int count);

  /// No description provided for @allCategoriesPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get allCategoriesPeople;

  /// No description provided for @allCategoriesGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get allCategoriesGear;

  /// No description provided for @supplierWithdrawalReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'A Supplier can no longer provide this item'**
  String get supplierWithdrawalReviewTitle;

  /// No description provided for @supplierWithdrawalReviewBody.
  ///
  /// In en, this message translates to:
  /// **'{itemName} was removed. Review and accept the updated booking price to continue.'**
  String supplierWithdrawalReviewBody(String itemName);

  /// No description provided for @supplierWithdrawalReviewBefore.
  ///
  /// In en, this message translates to:
  /// **'Before: {amount}'**
  String supplierWithdrawalReviewBefore(String amount);

  /// No description provided for @supplierWithdrawalReviewAfter.
  ///
  /// In en, this message translates to:
  /// **'After: {amount}'**
  String supplierWithdrawalReviewAfter(String amount);

  /// No description provided for @supplierWithdrawalReviewManual.
  ///
  /// In en, this message translates to:
  /// **'The updated price needs to be checked by the host before you can continue.'**
  String get supplierWithdrawalReviewManual;

  /// No description provided for @supplierWithdrawalReviewAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept updated price'**
  String get supplierWithdrawalReviewAccept;

  /// No description provided for @supplierWithdrawalReviewAccepted.
  ///
  /// In en, this message translates to:
  /// **'Updated booking price accepted.'**
  String get supplierWithdrawalReviewAccepted;

  /// No description provided for @eventOwnerOf.
  ///
  /// In en, this message translates to:
  /// **'Event Owner of {count, plural, =1{1 package} other{{count} packages}}'**
  String eventOwnerOf(int count);

  /// No description provided for @venueMayorOf.
  ///
  /// In en, this message translates to:
  /// **'Mayor of {count, plural, =1{1 venue} other{{count} venues}}'**
  String venueMayorOf(int count);

  /// No description provided for @gearOwnerOf.
  ///
  /// In en, this message translates to:
  /// **'Gear Owner of {count, plural, =1{1 item} other{{count} items}}'**
  String gearOwnerOf(int count);

  /// No description provided for @servicesOwnerOf.
  ///
  /// In en, this message translates to:
  /// **'Service Provider of {count, plural, =1{1 service} other{{count} services}}'**
  String servicesOwnerOf(int count);

  /// No description provided for @organizerOf.
  ///
  /// In en, this message translates to:
  /// **'Organizer on {count, plural, =1{1 event} other{{count} events}}'**
  String organizerOf(int count);

  /// No description provided for @eventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Packages you build and run'**
  String get eventsSubtitle;

  /// No description provided for @eventsNewPackage.
  ///
  /// In en, this message translates to:
  /// **'New package'**
  String get eventsNewPackage;

  /// No description provided for @pkgWithCommission.
  ///
  /// In en, this message translates to:
  /// **'{line} · your commission {pct}%'**
  String pkgWithCommission(String line, String pct);

  /// No description provided for @eventKpiLivePackages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Live package} other{Live packages}}'**
  String eventKpiLivePackages(int count);

  /// No description provided for @eventKpiCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get eventKpiCommission;

  /// No description provided for @commissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your commission: {pct}%'**
  String commissionTitle(String pct);

  /// No description provided for @commissionNone.
  ///
  /// In en, this message translates to:
  /// **'You earn nothing on your events until you set it.'**
  String get commissionNone;

  /// No description provided for @commissionBody.
  ///
  /// In en, this message translates to:
  /// **'Added to the price customers see. Booked events keep the rate they were booked with.'**
  String get commissionBody;

  /// No description provided for @commissionEdit.
  ///
  /// In en, this message translates to:
  /// **'Set your commission'**
  String get commissionEdit;

  /// No description provided for @commissionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 100, like 10 or 12.5.'**
  String get commissionInvalid;

  /// No description provided for @commissionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commissionSave;

  /// No description provided for @commissionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commissionCancel;

  /// No description provided for @commissionSaved.
  ///
  /// In en, this message translates to:
  /// **'Your commission is now {pct}%.'**
  String commissionSaved(String pct);

  /// No description provided for @commissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your commission. Try again.'**
  String get commissionFailed;

  /// No description provided for @eventBidsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bid waiting for your answer} other{{count} bids waiting for your answer}}'**
  String eventBidsWaiting(int count);

  /// No description provided for @bidsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Providers offering to fill your open slots'**
  String get bidsSubtitle;

  /// No description provided for @bidsAcceptHint.
  ///
  /// In en, this message translates to:
  /// **'Accepting sets the agreed price and asks them to confirm. The others are told it is filled.'**
  String get bidsAcceptHint;

  /// No description provided for @pkgOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pkgOpenBadge;

  /// No description provided for @pkgYourCommission.
  ///
  /// In en, this message translates to:
  /// **'Your commission'**
  String get pkgYourCommission;

  /// No description provided for @pkgCommissionOfPrices.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of supplier prices'**
  String pkgCommissionOfPrices(String pct);

  /// No description provided for @earningsSubtitleEvent.
  ///
  /// In en, this message translates to:
  /// **'What you earn as the Event Owner'**
  String get earningsSubtitleEvent;

  /// No description provided for @earningsPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Paid out so far'**
  String get earningsPaidOut;

  /// No description provided for @earningsPendingPayouts.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still on its way'**
  String earningsPendingPayouts(String amount);

  /// No description provided for @earningsYourRate.
  ///
  /// In en, this message translates to:
  /// **'Your rate'**
  String get earningsYourRate;

  /// No description provided for @earningsPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get earningsPayouts;

  /// No description provided for @pkgKindRequired.
  ///
  /// In en, this message translates to:
  /// **'{kind}, required'**
  String pkgKindRequired(String kind);

  /// No description provided for @pkgKindOptional.
  ///
  /// In en, this message translates to:
  /// **'{kind}, optional'**
  String pkgKindOptional(String kind);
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
