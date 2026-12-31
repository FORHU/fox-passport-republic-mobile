// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fox Passport';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get loginHint => 'Hint: any email + password of 6+ chars';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get tickets => 'Tickets';

  @override
  String get messages => 'Messages';

  @override
  String get passport => 'Passport';

  @override
  String get verified => 'Verified';

  @override
  String get notifications => 'Notifications';

  @override
  String homeNotificationsUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get notificationsEmpty => 'You\'re all caught up.';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsTabAll => 'All';

  @override
  String get notificationsTabInvitations => 'Invitations';

  @override
  String get notificationsTabBookings => 'Bookings';

  @override
  String get notificationsTabPayments => 'Payments';

  @override
  String get notificationsTabMessages => 'Messages';

  @override
  String get notificationsTabSocial => 'Social';

  @override
  String get notificationsTabAccount => 'Account';

  @override
  String notificationsEmptyInTab(String tab) {
    return 'Nothing in $tab yet.';
  }

  @override
  String get notificationsUpdateFailed =>
      'We couldn\'t update your notifications. Try again.';

  @override
  String get notificationsRemovedFromEvent =>
      'You\'re no longer on this event\'s guest list.';

  @override
  String get profile => 'Profile';

  @override
  String get authWordmark => 'FoxPassport';

  @override
  String get authEmailAddress => 'Email address';

  @override
  String get authOr => 'or';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithFacebook => 'Continue with Facebook';

  @override
  String get welcomeCarouselLabel => 'Welcome to FoxPassport';

  @override
  String get welcomeCreateAccount => 'Create a free account';

  @override
  String get welcomeHaveAccountPrompt => 'Already have an account?';

  @override
  String get welcomeLogIn => 'Log in';

  @override
  String get welcome1Eyebrow => 'FoxPassport';

  @override
  String get welcome1Headline => 'Plan any\noccasion';

  @override
  String get welcome1Body =>
      'Weddings, birthdays, corporate nights and nights out: book the venue, the gear and the crew in one app.';

  @override
  String get welcome2Eyebrow => 'Explore';

  @override
  String get welcome2Headline => 'What\'s on\nnear you';

  @override
  String get welcome2Body =>
      'Tokyo, Paris, New York or your own city: events this week and venues free on your date, wherever you are.';

  @override
  String get welcome3Eyebrow => 'Your passport';

  @override
  String get welcome3Headline => 'Tickets and\nstamps';

  @override
  String get welcome3Body =>
      'Your ticket works offline at the door, and every event adds a stamp. Want to earn? Apply as a Foxer.';

  @override
  String get welcomeArtBirthdayName => 'Kai turns';

  @override
  String get welcomeArtBirthdayAge => '30';

  @override
  String get welcomeArtBirthdayWhen => 'Sat · 8 PM';

  @override
  String get welcomeArtWeddingFamilies => 'Together with\ntheir families';

  @override
  String get welcomeArtWeddingFirst => 'Ana';

  @override
  String get welcomeArtWeddingSecond => 'Leo';

  @override
  String get welcomeArtWeddingDate => '15 · 11 · 2026';

  @override
  String get welcomeArtWeddingPlace => 'Lisbon';

  @override
  String get welcomeArtBadgeEvent => 'FoxCon \'26';

  @override
  String get welcomeArtBadgeRole => 'Speaker';

  @override
  String get welcomeArtBadgeName => 'Rae Cruz';

  @override
  String get welcomeArtWristband => 'VIP · Rooftop · 08.11';

  @override
  String get welcomeVerified => 'Every Foxer is verified';

  @override
  String get welcomeBoardTitle => 'What\'s on';

  @override
  String get welcomeBoardWhen => 'Tonight';

  @override
  String welcomeBoardLocalTime(String time) {
    return 'Local $time';
  }

  @override
  String get welcomeBoardColCity => 'City';

  @override
  String get welcomeBoardColEvent => 'Event';

  @override
  String get welcomeBoardColStatus => 'Status';

  @override
  String get welcomeBoardLive => 'Live';

  @override
  String get welcomeBoardFewLeft => 'Few left';

  @override
  String get welcomeBoardTonight => 'Tonight';

  @override
  String get welcomeBoardSat => 'Sat';

  @override
  String get welcomeBoardSun => 'Sun';

  @override
  String get welcomeBoardCity1 => 'Tokyo';

  @override
  String get welcomeBoardEvent1 => 'Jazz night';

  @override
  String get welcomeBoardCity2 => 'Paris';

  @override
  String get welcomeBoardEvent2 => 'Gala dinner';

  @override
  String get welcomeBoardCity3 => 'New York';

  @override
  String get welcomeBoardEvent3 => 'Rooftop DJ';

  @override
  String get welcomeBoardCity4 => 'Malé';

  @override
  String get welcomeBoardEvent4 => 'Beach party';

  @override
  String get welcomeBoardCity5 => 'Manila';

  @override
  String get welcomeBoardEvent5 => 'Food market';

  @override
  String get welcomeBoardCity6 => 'Lisbon';

  @override
  String get welcomeBoardEvent6 => 'Fado night';

  @override
  String get welcomeBoardCity7 => 'Seoul';

  @override
  String get welcomeBoardEvent7 => 'K-pop live';

  @override
  String get welcomeBoardCity8 => 'Berlin';

  @override
  String get welcomeBoardEvent8 => 'Techno set';

  @override
  String get welcomeBoardCity9 => 'Sydney';

  @override
  String get welcomeBoardEvent9 => 'Harbour gig';

  @override
  String get welcomeBoardCity10 => 'Rio';

  @override
  String get welcomeBoardEvent10 => 'Samba night';

  @override
  String get welcomePassportHeader => 'Visas · Stamps';

  @override
  String get welcomePassportMicro => 'Republic of Foxers';

  @override
  String get welcomeStamp1Code => 'TYO';

  @override
  String get welcomeStamp1Ring => 'Republic of Foxers ★ Tokyo ★ Entry ★';

  @override
  String get welcomeStamp1Date => '14 Oct 2026';

  @override
  String get welcomeStamp2Code => 'Paris';

  @override
  String get welcomeStamp2Kind => 'Entry →';

  @override
  String get welcomeStamp2Date => 'CDG · 06 Sep 2026';

  @override
  String get welcomeStamp3Code => 'NYC';

  @override
  String get welcomeStamp3Kind => '★ Arrived ★';

  @override
  String get welcomeStamp3Date => '21 Aug 2026';

  @override
  String get welcomeTicketBrand => 'FoxPassport';

  @override
  String get welcomeTicketAdmit => 'Admit 1';

  @override
  String get welcomeTicketTitle => 'Garden Wedding';

  @override
  String get welcomeTicketWhen => 'Sun 15 Nov · 16:00 · Lisbon';

  @override
  String get welcomeTicketOffline => 'Works offline';

  @override
  String get authAppleSoon => 'Sign in with Apple is coming soon.';

  @override
  String get authSocialUnavailable =>
      'Google and Facebook sign-in are available in the mobile app.';

  @override
  String get authSocialAccountNotLinked =>
      'This email already has a FoxPassport account that isn\'t verified yet. Sign in with your email and password (or use Forgot password if you don\'t have one) and enter the code we email you, then you can continue with Google or Facebook.';

  @override
  String get authUsername => 'Username';

  @override
  String get registerTermsPrefix => 'I agree to the';

  @override
  String get registerTermsLink => 'Terms of Service';

  @override
  String get registerTermsAnd => '&';

  @override
  String get registerPrivacyLink => 'Privacy Policy';

  @override
  String get registerTermsRequired =>
      'Please accept the Terms of Service and Privacy Policy to continue';

  @override
  String registerConsentDocumentVersion(String version, String status) {
    return 'Version $version · $status';
  }

  @override
  String get registerLegalUnavailable =>
      'The Terms and Privacy Policy open on the FoxPassport web app, which is not configured yet.';

  @override
  String get registerConsentRecordFailed =>
      'Account created, but the acceptance record could not be saved.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Pick up where you left off.';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginNewHere => 'New here?';

  @override
  String get loginCreateAccountLink => 'Create an account';

  @override
  String get registerTitle => 'Join FoxPassport';

  @override
  String get registerSubtitle => 'Plan, book and live your next event.';

  @override
  String get registerButton => 'Create account';

  @override
  String get registerConfirmPassword => 'Confirm password';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get registerLoginLink => 'Log in';

  @override
  String get verifyHeadline => 'Check your email';

  @override
  String verifyBody(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get verifyBodyNoEmail => 'We emailed you a 6-digit code.';

  @override
  String get verifyCodeHint => 'Verification code';

  @override
  String get verifyButton => 'Verify';

  @override
  String get verifyResend => 'Resend code';

  @override
  String verifyResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authEmailPlaceholder => 'you@example.com';

  @override
  String get loginPasswordPlaceholder => 'Your password';

  @override
  String get loginPasswordUpdated =>
      'Password updated. Log in with your new password.';

  @override
  String registerStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get registerSignUpWithGoogle => 'Sign up with Google';

  @override
  String get registerSignUpWithFacebook => 'Sign up with Facebook';

  @override
  String get registerContinue => 'Continue';

  @override
  String get authFirstName => 'First name';

  @override
  String get authMiddleName => 'Middle name (optional)';

  @override
  String get authLastName => 'Last name';

  @override
  String get registerCodeBack => 'Change email';

  @override
  String get registerPasswordTitle => 'Set a password';

  @override
  String get registerPasswordSubtitle => 'Keep your bookings and tickets safe.';

  @override
  String get registerConfirmPlaceholder => 'Type it again';

  @override
  String get registerButtonHint =>
      'Turns on when every rule is ticked and both passwords match.';

  @override
  String get passwordRuleLength => '12+ characters';

  @override
  String get passwordRuleUpper => 'An uppercase letter';

  @override
  String get passwordRuleLower => 'A lowercase letter';

  @override
  String get passwordRuleNumber => 'A number';

  @override
  String get passwordRuleSymbol => 'A symbol, like ! or #';

  @override
  String get passwordsMatch => 'Match';

  @override
  String get verifyPasteHint => 'It fills in by itself when you paste it.';

  @override
  String get verifyWrongEmail => 'Wrong email?';

  @override
  String get forgotRemembered => 'Remembered it?';

  @override
  String get forgotBackToLogin => 'Back to log in';

  @override
  String resetBodyFor(String email) {
    return 'Enter the code we sent to $email';
  }

  @override
  String get resetDidntGet => 'Didn\'t get it?';

  @override
  String get forgotHeadline => 'Forgot your password?';

  @override
  String get forgotBody => 'No worries. We\'ll email you a reset code.';

  @override
  String get forgotButton => 'Send code';

  @override
  String get resetHeadline => 'Reset your password';

  @override
  String get resetBody => 'Enter your email and the code we sent to it.';

  @override
  String get resetCodeHint => 'Reset code';

  @override
  String get resetNewPassword => 'New password';

  @override
  String get resetConfirmPassword => 'Confirm password';

  @override
  String get resetButton => 'Update password';

  @override
  String get resetPasswordHeadline => 'Choose a new password';

  @override
  String get resetPasswordBody => 'Code checked. Now pick your new password.';

  @override
  String get resetChangeEmail => 'Change email';

  @override
  String get onboardingWebNotConfigured =>
      'This opens on the FoxPassport web app, which is not configured yet.';

  @override
  String get onboardingFriend => 'Friend';

  @override
  String get onboardingWelcome => 'Welcome, ';

  @override
  String get onboardingBackAgain => 'Back again, ';

  @override
  String get onboardingProfileSubtitleReturning =>
      'Update your profile or continue to manage your roles.';

  @override
  String get onboardingProfileSubtitleNew =>
      'Let\'s set up your profile first.';

  @override
  String get onboardingDisplayName => 'Display Name';

  @override
  String get onboardingDisplayNameHint => 'How others will see you';

  @override
  String get onboardingYourAddress => 'Your address';

  @override
  String get onboardingAddressHelp =>
      'Used to show you events, venues and Foxers near you.';

  @override
  String get onboardingCountry => 'Country';

  @override
  String get onboardingStateProvince => 'State / Province';

  @override
  String get onboardingCity => 'City';

  @override
  String get onboardingLoading => 'Loading…';

  @override
  String get onboardingSelectCountry => 'Select country…';

  @override
  String get onboardingSearchCountries => 'Search countries…';

  @override
  String get onboardingSelectCountryFirst => 'Select a country first';

  @override
  String get onboardingSelectState => 'Select state…';

  @override
  String get onboardingNoStates => 'No states here';

  @override
  String get onboardingSearchStates => 'Search states…';

  @override
  String get onboardingSelectStateFirst => 'Select a state first';

  @override
  String get onboardingSelectCity => 'Select city…';

  @override
  String get onboardingSearchCities => 'Search cities…';

  @override
  String get onboardingSelectCityFirst => 'Select a city first';

  @override
  String get onboardingDistrict => 'District';

  @override
  String get onboardingBarangay => 'Barangay';

  @override
  String get onboardingOptional => '— optional';

  @override
  String onboardingYourDistrict(String label) {
    return 'Your $label';
  }

  @override
  String onboardingAddMissing(String fields) {
    return 'Add your $fields to continue.';
  }

  @override
  String get onboardingFieldName => 'display name';

  @override
  String get onboardingFieldCountry => 'country';

  @override
  String get onboardingFieldCity => 'city';

  @override
  String get onboardingSaving => 'Saving…';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingIntentTitle => 'What brings you here?';

  @override
  String get onboardingIntentSubtitle =>
      'Choose how you plan to use FoxPassport.';

  @override
  String get onboardingIntentBookTitle => 'Book Events';

  @override
  String get onboardingIntentBookBody =>
      'Browse foxers, venues, and services to create your perfect event.';

  @override
  String get onboardingIntentFoxerTitle => 'Become a Foxer';

  @override
  String get onboardingIntentFoxerBody =>
      'Offer services, rent gear, list venues, or create events professionally.';

  @override
  String get onboardingIntentBothTitle => 'Both';

  @override
  String get onboardingIntentBothBody =>
      'Book events and apply to become a Foxer in the ecosystem.';

  @override
  String get onboardingRolesTitleHeld => 'Your roles';

  @override
  String get onboardingRolesTitlePending => 'Application submitted';

  @override
  String get onboardingRolesTitleChoose => 'Choose your role';

  @override
  String get onboardingRolesSubtitleHeld =>
      'Active roles are shown below. Apply for additional roles anytime.';

  @override
  String get onboardingRolesSubtitlePending =>
      'We\'re reviewing your application. You\'ll be notified once approved.';

  @override
  String get onboardingRolesSubtitleChoose =>
      'Select how you want to contribute. You can hold multiple roles over time.';

  @override
  String get onboardingFinishDashboard => 'Go to Dashboard';

  @override
  String get onboardingFinishHome => 'Back to Home';

  @override
  String get onboardingFinishSkip => 'Skip for now';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStepProfile => 'Profile';

  @override
  String get onboardingStepInterests => 'Interests';

  @override
  String get onboardingStepRoles => 'Roles';

  @override
  String onboardingStepSemantic(int number, String label) {
    return 'Step $number: $label';
  }

  @override
  String get onboardingStatusActive => 'ACTIVE';

  @override
  String get onboardingStatusReview => 'UNDER REVIEW';

  @override
  String get onboardingStatusRevision => 'NEEDS REVISION';

  @override
  String get onboardingRevisionCaption =>
      'One or more documents were flagged — tap to fix and resubmit.';

  @override
  String get onboardingPendingCaption =>
      'Under review. Tap to withdraw this application.';

  @override
  String get onboardingLearnApply => 'Learn more & apply';

  @override
  String onboardingUseQuery(String query) {
    return 'Use \"$query\"';
  }

  @override
  String get onboardingNoMatches => 'No matches';

  @override
  String get onboardingWhatYoullDo => 'What you\'ll do';

  @override
  String get onboardingWhatYoullNeed => 'What you\'ll need to apply';

  @override
  String get onboardingReviewNote =>
      'Our team reviews every application. If a document needs fixing, we\'ll flag just that one so you can resubmit it.';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get onboardingContinueApplication => 'Continue to application';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get sampleTag => 'Sample';

  @override
  String get seeAll => 'See all';

  @override
  String get homeYourNextNight => 'Your next night';

  @override
  String get homeOpenTicket => 'Open ticket';

  @override
  String get homeTileVenues => 'Venues';

  @override
  String get homeTileFoxers => 'Foxers';

  @override
  String get homeTileGear => 'Gear';

  @override
  String get homeTileMap => 'Map';

  @override
  String get homePickedForYou => 'Picked for you';

  @override
  String get homeLocationChoose => 'Choose location';

  @override
  String get homeLocationComingSoon => 'Location selection is coming soon.';

  @override
  String get homeNoResults => 'No listings found yet.';

  @override
  String get homeSearchPlanning => 'What are you planning?';

  @override
  String get homeVenuesNear => 'Venues near you';

  @override
  String get homeFoxersForNight => 'Foxers for your night';

  @override
  String get ticketToday => 'Today';

  @override
  String get ticketTomorrow => 'Tomorrow';

  @override
  String ticketInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'In $_temp0';
  }

  @override
  String get priceUnitHour => 'hr';

  @override
  String get priceUnitNight => 'night';

  @override
  String get priceUnitWeek => 'week';

  @override
  String get priceUnitMonth => 'month';

  @override
  String get priceUnitYear => 'year';

  @override
  String guestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'What do you feel like?';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchRecommended => 'Recommended';

  @override
  String get searchSuggestRooftop => 'Rooftop sunsets';

  @override
  String get searchSuggestPopular => 'Popular near you';

  @override
  String get searchSuggestAcoustic => 'Live acoustic sets';

  @override
  String get searchSuggestTonight => 'Tonight';

  @override
  String get searchSuggestGardenVenues => 'Garden venues for groups';

  @override
  String get searchSuggestGroups => 'Room for 30 or more';

  @override
  String get searchSuggestFreeEvents => 'Free events to join';

  @override
  String get searchSuggestFreeEntry => 'Free entry';

  @override
  String get searchEvents => 'Events';

  @override
  String get searchVenues => 'Venues';

  @override
  String get searchFoxers => 'Foxers';

  @override
  String searchNoMatches(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get searchMap => 'Map';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchFilterCity => 'City';

  @override
  String get searchFilterMinPrice => 'Minimum price';

  @override
  String get searchFilterMaxPrice => 'Maximum price';

  @override
  String get searchFilterMinCapacity => 'Minimum guests';

  @override
  String get searchChooseDates => 'Choose date range';

  @override
  String get searchSortBy => 'Sort by';

  @override
  String get searchSortRecommended => 'Recommended';

  @override
  String get searchSortPriceLow => 'Price: low to high';

  @override
  String get searchSortPriceHigh => 'Price: high to low';

  @override
  String get searchSortDateSoonest => 'Date: soonest';

  @override
  String get searchSortDateLatest => 'Date: latest';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchApplyFilters => 'Apply';

  @override
  String get searchInvalidFilter => 'Check the price and guest filters.';

  @override
  String get searchEventDetails => 'Event details';

  @override
  String get searchEventDate => 'Date';

  @override
  String get searchEventLocation => 'Location';

  @override
  String get searchEventGuests => 'Guests';

  @override
  String get searchEventPrice => 'Price';

  @override
  String get searchEventPlanLikeThis => 'Plan something like this';

  @override
  String get searchEventPlanHint =>
      'This event is already booked. Start your own and see what you can book.';

  @override
  String get searchNew => 'New';

  @override
  String get searchSaveItem => 'Save item';

  @override
  String get searchRemoveSavedItem => 'Remove saved item';

  @override
  String get messageFilterAll => 'All';

  @override
  String get messageFilterBookings => 'Bookings';

  @override
  String get messageFilterGroups => 'Groups';

  @override
  String get messageFilterFoxers => 'Foxers';

  @override
  String messageFoxerChatLine(String event) {
    return 'Foxers chat · $event';
  }

  @override
  String messageFoxerChatClosedLine(String event) {
    return 'Closed · $event';
  }

  @override
  String get messageFilterRequests => 'Requests';

  @override
  String get messagesEmpty => 'Your conversations will show up here.';

  @override
  String get inboxPinned => 'Pinned';

  @override
  String get inboxAllChats => 'All chats';

  @override
  String get inboxNoResults => 'No conversations match.';

  @override
  String get inboxRequestsNote =>
      'People you don\'t know yet. They won\'t know you\'ve seen their message until you reply.';

  @override
  String inboxRequestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count message requests',
      one: '1 message request',
    );
    return '$_temp0';
  }

  @override
  String get inboxAnd => ', ';

  @override
  String get messagesLoadFailed => 'Couldn\'t load messages.';

  @override
  String get messageSearchHint => 'Search messages';

  @override
  String get messageNew => 'New message';

  @override
  String get messageRequestAccept => 'Accept';

  @override
  String get messageRequestDecline => 'Decline';

  @override
  String get messageTypeHint => 'Type a message…';

  @override
  String get messageViewTicket => 'View ticket';

  @override
  String get messageBookingAbout => 'About this booking';

  @override
  String get messageSend => 'Send message';

  @override
  String get messageAttachPhoto => 'Attach a photo';

  @override
  String get messageCancelReply => 'Cancel reply';

  @override
  String get messageRequestAccepted => 'Message request accepted.';

  @override
  String get messageRequestDeclined => 'Message request declined.';

  @override
  String get messageActionUnavailable =>
      'Start a conversation from a Foxer or venue profile.';

  @override
  String get messageVenueInbox => 'Venue inbox';

  @override
  String get messageEventInbox => 'Event inbox';

  @override
  String get messageRequestPending => 'Wants to message you';

  @override
  String get messageSearchUnavailable =>
      'Search within conversations is not available yet.';

  @override
  String get messageOnline => 'Online';

  @override
  String get messageSeen => 'Seen';

  @override
  String get messageRoleProvider => 'Provider';

  @override
  String get messageRoleEventFoxer => 'Event Foxer';

  @override
  String get messageRoleVenueFoxer => 'Venue Foxer';

  @override
  String get priceUnitDay => 'day';

  @override
  String get comingSoonFilters => 'Filters are coming soon';

  @override
  String get comingSoonDetails => 'Details are coming soon';

  @override
  String get comingSoonMap => 'The map is coming soon';

  @override
  String get whereYoullBe => 'Where you\'ll be';

  @override
  String get locationAfterBooking => 'Exact location provided after booking';

  @override
  String get comingSoonWallet => 'Wallet passes are coming soon';

  @override
  String get comingSoonLeaderboard => 'The leaderboard is coming soon';

  @override
  String get ticketsTitle => 'Tickets';

  @override
  String get ticketsUpcoming => 'Upcoming';

  @override
  String get bookingsHistory => 'History';

  @override
  String get bookingsNextUp => 'Next up';

  @override
  String get bookingsHappeningNow => 'Happening now';

  @override
  String bookingsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String bookingsHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get bookingsLater => 'Later';

  @override
  String bookingsStartsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String get bookingsShowPass => 'Show pass';

  @override
  String get bookingsYourBooking => 'Your booking';

  @override
  String get bookingsYourPass => 'Your pass';

  @override
  String bookingsShowAtDoor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Admits $count. Show this at the door.',
      one: 'Admits 1. Show this at the door.',
    );
    return '$_temp0';
  }

  @override
  String get bookingsGettingThere => 'Getting there';

  @override
  String get bookingsYourGroup => 'Your group';

  @override
  String get bookingsPerks => 'Perks included';

  @override
  String get bookingsManage => 'Manage booking';

  @override
  String get ticketsPast => 'Past';

  @override
  String get ticketsEmptyUpcoming => 'No upcoming bookings yet';

  @override
  String get ticketsBrowseEvents => 'Browse events';

  @override
  String get ticketsEmptyPast => 'No past bookings yet';

  @override
  String get apiLoadFailed => 'We couldn\'t load this right now.';

  @override
  String get retry => 'Try again';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get authResetCodeSent => 'If that email exists, a code has been sent.';

  @override
  String get authPasswordUpdated => 'Password updated. Please log in.';

  @override
  String get authAccountCreated => 'Account created! Now pick a username.';

  @override
  String get authEmailVerified => 'Email verified. You can now log in.';

  @override
  String get authNewCodeSent => 'A new code is on its way.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get ticketDate => 'Date';

  @override
  String get ticketDoors => 'Doors';

  @override
  String get ticketGuests => 'Guests';

  @override
  String get ticketQrPending =>
      'Your QR appears once this booking is confirmed';

  @override
  String get ticketAddToWallet => 'Add to wallet';

  @override
  String get ticketDirections => 'Directions';

  @override
  String get ticketDirectionsAfterConfirm =>
      'Directions appear once this booking is confirmed.';

  @override
  String get ticketPlaceOffline =>
      'This is a private place, so its location isn\'t saved on your phone. Connect to see it.';

  @override
  String get directionsTitle => 'Directions';

  @override
  String get directionsFrom => 'Your location';

  @override
  String get directionsDrive => 'Drive';

  @override
  String get directionsWalk => 'Walk';

  @override
  String directionsArriveAt(String time) {
    return 'Arrive $time';
  }

  @override
  String directionsStartsAt(String time) {
    return 'Starts $time';
  }

  @override
  String directionsMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String directionsHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String directionsKm(String km) {
    return '$km km';
  }

  @override
  String directionsMeters(int meters) {
    return '$meters m';
  }

  @override
  String get directionsStart => 'Start';

  @override
  String get directionsEnd => 'End';

  @override
  String get directionsFollowing => 'Following your location';

  @override
  String get directionsRecenter => 'Re-center';

  @override
  String get directionsLocating => 'Finding where you are…';

  @override
  String get directionsNoLocation =>
      'Turn on location to see the route from where you are.';

  @override
  String get directionsNoRoute => 'No route was found from here.';

  @override
  String get directionsOpenMaps => 'Open in maps app';

  @override
  String get directionsMapsFailed =>
      'We couldn\'t open a maps app on this phone.';

  @override
  String get directionsArrivedTitle => 'You\'re here';

  @override
  String directionsArrivedBody(String event) {
    return 'You\'ve arrived at $event.';
  }

  @override
  String get directionsOpenPass => 'Open pass';

  @override
  String get directionsDone => 'Done';

  @override
  String directionsNavHeadTo(String place) {
    return 'Head to $place';
  }

  @override
  String directionsNavArrive(String place) {
    return 'Arrive at $place';
  }

  @override
  String directionsNavThen(String instruction) {
    return 'Then $instruction';
  }

  @override
  String directionsNavLeft(String distance, String time) {
    return '$distance · arrive $time';
  }

  @override
  String get directionsNavOverview => 'Route overview';

  @override
  String get ticketStatusConfirmed => 'Confirmed';

  @override
  String get ticketStatusPending => 'Pending';

  @override
  String get ticketStatusCompleted => 'Completed';

  @override
  String get ticketStatusCancelled => 'Cancelled';

  @override
  String get passportTitle => 'Passport';

  @override
  String get passportRepublic => 'Republic of Foxers';

  @override
  String get passportStamps => 'Stamps';

  @override
  String passportStampsCount(int have, int total) {
    return '$have of $total';
  }

  @override
  String get passportBadges => 'Badges';

  @override
  String get passportLeaderboard => 'Leaderboard';

  @override
  String get passportViewProfile => 'View my profile';

  @override
  String get passportLocked => 'Locked';

  @override
  String bookStepCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get spaceIndoor => 'Indoor';

  @override
  String get spaceOutdoor => 'Outdoor';

  @override
  String homeMessageFoxer(String name) {
    return 'Message $name';
  }

  @override
  String get messageSampleFoxer =>
      'This is a sample Foxer. Real Foxers show up here once there are some.';

  @override
  String get messageStartFailed => 'We couldn\'t open the chat. Try again.';

  @override
  String get messageYou => 'You: ';

  @override
  String get messageSentPost => 'Sent a post';

  @override
  String get messageSentAttachment => 'Sent an attachment';

  @override
  String get messageNow => 'now';

  @override
  String get messageEditedSuffix => 'edited';

  @override
  String get messageReply => 'Reply';

  @override
  String get messageEdit => 'Edit';

  @override
  String get messageDelete => 'Delete';

  @override
  String get messageReplyingTo => 'Replying to';

  @override
  String get messageEditing => 'Editing message';

  @override
  String get messageCancel => 'Cancel';

  @override
  String get messageMute => 'Mute notifications';

  @override
  String get messageUnmute => 'Unmute notifications';

  @override
  String get messagePinChat => 'Pin chat';

  @override
  String get messageUnpinChat => 'Unpin chat';

  @override
  String get messageMore => 'More';

  @override
  String get messageAttachSoon => 'Sharing photos is coming soon';

  @override
  String get messageOwnerSample =>
      'This is a sample venue, so there is no one to message.';

  @override
  String get messageDeletedConfirm => 'Delete this message?';

  @override
  String get messageTyping => 'typing…';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatMuteHint => 'Still shows in your inbox';

  @override
  String get chatPinHint => 'Pinned chats stay on top';

  @override
  String chatRequestNote(String name) {
    return '$name wants to message you. They won\'t know you\'ve seen this until you accept.';
  }

  @override
  String chatRequestWaiting(String name) {
    return 'Waiting for $name to accept your message request. You can send more once they do.';
  }

  @override
  String get chatRequestWaitingShort =>
      'They haven\'t accepted your message request yet.';

  @override
  String get chatViewProfile => 'View profile';

  @override
  String chatPhotosOf(int count, int max) {
    return '$count of $max';
  }

  @override
  String get chatReactLike => 'Like';

  @override
  String get chatReactLove => 'Love';

  @override
  String get chatReactHaha => 'Haha';

  @override
  String get chatReactCelebrate => 'Celebrate';

  @override
  String get chatReactThanks => 'Thanks';

  @override
  String get messageUploadFailed => 'We couldn\'t send the photo. Try again.';

  @override
  String get messageNewChatTitle => 'New message';

  @override
  String get messageNewChatSearch => 'Search Foxers';

  @override
  String get messageNewChatEmpty => 'No Foxers found.';

  @override
  String get homeNearYou => 'Near you';

  @override
  String get areaTitle => 'Where are you?';

  @override
  String get areaUseDevice => 'Use my current location';

  @override
  String get areaUseDeviceHint => 'Only while the app is open.';

  @override
  String areaUseProfile(String city) {
    return 'My city: $city';
  }

  @override
  String get areaOtherCity => 'Another city';

  @override
  String get areaOtherCityHint => 'Type a city';

  @override
  String get areaGo => 'Show';

  @override
  String get areaSetOnMap => 'Set it on the map';

  @override
  String get areaSetOnMapHint => 'Drag the map until the pin sits on your spot';

  @override
  String get areaSavedPlaces => 'Saved places';

  @override
  String get areaRecent => 'Recent areas';

  @override
  String get areaShowingHere => 'Showing events here now';

  @override
  String areaShowEventsIn(String area) {
    return 'Show events in $area';
  }

  @override
  String get areaPinLabel => 'Your spot';

  @override
  String get areaPinHint => 'Move the map to set your spot';

  @override
  String get areaPinYourSpot => 'Your spot';

  @override
  String get areaPinFinding => 'Finding this spot…';

  @override
  String get areaPinUnknown =>
      'We can\'t name this spot. Move the map a little.';

  @override
  String get areaPinConfirm => 'Confirm this spot';

  @override
  String get areaLocationDenied =>
      'Location is off for this app. Turn it on in Settings to use it.';

  @override
  String get areaLocationOff => 'Turn on location services to use this.';

  @override
  String get areaLocationFailed =>
      'We couldn\'t find your location. Try again.';

  @override
  String get locGateTitle => 'See what is near you';

  @override
  String get locGateBody =>
      'Share your location and FoxPassport shows the venues and Foxers around you. We only use it while the app is open, and you can change it any time in Settings.';

  @override
  String get locGateAllow => 'Use my location';

  @override
  String get locGateSkip => 'Not now';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLocation => 'Location';

  @override
  String get settingsLocationTitle => 'Where you are';

  @override
  String get settingsLocationDevice => 'Current location';

  @override
  String get settingsLocationNone => 'Not set';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSocial => 'Social';

  @override
  String get settingsSpacesRoles => 'Spaces and roles';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsBlockedUsersHint =>
      'People who can\'t send you a follow request';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsChangePasswordHint =>
      'Use a new password to keep your account safe';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountHint => 'Permanently remove your account';

  @override
  String get spaceCitizen => 'Citizen';

  @override
  String get spaceVenue => 'Venue';

  @override
  String get spaceEvent => 'Event';

  @override
  String get spaceCitizenHint => 'Browse, plan and book';

  @override
  String get spaceVenueHint => 'Your venues and the requests for them';

  @override
  String get spaceEventHint => 'Your events and guest check-in';

  @override
  String get spaceSwitchTitle => 'Switch space';

  @override
  String get spaceSwitchLine =>
      'Your profile, tabs and tools change with the space.';

  @override
  String get spacePending => 'Pending';

  @override
  String get spacePendingHint => 'Waiting for admin approval';

  @override
  String get spaceNotASpace => 'Not a space';

  @override
  String get spaceApplyForRole => 'Apply for another role';

  @override
  String get spaceSwitchHint =>
      'You hold more than one role. Choose where to work.';

  @override
  String spaceNowIn(String space) {
    return 'Now in $space';
  }

  @override
  String get spaceManageOnWeb => 'Manage on the web';

  @override
  String get spaceTabRequests => 'Requests';

  @override
  String get spaceTabVenues => 'Venues';

  @override
  String get spaceTabEvents => 'Events';

  @override
  String get spaceTabCheckIn => 'Check-in';

  @override
  String get spaceTabOverview => 'Dashboard';

  @override
  String get spaceTabCalendar => 'Calendar';

  @override
  String get spaceTabEarnings => 'Earnings';

  @override
  String get spaceTabMore => 'More';

  @override
  String get venueKpiLive => 'Venues live';

  @override
  String venueKpiLiveValue(int live, int total) {
    return '$live of $total';
  }

  @override
  String get venueKpiUpcoming => 'Bookings, next 30 days';

  @override
  String get venueKpiPaid => 'Paid out';

  @override
  String get venueKpiPending => 'Pending payouts';

  @override
  String get venueNeedsReply => 'Needs your reply';

  @override
  String get venueSeeAll => 'See all';

  @override
  String get venueNothingWaiting => 'Nothing is waiting for you.';

  @override
  String get venueComingUp => 'Coming up at your venues';

  @override
  String get venueNothingUpcoming => 'No bookings in the next 30 days.';

  @override
  String get venueQuickActions => 'Quick actions';

  @override
  String get venueQuickCheckIn => 'Check in a guest';

  @override
  String get venueQuickCloseDay => 'Close a day';

  @override
  String get venueQuickAddVenue => 'Add a venue';

  @override
  String get venueAddVenue => 'Add venue';

  @override
  String get esTitleNew => 'New event';

  @override
  String get esTitleEdit => 'Edit event';

  @override
  String get esStepBasics => 'Basics';

  @override
  String get esStepLocation => 'Location';

  @override
  String get esStepPackage => 'Package';

  @override
  String get esStepReview => 'Review';

  @override
  String get esTitle => 'Event title';

  @override
  String get esCategory => 'Category';

  @override
  String get esCatCorporate => 'Corporate';

  @override
  String get esCatBirthday => 'Birthday';

  @override
  String get esCatWedding => 'Wedding';

  @override
  String get esCatSocial => 'Social';

  @override
  String get esCatOther => 'Other';

  @override
  String get esCatOtherHint => 'Please specify the event category';

  @override
  String get esDescription => 'Description';

  @override
  String esWordCount(int count) {
    return '$count / 500 words';
  }

  @override
  String esWordsToGo(int count) {
    return '$count more to reach 100';
  }

  @override
  String get esAttendees => 'Max attendees';

  @override
  String get esBilling => 'Price charged';

  @override
  String get packagePerDay => 'Per day';

  @override
  String get packagePerEvent => 'Per event';

  @override
  String get esBillingPerDayHint =>
      'Your listings\' prices, charged for each day booked.';

  @override
  String get esBillingPerEventHint =>
      'One price you set for the whole event, fees included, however many days. Your Suppliers are paid their own rates from it for the days they work: a booking it can\'t cover is refused until you raise it.';

  @override
  String get esEventPrice => 'Price for the whole event (₱)';

  @override
  String get esNeedsEventPrice =>
      'Set the price of the whole event before saving.';

  @override
  String get esPolicy => 'Cancellation policy';

  @override
  String get esLocationHint =>
      'Where the event takes place. Choosing a venue fills this in for you.';

  @override
  String get esPhotosHint => 'Up to 5 photos. Five is recommended.';

  @override
  String get esPackageTitle => 'Core package';

  @override
  String get esPackageHint => 'The venue and everything your event includes.';

  @override
  String get esVenueSlot => 'Venue or place';

  @override
  String get esOrPlace => 'Or hold it at one of your own places.';

  @override
  String get esNoVenue => 'No venue yet';

  @override
  String get esPinTitle => 'Choose a new map pin';

  @override
  String get esPinBody =>
      'We removed the old pin to keep your private place private. Everyone can see the new one.';

  @override
  String get esPinUseVenue => 'Use this venue\'s location';

  @override
  String get esPinOrHere =>
      'Or use your current location in the Location step.';

  @override
  String get esPinChosen =>
      'New map pin chosen. Everyone can see it once the event is public.';

  @override
  String get esNeedsPin => 'Choose a new map pin for your event first.';

  @override
  String get esChooseVenue => 'Choose a venue';

  @override
  String get esAdd => 'Add to package';

  @override
  String get esPackageEmpty => 'Nothing else added yet.';

  @override
  String esEditItem(String name) {
    return 'Edit $name';
  }

  @override
  String get esAgreedPrice => 'Agreed price';

  @override
  String esListed(String price) {
    return 'Listed: $price';
  }

  @override
  String get esOptional => 'Optional';

  @override
  String get inviteLeave => 'Leave';

  @override
  String get inviteLeaveTitle => 'Why leave this package?';

  @override
  String inviteLeft(String package) {
    return 'You left $package.';
  }

  @override
  String esExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left to answer',
      one: '1 day left to answer',
    );
    return '$_temp0';
  }

  @override
  String get esExpiresToday => 'Last day to answer';

  @override
  String get esInviteExpired => 'Expired';

  @override
  String get esSwap => 'Swap';

  @override
  String get esRemoveShort => 'Remove';

  @override
  String get esReadySuppliers => 'Every required Supplier accepted';

  @override
  String esWaitingOn(String names) {
    return 'Waiting on $names. Save, and send for review once they accept.';
  }

  @override
  String get openPackagesTitle => 'Open packages';

  @override
  String get openPackagesHint =>
      'Packages Event Foxers are putting together. Apply with one of your listings.';

  @override
  String get openPackagesEmpty =>
      'No open packages right now. When an Event Foxer starts one, it shows up here.';

  @override
  String openUpToGuests(int count) {
    return 'up to $count guests';
  }

  @override
  String get openSpotVenue => 'Venue';

  @override
  String openSpotTaken(String spot) {
    return '$spot · taken';
  }

  @override
  String get openTaken => 'Taken';

  @override
  String get openYouApplied => 'You applied · waiting for the Event Foxer';

  @override
  String get openPackageTitle => 'Open package';

  @override
  String get openSpotsTitle => 'In this package';

  @override
  String get openNoLines => 'Nothing in it yet.';

  @override
  String get openSpotFrees =>
      'A taken spot opens again if its Supplier declines or is removed.';

  @override
  String get openApply => 'Apply';

  @override
  String get openNoListings => 'No live listing to apply with';

  @override
  String get openWithdraw => 'Withdraw application';

  @override
  String get openWithdrawn => 'Application withdrawn.';

  @override
  String get openApplyTitle => 'Apply to this package';

  @override
  String get openYourListing => 'Your listing';

  @override
  String openChoiceTaken(String spot) {
    return '$spot already taken';
  }

  @override
  String get openChoiceApplied => 'Already applied with this';

  @override
  String get openPriceIsYours =>
      'The price is your listing\'s own. Change it on the listing.';

  @override
  String get openMessageLabel => 'Message to the Event Foxer (optional)';

  @override
  String get openSend => 'Send application';

  @override
  String get openApplied => 'Application sent.';

  @override
  String get openApplications => 'Applications';

  @override
  String get openApplicationsTitle => 'Applications';

  @override
  String get openAcceptCloses =>
      'Accepting one fills its spot and closes the others for it.';

  @override
  String get openNoApplications =>
      'No applications yet. Providers and venues see your package in Open packages.';

  @override
  String get openAccept => 'Accept';

  @override
  String openAccepted(String name) {
    return '$name joined your package.';
  }

  @override
  String get openDeclineTitle => 'Why not this one?';

  @override
  String get openDeclineSeen => 'The applicant sees your reason.';

  @override
  String get openSpotFilled => 'Spot filled by another';

  @override
  String get openWithdrawnStatus => 'Withdrawn';

  @override
  String get esInviteAccepted => 'Accepted';

  @override
  String get esInviteWaiting => 'Waiting';

  @override
  String get esInviteDeclined => 'Declined';

  @override
  String esInviteReasonNote(String reason, String note) {
    return '$reason: “$note”';
  }

  @override
  String get invitesEmptyVenue =>
      'No package invites for your venues yet. When an Event Foxer wants one in a package, it shows up here.';

  @override
  String get invitesEmptyGear =>
      'No package invites for your gear yet. When an Event Foxer wants it in a package, it shows up here.';

  @override
  String get invitesEmptyServices =>
      'No package invites for your services yet. When an Event Foxer wants one in a package, it shows up here.';

  @override
  String get esRemove => 'Remove from package';

  @override
  String get esDone => 'Done';

  @override
  String get esCostVenue => 'Venue';

  @override
  String get esCostTalent => 'Talent';

  @override
  String get esCostServices => 'Services and equipment';

  @override
  String get esCostTotal => 'Package cost';

  @override
  String get esMargin => 'Margin';

  @override
  String get esSuggested => 'Suggested price';

  @override
  String get esPickVenues => 'Venues';

  @override
  String get esPickTalent => 'Talent';

  @override
  String get esPickServices => 'Services';

  @override
  String get esPickEquipment => 'Equipment';

  @override
  String get esPickSearch => 'Search';

  @override
  String get esPickNone => 'Nothing found.';

  @override
  String get esPickMore => 'Load more';

  @override
  String get esAdded => 'Added';

  @override
  String get esAccessApproved => 'Joins at once';

  @override
  String get esAccessRequest => 'Sends a request';

  @override
  String esToastAdded(String name) {
    return 'Added $name to your package';
  }

  @override
  String esToastDuplicate(String name) {
    return '$name is already in your package';
  }

  @override
  String get esToastOneVenue =>
      'Only one venue can be in the package. Remove the existing venue first.';

  @override
  String get esReadyTitle => 'Event title';

  @override
  String get esReadyCategory => 'Category selected';

  @override
  String get esReadyOther => 'Say what kind of event it is';

  @override
  String get esReadyVenue => 'Venue or place chosen';

  @override
  String get esReadyGallery => '5 photos';

  @override
  String get esReadyDescription => '100+ word description';

  @override
  String get esRequired => 'Required';

  @override
  String get esRecommended => 'Recommended';

  @override
  String esScore(int pct) {
    return '$pct% ready';
  }

  @override
  String get esNotDraft =>
      'This event has already been sent for review, so you can only save changes.';

  @override
  String get esSaveDraft => 'Save as draft';

  @override
  String get esSubmit => 'Send for review';

  @override
  String get esSaveChanges => 'Save changes';

  @override
  String get esSavedDraft => 'Draft saved.';

  @override
  String get esSubmitted => 'Sent for review.';

  @override
  String get esSavedChanges => 'Changes saved.';

  @override
  String get esNeedsTitle => 'Add an event title before saving.';

  @override
  String get esSaveFailed => 'We couldn\'t save that. Try again.';

  @override
  String get esPhotoFailed => 'That photo didn\'t upload. Try again.';

  @override
  String get esPartial =>
      'Saved, but some items could not be added. Fix them and send it again.';

  @override
  String esProblemLine(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get esEditEvent => 'Edit event';

  @override
  String get esViewPublic => 'View public page';

  @override
  String get eventsSearchHint => 'Search your events';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String eventsCountOf(int shown, int total) {
    return '$shown of $total events';
  }

  @override
  String get eventsNoMatch => 'No events match.';

  @override
  String eventsInvitesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venue invitations are waiting',
      one: '1 venue invitation is waiting',
    );
    return '$_temp0';
  }

  @override
  String eventsInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events are in review',
      one: '1 event is in review',
    );
    return '$_temp0';
  }

  @override
  String eventNeedsDeclined(String supplier, String event) {
    return '$supplier declined $event. Pick a replacement.';
  }

  @override
  String eventNeedsDateBlocked(String supplier, String event) {
    return '$supplier blocked a day of $event. Pick another venue or date.';
  }

  @override
  String eventNeedsBusy(String supplier, String event) {
    return '$supplier is busy with another booking and left $event. Pick a replacement.';
  }

  @override
  String eventNeedsUnavailable(String item, String event) {
    return '$item is no longer available for $event. Pick a replacement.';
  }

  @override
  String eventNeedsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more need a replacement',
      one: 'and 1 more event needs a replacement',
    );
    return '$_temp0';
  }

  @override
  String get bookedEventTitle => 'Booked event';

  @override
  String get bookedEventNeeds => 'This event needs a replacement';

  @override
  String get bookedEventNeedsBody =>
      'A Supplier is no longer available for it. Pick a replacement, or ask the Supplier.';

  @override
  String get bookedEventSuppliers => 'Suppliers';

  @override
  String get bookedEventNone => 'No Suppliers are booked for this event yet.';

  @override
  String get bookedReasonDeclined => 'Declined this event';

  @override
  String get bookedReasonDateBlocked => 'Blocked a day of this event';

  @override
  String get bookedReasonBusy => 'Busy with another booking';

  @override
  String get bookedReasonUnavailable => 'No longer available';

  @override
  String get hostDeclineButton => 'I can\'t run this event';

  @override
  String get hostDeclineTitle => 'Decline this event?';

  @override
  String get hostDeclineBody =>
      'The citizen and every Supplier are told, and the booking ends. Nothing was charged. You cannot undo this.';

  @override
  String get hostDeclineDone =>
      'You declined. The citizen and the Suppliers were told.';

  @override
  String get hostDeclineAction => 'Decline this event';

  @override
  String get bookedEventNotFound => 'We could not find that event.';

  @override
  String eventsDeclined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events were declined',
      one: '1 event was declined',
    );
    return '$_temp0';
  }

  @override
  String eventsDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts to finish',
      one: '1 draft to finish',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewOnWeb => 'New event';

  @override
  String get overviewAttention => 'Needs your attention';

  @override
  String get overviewAllClear => 'You\'re all caught up.';

  @override
  String overviewPartnersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partner applications are waiting',
      one: '1 partner application is waiting',
    );
    return '$_temp0';
  }

  @override
  String overviewVenuesInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues are in review',
      one: '1 venue is in review',
    );
    return '$_temp0';
  }

  @override
  String overviewVenuesDeclined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues were declined',
      one: '1 venue was declined',
    );
    return '$_temp0';
  }

  @override
  String overviewVenuesDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts to finish',
      one: '1 draft to finish',
    );
    return '$_temp0';
  }

  @override
  String venueNeedsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests need an answer',
      one: '1 request needs an answer',
    );
    return '$_temp0';
  }

  @override
  String get venueNeedsText =>
      'An Event Foxer wants your venue for a package. Answer in time or the request expires.';

  @override
  String get venueReviewRequests => 'Review requests';

  @override
  String get venueKpiUpcomingShort => 'Upcoming';

  @override
  String get venuePayoutSetupText =>
      'Link your bank so earnings can reach you.';

  @override
  String overviewGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String overviewGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String overviewGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get overviewGreetingNoName => 'Welcome back';

  @override
  String get firstStepHost => 'Get approved to host at a venue';

  @override
  String get firstStepEvent => 'Build your first event';

  @override
  String get firstStepGear => 'List your first item';

  @override
  String get firstStepService => 'List your first service';

  @override
  String get firstStepsTitle => 'Getting started';

  @override
  String firstStepsDone(int done, int total) {
    return '$done of $total steps done';
  }

  @override
  String get firstStepVenue => 'List your first venue';

  @override
  String get firstStepPayout => 'Connect your payout account';

  @override
  String get firstStepPartner => 'Approve an Event Foxer';

  @override
  String get overviewTodayAhead => 'Today and coming up';

  @override
  String get overviewToday => 'Today';

  @override
  String get overviewNumbers => 'Numbers';

  @override
  String calendarAllVenuesCount(int count) {
    return 'All venues ($count)';
  }

  @override
  String get calendarShowAllVenues => 'Show all venues';

  @override
  String get venuesSearchHint => 'Search by name or city';

  @override
  String get venuesSearchClear => 'Clear search';

  @override
  String venuesFilterAll(int count) {
    return 'All $count';
  }

  @override
  String venuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues',
      one: '1 venue',
    );
    return '$_temp0';
  }

  @override
  String venuesCountOf(int shown, int total) {
    return '$shown of $total venues';
  }

  @override
  String get venuesNoMatch => 'No venues match.';

  @override
  String get partnersTitle => 'Partners';

  @override
  String get promotionsTitle => 'Promotions';

  @override
  String get promotionsLoadFailed => 'Could not load your promotions.';

  @override
  String get promotionsEmpty => 'No promotions yet';

  @override
  String get promotionsEmptyBody =>
      'Offer a discount on a venue to draw more bookings.';

  @override
  String get promotionNew => 'New promotion';

  @override
  String get promotionVenue => 'Venue';

  @override
  String get promotionName => 'Name';

  @override
  String get promotionPercent => 'Percent off';

  @override
  String get promotionFixed => 'Amount off';

  @override
  String get promotionValue => 'Discount';

  @override
  String get promotionAutoApply => 'Apply automatically';

  @override
  String get promotionAutoApplyHint =>
      'Guests get it at checkout without a code.';

  @override
  String get promotionCreate => 'Create promotion';

  @override
  String get promotionCreated => 'Promotion created.';

  @override
  String get promotionDeleted => 'Promotion removed.';

  @override
  String get promotionDelete => 'Remove';

  @override
  String promotionDeleteTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get promotionDeleteBody => 'Guests will no longer get this discount.';

  @override
  String get promotionNoVenue => 'Add a venue first.';

  @override
  String get promotionActionFailed => 'Something went wrong. Try again.';

  @override
  String promotionPercentOff(String value) {
    return '$value% off';
  }

  @override
  String promotionAmountOff(String amount) {
    return '$amount off';
  }

  @override
  String get promotionAuto => 'automatic';

  @override
  String get partnersIntroMayor =>
      'Event Foxers who want to run events at your venues.';

  @override
  String get partnersIntroEvent => 'The venues you can run your events at.';

  @override
  String get partnersNeedsAnswer => 'Needs your answer';

  @override
  String get partnersWaitingForThem => 'Waiting for them';

  @override
  String get partnersActive => 'Active';

  @override
  String get partnersPast => 'Past';

  @override
  String get partnersEmpty => 'No partners yet.';

  @override
  String partnersApplied(String name, String venue) {
    return '$name applied to host at $venue';
  }

  @override
  String partnersYouInvited(String name, String venue) {
    return 'You invited $name to host at $venue';
  }

  @override
  String partnersInvitedYou(String venue) {
    return '$venue invited you to host events there';
  }

  @override
  String partnersYouApplied(String venue) {
    return 'You applied to host at $venue';
  }

  @override
  String partnersActiveAt(String name, String venue) {
    return '$name at $venue';
  }

  @override
  String partnersAgreedPrice(String price) {
    return 'Agreed price: $price';
  }

  @override
  String get partnersApprove => 'Approve';

  @override
  String get partnersAccept => 'Accept';

  @override
  String get partnersReject => 'Reject';

  @override
  String get partnersDecline => 'Decline';

  @override
  String get partnersWithdraw => 'Withdraw';

  @override
  String get partnersRevoke => 'End partnership';

  @override
  String get partnersRevokeTitle => 'End this partnership?';

  @override
  String partnersRevokeBody(String name, String venue) {
    return '$name will no longer be partnered with $venue.';
  }

  @override
  String get partnersRejectTitle => 'Say no to this?';

  @override
  String get partnersRejectBody => 'They will be told you said no.';

  @override
  String get partnersApproved => 'Done. They\'ve been told.';

  @override
  String get partnersRejected => 'Declined. They\'ve been told.';

  @override
  String get partnersWithdrawn => 'Withdrawn.';

  @override
  String get partnersRevoked => 'Partnership ended.';

  @override
  String get partnersActionFailed => 'That didn\'t go through. Try again.';

  @override
  String get partnersStatusRejected => 'Declined';

  @override
  String get partnersStatusRevoked => 'Ended';

  @override
  String get venueApplyToHost => 'Apply to host events here';

  @override
  String get venueHostingHere => 'You host events here';

  @override
  String get partnersOpenRow => 'Venue partners';

  @override
  String get partnersInvite => 'Invite an Event Foxer';

  @override
  String get partnersInviteTitle => 'Choose an Event Foxer';

  @override
  String get partnersInviteHint => 'Search Event Foxers';

  @override
  String get partnersInviteNone => 'No Event Foxers found.';

  @override
  String get partnersChooseVenue => 'Which venue?';

  @override
  String get partnersInviteNoVenue =>
      'You need a live venue to invite someone.';

  @override
  String partnersInviteConfirmTitle(String name) {
    return 'Invite $name?';
  }

  @override
  String partnersInviteConfirmBody(String venue) {
    return 'They\'ll be asked to host events at $venue.';
  }

  @override
  String get partnersInviteAction => 'Invite';

  @override
  String get partnersInviteSent => 'Invitation sent.';

  @override
  String get partnersApply => 'Apply to a venue';

  @override
  String get partnersApplyTitle => 'Choose a venue';

  @override
  String get partnersSearchHint => 'Search venues';

  @override
  String get partnersApplyNone => 'No venues found.';

  @override
  String get partnersAlready => 'Already on your list';

  @override
  String partnersApplyConfirmTitle(String venue) {
    return 'Apply to $venue?';
  }

  @override
  String get partnersApplyConfirmBody =>
      'The venue\'s Mayor will be asked to approve.';

  @override
  String get partnersApplyAction => 'Apply';

  @override
  String get partnersApplySent => 'Applied. The Mayor has been told.';

  @override
  String get studioTitleNew => 'New venue';

  @override
  String get studioTitleEdit => 'Edit venue';

  @override
  String get studioStepBasics => 'Basics';

  @override
  String get studioStepLocation => 'Location';

  @override
  String get studioStepAvailability => 'Availability';

  @override
  String get studioAvailabilityHint =>
      'Tap a day to close it, and again to open it. Citizens can\'t book closed days.';

  @override
  String get studioAvailabilityHintSaved =>
      'Tap an open day to close it, and again to open it. Booked days stay as they are. Changes save at once.';

  @override
  String get studioDayBooked => 'Booked';

  @override
  String get studioDayClosed => 'Closed by you';

  @override
  String get studioDayOpen => 'Open';

  @override
  String studioDaysClosedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days closed',
      one: '1 day closed',
      zero: 'No days closed',
    );
    return '$_temp0';
  }

  @override
  String get studioDayFailed => 'That day didn\'t change. Try again.';

  @override
  String get studioPrevMonth => 'Previous month';

  @override
  String get studioNextMonth => 'Next month';

  @override
  String studioDaySemantics(String date, String state) {
    return '$date, $state';
  }

  @override
  String get studioStepReview => 'Review';

  @override
  String get studioName => 'Venue name';

  @override
  String get studioDescription => 'Describe your venue';

  @override
  String get studioCapacity => 'Capacity (guests)';

  @override
  String get studioCategory => 'Type of venue';

  @override
  String get studioCategoryIndoor => 'Indoor';

  @override
  String get studioCategoryOutdoor => 'Outdoor';

  @override
  String get studioCategoryHotel => 'Hotel';

  @override
  String get studioCategoryBeachResort => 'Beach resort';

  @override
  String get studioCategoryGarden => 'Garden';

  @override
  String get studioCategoryMix => 'Indoor and outdoor';

  @override
  String get studioCategoryOther => 'Other';

  @override
  String get studioAddress => 'Street address';

  @override
  String get studioCity => 'City';

  @override
  String get studioDistrict => 'Barangay';

  @override
  String get studioMissingDistrict => 'Province, city and barangay';

  @override
  String get studioState => 'State or province';

  @override
  String get studioCountry => 'Country';

  @override
  String get studioServiceArea => 'Service area';

  @override
  String get studioServiceAreaHint =>
      'Tap the map to drop a pin where your venue is, then set how far around it your area reaches.';

  @override
  String get studioRadius => 'Radius';

  @override
  String get studioCoverage => 'Where is it available?';

  @override
  String get coverageLocal => 'Local';

  @override
  String get coverageLocalHint => 'Within the immediate locality or barangay.';

  @override
  String get coverageMunicipal => 'Municipal';

  @override
  String get coverageMunicipalHint => 'Within the municipality or town.';

  @override
  String get coverageCity => 'City-wide';

  @override
  String get coverageCityHint => 'Throughout the city.';

  @override
  String get coverageProvince => 'Province-wide';

  @override
  String get coverageProvinceHint => 'Across the entire province.';

  @override
  String get coverageNational => 'National';

  @override
  String get coverageNationalHint => 'Throughout the country.';

  @override
  String get coverageInternational => 'International';

  @override
  String get coverageInternationalHint => 'Across more than one country.';

  @override
  String get venueCoverageLabel => 'Available';

  @override
  String studioRadiusValue(int meters) {
    return '$meters m';
  }

  @override
  String studioOverlap(String names) {
    return 'This area overlaps $names. Move the pin or shrink the radius.';
  }

  @override
  String get studioNoPin => 'No pin yet';

  @override
  String get studioPhotosHint =>
      'Add 1 to 5 photos. You can pick several at once. The first is the cover.';

  @override
  String get studioAddPhotos => 'Add photos';

  @override
  String get studioPhotoUploading => 'Uploading photo';

  @override
  String get studioPhotoFailed => 'That photo didn\'t upload. Try again.';

  @override
  String get studioIncluded => 'What guests get';

  @override
  String get studioSpaceType => 'Spaces';

  @override
  String get studioAmenities => 'Amenities';

  @override
  String get studioTechAv => 'Tech and AV';

  @override
  String get studioStaffing => 'Staffing';

  @override
  String get studioPolicies => 'House rules';

  @override
  String get studioAddCustom => 'Add your own';

  @override
  String get studioPrice => 'Price';

  @override
  String get studioBillingRate => 'Charged';

  @override
  String get studioRateHourly => 'Hourly';

  @override
  String get studioRateDaily => 'Daily';

  @override
  String get studioRateWeekly => 'Weekly';

  @override
  String get studioRateMonthly => 'Monthly';

  @override
  String get studioRateYearly => 'Yearly';

  @override
  String get studioRateOneTime => 'One time';

  @override
  String get studioExtraGuest => 'Extra guest fee (optional)';

  @override
  String get studioCancellation => 'Cancellation policy';

  @override
  String get studioCancelFlexible => 'Flexible';

  @override
  String get studioCancelFlexibleHint =>
      'Guests get some or all of their money back if they cancel in time.';

  @override
  String get studioCancelNonRefundable => 'Non-refundable';

  @override
  String get studioCancelNonRefundableHint =>
      'Guests get nothing back if they cancel.';

  @override
  String get studioCancelRefund => 'Refund';

  @override
  String get studioCancelDeadline => 'If they cancel at least';

  @override
  String studioCancelPercent(int percent) {
    return '$percent%';
  }

  @override
  String studioCancelBefore(String when) {
    return '$when before';
  }

  @override
  String studioCancelPreview(String terms) {
    return 'Guests will see: $terms';
  }

  @override
  String cancelTermsFlexible(int percent, String when) {
    return '$percent% refund if cancelled at least $when before the booking.';
  }

  @override
  String get cancelTermsNonRefundable =>
      'Non-refundable: no refund if the booking is cancelled.';

  @override
  String cancelTermsHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String cancelTermsDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get studioReviewReady => 'Ready to send for review';

  @override
  String get studioReviewMissing => 'Still to fill in';

  @override
  String get studioMissingName => 'Venue name';

  @override
  String get studioMissingCategory => 'Type of venue';

  @override
  String get studioMissingDescription => 'Description';

  @override
  String get studioMissingCapacity => 'Capacity';

  @override
  String get studioMissingAddress => 'Address, city and country';

  @override
  String get studioMissingLocation => 'A pin on the map';

  @override
  String get studioMissingPhotos => 'At least one photo';

  @override
  String get studioMissingPrice => 'A price';

  @override
  String get studioRequiredField => 'Required';

  @override
  String studioStepNeeds(String items) {
    return 'Fill in to continue: $items';
  }

  @override
  String get studioNext => 'Continue';

  @override
  String get studioBack => 'Back';

  @override
  String get studioSaveDraft => 'Save as draft';

  @override
  String get studioSubmit => 'Send for review';

  @override
  String get studioSaveChanges => 'Save changes';

  @override
  String get studioSavedDraft => 'Draft saved.';

  @override
  String get studioSaveDraftShort => 'Save draft';

  @override
  String studioStepLabel(int n, String name) {
    return '$n · $name';
  }

  @override
  String studioNoteDraft(int n, int total) {
    return 'Step $n of $total · Nothing is public until you submit it for review.';
  }

  @override
  String studioNoteLive(int n, int total) {
    return 'Step $n of $total · Changes show once you save them.';
  }

  @override
  String get studioDraftNeedsName =>
      'Add the venue\'s name first, then you can save it as a draft.';

  @override
  String get studioLeaveTitle => 'Leave without saving?';

  @override
  String get studioLeaveBody =>
      'Your changes aren\'t saved yet. Save them as a draft to come back to later.';

  @override
  String get studioLeaveKeep => 'Keep editing';

  @override
  String get studioLeaveDiscard => 'Discard';

  @override
  String get studioSubmitted =>
      'Sent for review. We\'ll tell you when it\'s live.';

  @override
  String get studioSavedChanges => 'Changes saved.';

  @override
  String get studioSaveFailed => 'We couldn\'t save that. Try again.';

  @override
  String get studioOverlapRefused =>
      'Another venue already covers part of this area. Move the pin.';

  @override
  String get studioLiveNote =>
      'This venue is live. Your changes show to guests as soon as you save.';

  @override
  String get studioUseMyLocation => 'Use my current location';

  @override
  String get studioLocateDenied =>
      'Location is off for this app. Allow it in your phone\'s settings, or tap the map instead.';

  @override
  String get studioLocateOff =>
      'Turn on your phone\'s location, or tap the map instead.';

  @override
  String get studioLocateFailed =>
      'We couldn\'t find where you are. Tap the map instead.';

  @override
  String studioPhotoFailedWhy(String reason) {
    return 'That photo didn\'t upload: $reason';
  }

  @override
  String studioPhotosFailed(int count) {
    return '$count photos didn\'t upload. Try again.';
  }

  @override
  String studioPhotosFailedWhy(int count, String reason) {
    return '$count photos didn\'t upload: $reason';
  }

  @override
  String get studioMapNeedsToken =>
      'The map isn\'t available, so the pin can\'t be placed.';

  @override
  String get venueHubEdit => 'Edit details';

  @override
  String get venueHubEditHint => 'Name, photos, location, pricing';

  @override
  String get venueHubAvailability => 'Availability';

  @override
  String get venueHubAvailabilityHint => 'See bookings and close days';

  @override
  String get venueHubPublic => 'View public page';

  @override
  String get venueHubPublicHint => 'How guests see it';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsPending => 'Pending';

  @override
  String get earningsPaid => 'Paid out';

  @override
  String get earningsRecent => 'Recent payouts';

  @override
  String get earningsNone =>
      'No payouts yet. They appear after a guest is checked in.';

  @override
  String get earningsSetup => 'Payout setup';

  @override
  String get earningsSetupReady => 'Payouts are on';

  @override
  String get earningsSetupReadyHint => 'You\'ll be paid to your bank account.';

  @override
  String get earningsSetupStart => 'Set up payouts';

  @override
  String get earningsSetupFinish => 'Finish payout setup';

  @override
  String get earningsSetupHint =>
      'Opens Stripe\'s secure form. It asks for your bank and identity details.';

  @override
  String get payoutSetupFailed =>
      'Couldn\'t open payout setup. Check your connection and try again.';

  @override
  String get payoutPending => 'Pending';

  @override
  String get payoutPaid => 'Paid';

  @override
  String get payoutFailed => 'Failed';

  @override
  String get payoutSourceVenue => 'Venue booking';

  @override
  String get payoutSourceOther => 'Other';

  @override
  String get payoutUpcomingTitle => 'Upcoming payouts';

  @override
  String get payoutUpcomingEmpty => 'No upcoming payouts.';

  @override
  String get payoutUpcomingLoadFailed => 'Upcoming payouts couldn\'t load.';

  @override
  String get payoutUpcomingGear => 'Gear booking';

  @override
  String get payoutUpcomingService => 'Service booking';

  @override
  String get payoutWaitOnHold => 'On hold. Contact support for details.';

  @override
  String get payoutWaitBookingDisputed =>
      'Waiting: the client reported a problem, and our team is reviewing it.';

  @override
  String get payoutWaitPaymentDisputed =>
      'Waiting: the client\'s bank is disputing the payment.';

  @override
  String get payoutWaitRefundPending =>
      'Waiting for a refund on this booking to be settled.';

  @override
  String get payoutWaitAgreementDisputed =>
      'Waiting: a dispute about your agreement with FoxPassport is being reviewed.';

  @override
  String payoutWaitBookingNotOver(String date) {
    return 'Payable from $date, 72 hours after the booking ends.';
  }

  @override
  String payoutWaitProtectionPeriod(String date) {
    return 'Payable from $date, if the client doesn\'t report a problem.';
  }

  @override
  String get payoutWaitBookingNotCompleted =>
      'Waiting for the booking to be completed.';

  @override
  String payoutSentAs(
    String currency,
    String amount,
    String rate,
    String from,
  ) {
    return 'Sent as $currency $amount (1 $currency = $rate $from)';
  }

  @override
  String get moreTitle => 'More';

  @override
  String get moreSectionGrow => 'Grow';

  @override
  String get moreSectionYou => 'You';

  @override
  String get moreSectionAccount => 'Account';

  @override
  String get requestsTitle => 'Requests';

  @override
  String get requestsIntro =>
      'People adding your venue to their events. Confirm the ones you can host.';

  @override
  String get requestsEmpty =>
      'No requests yet. When someone adds your venue to their event, it shows up here.';

  @override
  String requestFrom(String name) {
    return 'From $name';
  }

  @override
  String requestReplyBy(String date) {
    return 'Reply by $date';
  }

  @override
  String get requestAccept => 'Accept';

  @override
  String get requestDecline => 'Decline';

  @override
  String get requestDetailTitle => 'Request';

  @override
  String get requestWantsVenue => 'wants your venue in the package';

  @override
  String get requestRowVenue => 'Venue';

  @override
  String get requestRowDate => 'Date';

  @override
  String get requestRowPrice => 'Your price';

  @override
  String get requestRowAnswerBy => 'Answer by';

  @override
  String get requestAcceptFull => 'Accept request';

  @override
  String get requestDeclineHint =>
      'If you decline, you pick a short reason and the Event Foxer can swap in another venue.';

  @override
  String get requestGone => 'This request is no longer here.';

  @override
  String get requestAccepted => 'Request accepted.';

  @override
  String get requestDeclined => 'Request declined.';

  @override
  String get requestDeclineBooked => 'Decline this booking';

  @override
  String get requestDeclineBusy => 'I\'m busy then';

  @override
  String get requestDeclineBookedTitle => 'Decline this booking?';

  @override
  String get requestDeclineBookedBody =>
      'The event host and the citizen are told, and the host is asked to replace you. You cannot undo this.';

  @override
  String get requestDeclinedBooked =>
      'You declined. The host and the citizen were told.';

  @override
  String get requestActionFailed =>
      'We couldn\'t update that request. Try again.';

  @override
  String get requestDeclineTitle => 'Decline this request?';

  @override
  String get requestDeclineBody => 'They\'ll be told you can\'t host it.';

  @override
  String get requestStatusAwaiting => 'Needs your reply';

  @override
  String get requestStatusPending => 'Pending';

  @override
  String get requestStatusApproved => 'Accepted';

  @override
  String get requestStatusRejected => 'Declined';

  @override
  String get requestStatusCancelled => 'Cancelled';

  @override
  String get listingsVenuesEmpty =>
      'You haven\'t listed a venue yet. Add one on the web.';

  @override
  String get listingsEventsEmpty =>
      'You haven\'t created an event yet. Tap New event to start one.';

  @override
  String get listingStatusDraft => 'Draft';

  @override
  String get listingStatusPending => 'In review';

  @override
  String get listingStatusLive => 'Live';

  @override
  String get listingStatusRejected => 'Rejected';

  @override
  String get listingStatusArchived => 'Archived';

  @override
  String get myQrTitle => 'My QR';

  @override
  String get myQrHint =>
      'Show this at the door to be checked in. Anyone who scans it with their camera sees only your name and photo.';

  @override
  String get myQrReplace => 'Replace my QR';

  @override
  String get myQrReplaceTitle => 'Replace your QR?';

  @override
  String get myQrReplaceBody =>
      'Your current QR stops working at once, and anyone who saved it can no longer use it.';

  @override
  String get myQrKeep => 'Keep it';

  @override
  String get myQrReplaceConfirm => 'Replace';

  @override
  String get myQrReplaced => 'Your QR was replaced.';

  @override
  String get myQrReplaceFailed =>
      'We couldn\'t replace your QR. Your current one still works.';

  @override
  String get checkInTitle => 'Check-in';

  @override
  String get checkInIntro =>
      'Scan the QR in a guest\'s FoxPassport app. They find it under My QR.';

  @override
  String get checkInScan => 'Scan a guest';

  @override
  String get checkInScanTitle => 'Scan a guest\'s QR';

  @override
  String get checkInScanHint =>
      'Point the camera at the QR in their FoxPassport app.';

  @override
  String get checkInTorch => 'Light';

  @override
  String get checkInCameraDenied =>
      'Camera access is off. Allow it in your phone\'s settings.';

  @override
  String get checkInCameraFailed => 'The camera isn\'t available right now.';

  @override
  String get checkInFailed => 'We couldn\'t check that person in. Try again.';

  @override
  String get checkInClose => 'Close';

  @override
  String get doorTeamTitle => 'Who runs the door';

  @override
  String get doorTeamHint => 'Only these people check guests in.';

  @override
  String get doorRoleOwner => 'Host';

  @override
  String get doorRoleOrganizer => 'Organizer';

  @override
  String get doorRoleHelper => 'Door helper';

  @override
  String get doorRoleVenue => 'Venue staff';

  @override
  String get checkInNotPersonal =>
      'That isn\'t a FoxPassport QR. Ask them to open My QR.';

  @override
  String checkInDoneNamed(String name) {
    return '$name is checked in.';
  }

  @override
  String checkInDoneAt(String name, String event) {
    return '$name is checked in at $event.';
  }

  @override
  String get checkInChooseTitle => 'Which event?';

  @override
  String checkInChooseBody(String name) {
    return '$name is on more than one event right now.';
  }

  @override
  String checkInDeclinedTitle(String name) {
    return '$name said no to this invitation';
  }

  @override
  String get checkInDeclinedBody =>
      'Ask if they have changed their mind. If they say yes, the invitation is accepted and they are checked in.';

  @override
  String get checkInDeclinedNotNow => 'Not now';

  @override
  String get checkInDeclinedYes => 'Yes, check them in';

  @override
  String get blockedTitle => 'Blocked users';

  @override
  String get blockedBody =>
      'Blocked people can\'t send you a new follow request. You can unblock anyone at any time.';

  @override
  String get blockedEmpty => 'You haven\'t blocked anyone.';

  @override
  String get blockedUnblock => 'Unblock';

  @override
  String blockedUnblocked(String name) {
    return '$name was unblocked.';
  }

  @override
  String get blockedUnblockFailed => 'We couldn\'t unblock them. Try again.';

  @override
  String get passwordTitle => 'Change password';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirm => 'Confirm new password';

  @override
  String get passwordSave => 'Update password';

  @override
  String get passwordChanged => 'Your password was changed.';

  @override
  String get passwordChangeFailed =>
      'We couldn\'t change your password. Try again.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This can\'t be undone. You\'ll lose access to your account, bookings, badges and stamps, and your listings will be taken down. Some records, such as bookings, payments, reviews and messages, are kept without your profile. Cancel any active bookings first.';

  @override
  String get deleteAccountPassword => 'Confirm your password';

  @override
  String get deleteAccountType => 'Type DELETE to confirm';

  @override
  String get deleteAccountMismatch => 'Type DELETE to confirm';

  @override
  String get deleteAccountAction => 'Delete my account';

  @override
  String get deleteAccountFailed =>
      'We couldn\'t delete your account. Try again.';

  @override
  String get currencyTitle => 'Show prices in';

  @override
  String get currencyAuto => 'Automatic';

  @override
  String get currencyAutoHint => 'Based on where you are';

  @override
  String get currencyBasedOnLocation => 'Based on your location';

  @override
  String currencyChargedIn(String amount) {
    return 'You are charged $amount.';
  }

  @override
  String currencyApprox(String amount) {
    return '≈ $amount';
  }

  @override
  String get searchPeople => 'People';

  @override
  String searchHostedBy(String name) {
    return 'by $name';
  }

  @override
  String get eventBook => 'Choose a date';

  @override
  String get joinFactWhen => 'When';

  @override
  String get joinFactPrice => 'Price';

  @override
  String get joinFactWhere => 'Where';

  @override
  String get joinFactSpots => 'Spots';

  @override
  String get joinWhenYouPick => 'You pick the date';

  @override
  String get joinFull => 'Full';

  @override
  String joinImIn(String price) {
    return 'I\'m in · $price';
  }

  @override
  String joinGetTicket(String price) {
    return 'Get my ticket · $price';
  }

  @override
  String get joinYoureGoing => 'You\'re going';

  @override
  String get joinShowAtDoor => 'Show your ticket at the door.';

  @override
  String get eventIncluded => 'What\'s included';

  @override
  String get eventRequiredLabel => 'Required';

  @override
  String eventIncludedCount(int included, int total) {
    return '$included of $total included';
  }

  @override
  String get eventWhenSub => 'Free days shown next';

  @override
  String get eventOptionalHint => 'Switch off what you do not need.';

  @override
  String get eventOptionalHintPerEvent =>
      'Switch off what you do not need. This package has one price for the whole event, so it stays the same.';

  @override
  String get eventPackage => 'Package';

  @override
  String eventHostedBy(String name) {
    return 'Hosted by $name';
  }

  @override
  String eventSpotsLeft(int count) {
    return '$count spots left';
  }

  @override
  String get eventFull => 'This event is full.';

  @override
  String get eventWaitlistFull =>
      'This event is full. Join the waitlist: when a spot opens, it\'s held for you for 2 hours.';

  @override
  String eventWaitlistOn(int position, int total) {
    return 'You\'re number $position of $total on the waitlist. When a spot opens, it\'s held for you for 2 hours.';
  }

  @override
  String get eventWaitlistOnNoPlace =>
      'You\'re on the waitlist. When a spot opens, it\'s held for you for 2 hours.';

  @override
  String get eventWaitlistOpened =>
      'A spot opened up. Book now before it fills again.';

  @override
  String get eventWaitlistJoin => 'Join waitlist';

  @override
  String get eventWaitlistLeave => 'Leave waitlist';

  @override
  String get eventWaitlistJoined => 'You\'re on the waitlist.';

  @override
  String get eventWaitlistLeft => 'You left the waitlist.';

  @override
  String get eventWaitlistFailed => 'That didn\'t work. Try again.';

  @override
  String get waitlistTitle => 'Waitlist';

  @override
  String get waitlistNote =>
      'When a spot opens, we hold it for you for 2 hours. Nothing is booked or charged.';

  @override
  String waitlistJoinedOn(String date) {
    return 'On the waitlist since $date';
  }

  @override
  String get waitlistLeaveTitle => 'Leave the waitlist?';

  @override
  String waitlistLeaveBody(String event) {
    return 'You lose your place in line for $event. If you join again, you start at the back.';
  }

  @override
  String eventWaitlistHeld(String time) {
    return 'A spot is held for you until $time. Book it before then, or it goes to the next person.';
  }

  @override
  String waitlistHeldUntil(String time) {
    return 'Spot held for you until $time';
  }

  @override
  String get waitlistStay => 'Stay on it';

  @override
  String get waitlistLoadFailed => 'Couldn\'t load your waitlist.';

  @override
  String get eventNotPriced =>
      'This event has no price yet, so it cannot be booked.';

  @override
  String eventBookingOpensOn(String when) {
    return 'Booking opens for you on $when.';
  }

  @override
  String eventBookingOpensWithPriority(String when, String priorityWhen) {
    return 'Booking opens on $when. Citizens with a verified ID can book from $priorityWhen.';
  }

  @override
  String eventBookingVerifiedNow(String when) {
    return 'Citizens with a verified ID can book now. Booking opens for everyone on $when.';
  }

  @override
  String eventBookingEarlyAccess(String when) {
    return 'Your ID is verified, so you can book now. Booking opens for everyone on $when.';
  }

  @override
  String get eventLoadFailed => 'We couldn\'t load this event.';

  @override
  String eventRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items left out',
      one: '1 item left out',
    );
    return '$_temp0';
  }

  @override
  String get eventSampleNote => 'Sample event';

  @override
  String get bookPackage => 'Package';

  @override
  String get ticketCancel => 'Cancel booking';

  @override
  String get ticketRequestChange => 'Request a change';

  @override
  String get editRequestTitle => 'Request a change';

  @override
  String get editRequestGuests => 'Guests';

  @override
  String get editRequestDates => 'Change the dates';

  @override
  String get editRequestReason => 'Why the change? (optional)';

  @override
  String get editRequestSend => 'Send request';

  @override
  String get editRequestSent => 'Request sent. The venue will answer soon.';

  @override
  String get editRequestFailed => 'Could not send that request. Try again.';

  @override
  String get editRequestWithdraw => 'Withdraw request';

  @override
  String get editRequestWithdrawn => 'Request withdrawn.';

  @override
  String get editRequestPending => 'Waiting for the venue';

  @override
  String get editRequestApplied => 'Approved. Your booking has changed.';

  @override
  String get editRequestPayOnWeb =>
      'Approved. Pay the difference on the web to confirm the change.';

  @override
  String get editRequestAwaitsPayment =>
      'Approved. Pay the difference to confirm the change. Until then your booking stays as it is.';

  @override
  String get editRequestKeepsPrice =>
      'What you already booked keeps its price. You only pay for what you add.';

  @override
  String get changePriceLoading => 'Working out the price…';

  @override
  String get changePriceAdded => 'Added';

  @override
  String get changePriceFee => 'Service fee on what is added';

  @override
  String get changePriceRefund => 'Refund for what is removed';

  @override
  String changePriceRefundPart(String percent) {
    return 'Refund for what is removed ($percent%, by the cancellation policy)';
  }

  @override
  String get changePriceNoRefund => 'None, by the cancellation policy';

  @override
  String get changePriceDue => 'To pay';

  @override
  String get changePriceToPay => 'To pay once approved';

  @override
  String get changePriceToRefund => 'Refunded once approved';

  @override
  String get changePriceDifference => 'Price difference';

  @override
  String get changePriceNone => 'None';

  @override
  String get changePriceNewTotal => 'New booking total';

  @override
  String get changePriceMoved =>
      'The price has changed. Nothing was sent. Check it, then send again.';

  @override
  String get changePriceRetry => 'Try again';

  @override
  String get editRequestDeclined => 'The venue declined';

  @override
  String get editRequestWithdrawnStatus => 'You withdrew this request';

  @override
  String get editRequestExpired => 'This request expired';

  @override
  String get cancelTitle => 'Cancel this booking?';

  @override
  String get cancelPaid => 'You paid';

  @override
  String get cancelStillBooked => 'Still booked, after your changes';

  @override
  String get cancelRefund => 'Refund';

  @override
  String get cancelNoRefund => 'None';

  @override
  String get cancelNotEligible => 'This booking can no longer be cancelled.';

  @override
  String get cancelKeep => 'Keep booking';

  @override
  String get cancelConfirm => 'Cancel booking';

  @override
  String get cancelDone => 'Booking cancelled';

  @override
  String get cancelFailed => 'We couldn\'t cancel the booking. Try again.';

  @override
  String get rolesTitle => 'Become a Foxer';

  @override
  String get rolesIntro =>
      'Hosts, venues, gear and talent keep FoxPassport running. Pick a role to see what it involves and apply.';

  @override
  String get rolesSettingsHint =>
      'Host events, list a venue, offer gear or talent';

  @override
  String get rolesContinueOnWeb => 'Continue on the web';

  @override
  String get rolesApply => 'Apply';

  @override
  String get rolesAlreadyActive => 'You already have this role.';

  @override
  String get rolesApplicationInReview =>
      'Your application is in review. We will let you know when it is decided.';

  @override
  String get rolesClose => 'Close';

  @override
  String get rolesStatusNotApproved => 'NOT APPROVED';

  @override
  String get rolesRejected =>
      'Your last application was not approved. You can apply again.';

  @override
  String rolesRejectedWhy(String reason) {
    return 'Your last application was not approved: $reason\n\nYou can apply again.';
  }

  @override
  String get rolesWithdraw => 'Withdraw application';

  @override
  String rolesWithdrawNamed(String role) {
    return 'Withdraw $role application';
  }

  @override
  String rolesWithdrawTitle(String role) {
    return 'Withdraw your $role application?';
  }

  @override
  String get rolesWithdrawBody =>
      'It leaves the review queue for good. You can apply for this role again later.';

  @override
  String get rolesWithdrawKeep => 'Keep it';

  @override
  String get rolesWithdrawn => 'Application withdrawn';

  @override
  String get rolesWithdrawFailed =>
      'Couldn\'t withdraw the application. Please try again.';

  @override
  String get venueBookNow => 'Book now';

  @override
  String get venueLoadFailed => 'We couldn\'t load this venue.';

  @override
  String venueUpTo(int count) {
    return 'Up to $count guests';
  }

  @override
  String get venueSampleNote => 'Sample venue';

  @override
  String get venueIncluded => 'What\'s included';

  @override
  String get venueAmenities => 'Amenities';

  @override
  String get venueFacilities => 'Facilities';

  @override
  String get venueRules => 'House rules';

  @override
  String get venueGoodToKnow => 'Good to know';

  @override
  String get venueParking => 'Parking';

  @override
  String get venueAccessibility => 'Accessibility';

  @override
  String get venueEntrance => 'Getting in';

  @override
  String get foxerLoadFailed => 'We couldn\'t load this Foxer.';

  @override
  String get foxerMatchMe => 'Match me';

  @override
  String get foxerMessage => 'Message';

  @override
  String get peopleTitle => 'People';

  @override
  String get peopleFollowers => 'Followers';

  @override
  String get peopleFollowing => 'Following';

  @override
  String get peopleRequests => 'Requests';

  @override
  String get peopleEmptyFollowers => 'No followers yet.';

  @override
  String get peopleEmptyFollowing => 'You are not following anyone yet.';

  @override
  String get peopleEmptyRequests => 'No follow requests.';

  @override
  String get peopleLoadFailed => 'Could not load this list.';

  @override
  String get peopleAccept => 'Accept';

  @override
  String get peopleDecline => 'Decline';

  @override
  String get peopleAnswerFailed => 'Could not answer that request. Try again.';

  @override
  String get profilePeople => 'Followers, following and requests';

  @override
  String get followAction => 'Follow';

  @override
  String get followRequested => 'Requested';

  @override
  String get followFollowing => 'Following';

  @override
  String followFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '1 follower',
    );
    return '$_temp0';
  }

  @override
  String get followRequestSent => 'Follow request sent.';

  @override
  String get followFailed => 'Could not update your follow. Try again.';

  @override
  String get foxerOffers => 'What they offer';

  @override
  String get foxerRoleProvider => 'Provider Foxer';

  @override
  String get foxerRoleCoordinator => 'Coordinator';

  @override
  String get foxerTabVenues => 'Venues';

  @override
  String get foxerTabServices => 'Services';

  @override
  String get foxerTabGear => 'Gear';

  @override
  String get foxerTabPackages => 'Packages';

  @override
  String get foxerTabReviews => 'Reviews';

  @override
  String foxerUpToGuests(int count) {
    return 'Up to $count guests';
  }

  @override
  String get foxerBook => 'Book';

  @override
  String foxerCtaVenues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues you can book',
      one: '1 venue you can book',
    );
    return '$_temp0';
  }

  @override
  String foxerCtaPackages(String name) {
    return '$name is booked through packages.';
  }

  @override
  String foxerCtaEvent(String name) {
    return 'Plan your night with $name';
  }

  @override
  String foxerReviewsFrom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews from checked-in guests',
      one: '1 review from checked-in guests',
    );
    return '$_temp0';
  }

  @override
  String get foxerReviewsNone => 'No reviews yet';

  @override
  String get foxerNoOffers =>
      'Nothing listed yet. Send a request and tell them what you need.';

  @override
  String get foxerSampleNote => 'Sample Foxer';

  @override
  String foxerReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews yet',
    );
    return '$_temp0';
  }

  @override
  String get matchTitle => 'Match me';

  @override
  String matchIntro(String name) {
    return 'Tell $name what you have in mind. They will accept or decline, and nothing is charged until they accept.';
  }

  @override
  String get matchWhat => 'What would you like?';

  @override
  String get matchOwnIdea => 'My own idea';

  @override
  String get matchWhen => 'Which day?';

  @override
  String get matchGuests => 'How many guests?';

  @override
  String get matchMessage => 'Anything they should know?';

  @override
  String get matchMessageHint => 'Optional. The mood, the place, your budget';

  @override
  String get matchNoCharge => 'You will not be charged to send a request.';

  @override
  String get matchSend => 'Send request';

  @override
  String get matchFailed => 'We couldn\'t send your request. Try again.';

  @override
  String get matchSentTitle => 'Request sent';

  @override
  String matchSentBody(String name) {
    return '$name will get back to you. You will be notified when they respond.';
  }

  @override
  String get ticketsRequests => 'Requests';

  @override
  String get ticketsEmptyRequests =>
      'No requests yet. Ask a Foxer to match you from their profile.';

  @override
  String get matchViewRequests => 'View my requests';

  @override
  String get matchStateWaiting => 'Waiting for reply';

  @override
  String get matchStateAccepted => 'Accepted';

  @override
  String get matchStateConfirmed => 'Confirmed';

  @override
  String get matchStateDeclined => 'Declined';

  @override
  String get matchTheFoxer => 'the Foxer';

  @override
  String matchWaitingNote(String name) {
    return '$name has your request and will reply soon.';
  }

  @override
  String get matchPayNow => 'Pay now';

  @override
  String get matchWithdraw => 'Withdraw';

  @override
  String get mrTitle => 'Match requests';

  @override
  String get mrSent => 'Sent';

  @override
  String get mrToAnswer => 'To answer';

  @override
  String get mrEmptySent =>
      'No requests yet. Ask an Event Foxer to match you from their profile.';

  @override
  String get mrEmptyInbox => 'Nothing to answer right now.';

  @override
  String get mrInboxSubtitle =>
      'Requests from guests, as Event Foxer or venue owner';

  @override
  String get mrRequestTitle => 'Match request';

  @override
  String get mrStateAwaitingMayor => 'Waiting for the venue';

  @override
  String get mrStateAwaitingFoxer => 'Waiting for the Event Foxer';

  @override
  String get mrStateAwaitingQuote => 'Quotation being prepared';

  @override
  String get mrStateQuoted => 'Quotation sent';

  @override
  String get mrStateAccepted => 'Ready to pay';

  @override
  String get mrStatePaid => 'Booked';

  @override
  String get mrStateDeclined => 'Declined';

  @override
  String get mrStateExpired => 'Expired';

  @override
  String get mrStateCancelled => 'Cancelled';

  @override
  String get mrKindPackage => 'Package';

  @override
  String get mrKindVenue => 'Venue';

  @override
  String get mrKindOwnIdea => 'Own idea';

  @override
  String get mrWhat => 'What';

  @override
  String get mrFrom => 'From';

  @override
  String get mrEventFoxer => 'Event Foxer';

  @override
  String get mrWhen => 'When';

  @override
  String get mrGuests => 'Guests';

  @override
  String get mrNote => 'Note';

  @override
  String get mrHistory => 'History';

  @override
  String mrMayorDeadline(String date) {
    return 'The venue has until $date to answer.';
  }

  @override
  String mrReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get mrAccept => 'Accept';

  @override
  String get mrDecline => 'Decline';

  @override
  String get mrAcceptQuote => 'Accept quotation';

  @override
  String get mrDeclineQuote => 'Decline';

  @override
  String get mrSendQuote => 'Send a quotation';

  @override
  String get mrCancel => 'Cancel request';

  @override
  String get mrCancelConfirm => 'Cancel this request?';

  @override
  String get mrKeep => 'Keep it';

  @override
  String get mrActionFailed => 'That didn\'t go through. Try again.';

  @override
  String get mrPaidDone => 'Done. Your event is booked.';

  @override
  String get mrReasonTitle => 'Why are you declining?';

  @override
  String get mrReasonHint => 'Optional. They will see this.';

  @override
  String get mrQuoteTitle => 'Quotation';

  @override
  String mrQuoteExpires(String date) {
    return 'Answer by $date';
  }

  @override
  String get mrQuoteAccepted => 'Accepted';

  @override
  String get mrQuoteDeclined => 'Declined';

  @override
  String get mrQuoteExpired => 'Expired';

  @override
  String get mrQuoteItems => 'Items';

  @override
  String get mrQuotePlatformFee => 'Platform fee';

  @override
  String get mrQuoteProcessingFee => 'Processing fee';

  @override
  String get mrQuoteTotal => 'Total';

  @override
  String get mrQuoteSheetTitle => 'Your quotation';

  @override
  String get mrQuoteIntro =>
      'Pick the services and gear you will bring, how many, and your price for each.';

  @override
  String get mrQuoteVenueNote =>
      'The venue is added for you. Add any services or gear you will bring.';

  @override
  String get mrQuoteNoListings =>
      'You have no services or gear to quote yet. Add them in your space first.';

  @override
  String get mrQuoteNote => 'Note for the guest (optional)';

  @override
  String get mrQuotePrice => 'Price each';

  @override
  String get mrQuoteLess => 'One fewer';

  @override
  String get mrQuoteMore => 'One more';

  @override
  String get mrQuoteSend => 'Send quotation';

  @override
  String get mrQuotePickOne => 'Pick at least one item, each with a price.';

  @override
  String get mrWhereTitle => 'Where?';

  @override
  String get mrPickPlace => 'Pick one of your places for your own idea.';

  @override
  String get mrNoPlaces =>
      'You have no saved places yet. Add one: only its name and city are shown.';

  @override
  String get mrPlacesFailed => 'We couldn\'t load your places.';

  @override
  String get placeAdd => 'Add a place';

  @override
  String get placeAddressPrivate =>
      'A home, a garden or a hall you can use. Only people taking part in an event there see the address. Everyone else sees its name and city.';

  @override
  String get placeNamePublic =>
      'Everyone can see the name, so leave the street address out of it.';

  @override
  String get placeName => 'Place name';

  @override
  String get placeAddress => 'House/Unit & Street';

  @override
  String get placeBarangay => 'Barangay';

  @override
  String get placeZip => 'ZIP code';

  @override
  String get placeFilled =>
      'Filled from where you are. Check it before you save.';

  @override
  String get placeNoAddressFound =>
      'We couldn\'t find your address. Type it in instead.';

  @override
  String get placeLocating => 'Finding where you are…';

  @override
  String get placeProvince => 'Province';

  @override
  String get placeCity => 'City or town';

  @override
  String get placeCityMunicipality => 'City/Municipality';

  @override
  String get placeNotes => 'Notes (optional)';

  @override
  String get placeUseMyLocation => 'Use my current location';

  @override
  String get placePinFromDevice => 'Pinned where you are';

  @override
  String get placeLocateFailed =>
      'We couldn\'t use your location. We\'ll find the address on the map instead.';

  @override
  String get placeProvincesFailed => 'We couldn\'t load the provinces.';

  @override
  String get placeCitiesFailed => 'We couldn\'t load the cities.';

  @override
  String get placeRequired => 'Fill in the name, street, province and city.';

  @override
  String get placeNoPin =>
      'We couldn\'t find this address on the map. Check it, or pin it where you are.';

  @override
  String get placeSave => 'Save place';

  @override
  String get placeSaveFailed => 'We couldn\'t save this place. Try again.';

  @override
  String get myPlacesTitle => 'My places';

  @override
  String get myPlacesEmpty => 'You have no places yet';

  @override
  String get placeDelete => 'Delete';

  @override
  String placeDeleteLabel(String name) {
    return 'Delete $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get placeDeleteBody =>
      'If nothing uses this place, it is deleted with its address. If an event, package or stamp uses it, it only leaves your list.';

  @override
  String get placeDeleteKeep => 'Keep it';

  @override
  String placeDeleted(String name) {
    return '$name was deleted, with its address.';
  }

  @override
  String placeArchived(String name) {
    return '$name was removed from your list. Its address is kept because an event, package or stamp uses it.';
  }

  @override
  String get placeDeleteFailed => 'We couldn\'t delete this place. Try again.';

  @override
  String mrNotEventFoxer(String name) {
    return '$name isn\'t an Event Foxer, so they can\'t take match requests.';
  }

  @override
  String get mrEarlierRequests => 'Earlier requests';

  @override
  String get bookClose => 'Close';

  @override
  String get bookBack => 'Back';

  @override
  String get bookWhenTitle => 'When is it?';

  @override
  String get bookSelected => 'Selected';

  @override
  String get bookCovered => 'Covered';

  @override
  String get bookRangeHint =>
      'Tap a first day, then a later one: every day between is booked too, up to 60 days. Tap again to start over.';

  @override
  String get bookPackageDaysHint =>
      'Days when a Supplier in this package is busy are closed, so everyone is free on the days you can pick.';

  @override
  String bookMaxDays(int count) {
    return 'You can book up to $count days at a time.';
  }

  @override
  String get bookBooked => 'Booked';

  @override
  String bookDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String bookSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get bookDaysInARow => 'Days in a row';

  @override
  String get bookSeparateDays => 'Separate days';

  @override
  String get bookSeparateDaysHint =>
      'Tap each day you need. Each is its own session: you pay for those days, not the days between.';

  @override
  String bookMaxSessions(int count) {
    return 'A booking can hold up to $count sessions. Book the rest separately.';
  }

  @override
  String get bookNext => 'Next';

  @override
  String get bookPickDate => 'Pick a date';

  @override
  String get bookGuestsTitle => 'How many guests?';

  @override
  String bookFitsUpTo(int count) {
    return 'Fits up to $count';
  }

  @override
  String bookOverCapacity(int count) {
    return '$count over capacity. The venue has to approve before you pay.';
  }

  @override
  String bookOverCapacityHost(int count) {
    return '$count over capacity. Your host has to approve before you pay.';
  }

  @override
  String get bookNotesTitle => 'Anything the venue should know?';

  @override
  String get bookNotesTitleHost => 'Anything your host should know?';

  @override
  String get bookNotesHint => 'Optional. Setup time, catering, access needs';

  @override
  String get bookReviewTitle => 'Review';

  @override
  String get bookDate => 'Date';

  @override
  String get bookGuests => 'Guests';

  @override
  String bookRateLine(String rate, String days) {
    return '$rate x $days';
  }

  @override
  String get bookServiceFee => 'Service fee';

  @override
  String get bookFeeIncluded => 'Included';

  @override
  String get bookVoucher => 'Voucher';

  @override
  String get bookAddCode => 'Add code';

  @override
  String get bookVoucherCode => 'Voucher code';

  @override
  String bookVoucherUsed(String code) {
    return 'Voucher ($code)';
  }

  @override
  String get bookVoucherApply => 'Apply';

  @override
  String get bookVoucherRemove => 'Remove';

  @override
  String get bookVoucherFailed => 'Could not apply this code.';

  @override
  String get bookDiscount => 'Discount';

  @override
  String get bookTotal => 'Total';

  @override
  String get bookCancelPolicy =>
      'No cancellation policy: you get a full refund if you cancel before the booking starts.';

  @override
  String get bookCancelPolicyLoading => 'Loading the cancellation policy…';

  @override
  String get bookCancelPolicyFailed =>
      'We couldn\'t load the cancellation policy.';

  @override
  String get bookSampleAmounts => 'Sample amounts';

  @override
  String get bookSampleTag => 'Sample';

  @override
  String get bookContinuePay => 'Continue to payment';

  @override
  String get bookRequestToBook => 'Request to book';

  @override
  String get bookPriceFailed => 'We couldn\'t price this booking.';

  @override
  String get bookDaysFailed => 'We couldn\'t check which days are booked.';

  @override
  String get bookPayTitle => 'Pay';

  @override
  String get bookCardNumber => 'Card number';

  @override
  String get bookExpiry => 'MM / YY';

  @override
  String get bookCvc => 'CVC';

  @override
  String get bookStripeNote => 'Payment handled by Stripe.';

  @override
  String get bookCardOnly => 'Card only for now.';

  @override
  String get bookSecuredByStripe => 'Secured by Stripe';

  @override
  String get bookSeeBreakdown => 'See the breakdown';

  @override
  String bookPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get bookPaymentsSoon => 'Card payments in the app are coming soon.';

  @override
  String get bookPaymentCancelled => 'Payment cancelled. You were not charged.';

  @override
  String get bookFailed => 'We couldn\'t complete the booking. Try again.';

  @override
  String get bookBookedTitle => 'You\'re booked';

  @override
  String get bookBookedSub => 'Your ticket is in the Bookings tab.';

  @override
  String get bookConfirmed => 'Confirmed';

  @override
  String get bookReference => 'Reference';

  @override
  String get bookTotalCharged => 'Total charged';

  @override
  String get bookAttendHint => 'Attend to earn a passport stamp.';

  @override
  String get bookViewTicket => 'View ticket';

  @override
  String get bookInviteGuests => 'Invite guests';

  @override
  String get bookSeeInBookings => 'See it in Bookings';

  @override
  String get bookMessageOwner => 'Message the venue';

  @override
  String get bookMessageHost => 'Message your host';

  @override
  String get bookRequestSentTitle => 'Request sent';

  @override
  String get bookRequestSentSub => 'Waiting for the venue to confirm.';

  @override
  String get bookRequestSentSubHost => 'Waiting for your host to confirm.';

  @override
  String get bookReqDelivered => 'Request delivered';

  @override
  String bookReqDeliveredBody(int count) {
    return 'The venue can accept or decline $count guests.';
  }

  @override
  String bookReqDeliveredBodyHost(int count) {
    return 'Your host can accept or decline $count guests.';
  }

  @override
  String get bookNotified => 'You\'ll be notified';

  @override
  String get bookNotifiedBody => 'By push notification and email.';

  @override
  String get bookPayAfter => 'Pay only after approval';

  @override
  String get bookPayAfterBody => 'If they decline, nothing is charged.';

  @override
  String get bookAmountIfApproved => 'Amount if approved';

  @override
  String get bookBackHome => 'Back to home';

  @override
  String get comingSoonMessages => 'Messages are coming soon';

  @override
  String get map => 'Map';

  @override
  String get mapTitle => 'Events around the world';

  @override
  String get mapEmpty => 'No events on the map yet';

  @override
  String get mapViewEvents => 'View events';

  @override
  String get passportTicketsHint => 'Upcoming, past and your requests';

  @override
  String mapEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptyVenues => 'No venues here yet.';

  @override
  String get homeEmptyVenuesAction => 'Explore';

  @override
  String get homeEmptyFoxers => 'No Foxers here yet. Be the first.';

  @override
  String get homeEmptyFoxersAction => 'Become one';

  @override
  String get searchNothingHere => 'Nothing here yet';

  @override
  String get searchTryFewerFilters => 'Try removing a filter or a word.';

  @override
  String get mapEmptyAction => 'Explore events';

  @override
  String get passportEmptyStamps => 'Attend an event to earn your first stamp.';

  @override
  String get passportEmptyAction => 'Find events';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get ticketsViewList => 'List view';

  @override
  String get ticketsViewCalendar => 'Calendar view';

  @override
  String get calendarHint => 'Everything you book, host or supply';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarNothingToday => 'Nothing on this day.';

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarRoleGuest => 'My bookings';

  @override
  String get calendarRoleHost => 'Events I host';

  @override
  String get calendarRoleOrganizer => 'Organizing';

  @override
  String get calendarRoleVenue => 'At my venues';

  @override
  String get calendarRoleSupplier => 'Supplying';

  @override
  String get calendarOpenTickets => 'Open tickets';

  @override
  String get calendarOpenEvent => 'Open event';

  @override
  String get calendarManageOnWeb => 'Manage this on the web.';

  @override
  String get calendarHoldAwaiting => 'Needs your reply';

  @override
  String get calendarHoldHeld => 'Held';

  @override
  String get calendarHoldConfirmed => 'Confirmed';

  @override
  String get calendarBlocked => 'Blocked';

  @override
  String get calendarAllVenues => 'All venues';

  @override
  String get calendarDayManage => 'Open or close this day';

  @override
  String calendarDayManageTitle(String date) {
    return 'Open or close $date';
  }

  @override
  String get calendarDayOpen => 'Open';

  @override
  String get calendarDayClosed => 'Closed';

  @override
  String get calendarDayBooked => 'Booked, so it can\'t be closed';

  @override
  String get calendarDayFailed => 'We couldn\'t update that day. Try again.';

  @override
  String get calendarOpenDay => 'Open this day';

  @override
  String get bookings => 'Bookings';

  @override
  String get bookingsNeedsYou => 'Needs you';

  @override
  String get bookingsThisMonth => 'This month';

  @override
  String get searchList => 'List';

  @override
  String get homePlanning => 'What are you planning?';

  @override
  String get homeGridAll => 'All';

  @override
  String get homeGridMap => 'Map';

  @override
  String homeMapPager(int index, int total) {
    return '$index of $total';
  }

  @override
  String get homeMapList => 'List';

  @override
  String get homeMapLocate => 'Show where I am';

  @override
  String get homeMapDetails => 'Details';

  @override
  String get homeMapImIn => 'I\'m in';

  @override
  String homeMapPlay(String title) {
    return 'Play the video about $title';
  }

  @override
  String get homeGridEmpty => 'No videos yet. Check back soon.';

  @override
  String homeGridEmptyIn(String occasion) {
    return 'No videos for $occasion yet.';
  }

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homePlanNew => 'Plan something new';

  @override
  String get homeSearchHint => 'Search Foxers, venues and reels';

  @override
  String get homeStartPlanning => 'Start planning';

  @override
  String homePackagesTitle(String occasion) {
    return 'Popular $occasion packages';
  }

  @override
  String homePackagesTitleIn(String occasion, String city) {
    return 'Popular $occasion packages in $city';
  }

  @override
  String packageFromPrice(String price) {
    return 'From $price';
  }

  @override
  String get homeVenuesTitle => 'Venues to browse';

  @override
  String homeVenuesTitleIn(String city) {
    return 'Venues in $city';
  }

  @override
  String get homeGearTitle => 'Gear to rent';

  @override
  String get homeServicesTitle => 'Services to add';

  @override
  String get homeFoxersTitle => 'Foxers to plan with';

  @override
  String get homeRepublicTitle => 'From the Republic';

  @override
  String homeChecklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get gettingStartedTitle => 'Getting started';

  @override
  String gettingStartedNext(String step) {
    return 'Next: $step';
  }

  @override
  String get gettingStartedTour => 'Take the tour';

  @override
  String get gettingStartedProfile => 'Complete your profile';

  @override
  String get gettingStartedId => 'Verify your ID';

  @override
  String get gettingStartedBooking => 'Make your first booking';

  @override
  String gettingStartedReward(int coins) {
    return '$coins Tokens';
  }

  @override
  String get rewardMomentCheckedIn => 'Checked in';

  @override
  String get rewardMomentAttended => 'You attended an event';

  @override
  String get rewardMomentReview => 'Thanks for your review';

  @override
  String rewardMomentAttendedAt(String event) {
    return 'You attended $event';
  }

  @override
  String get rewardMomentNewStamp => 'New stamp added';

  @override
  String get rewardMomentGeneric => 'You earned rewards';

  @override
  String get rewardMomentCoins => 'Tokens';

  @override
  String get rewardMomentNote => 'Tokens buy discounts.';

  @override
  String get rewardMomentLearnMore => 'Learn more';

  @override
  String get rewardMomentViewPassport => 'View my passport';

  @override
  String get rewardMomentDone => 'Done';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsEarned => 'earned';

  @override
  String achievementsOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get achievementsFilterProgress => 'In progress';

  @override
  String get achievementsFilterDone => 'Done';

  @override
  String get achievementsFilterLocked => 'Locked';

  @override
  String get achievementsSectionCitizen => 'Citizen';

  @override
  String get achievementsSectionFoxer => 'Foxer';

  @override
  String achievementsCount(int count, int target) {
    return '$count / $target';
  }

  @override
  String achievementsPercent(int percent) {
    return '$percent%';
  }

  @override
  String achievementsRewardCoins(int coins) {
    return '+$coins Tokens';
  }

  @override
  String achievementsRewardBadge(String name) {
    return 'Badge: $name';
  }

  @override
  String achievementsTierDone(int tier) {
    return 'Tier $tier done';
  }

  @override
  String achievementsTierTodo(int tier) {
    return 'Tier $tier not yet';
  }

  @override
  String get achievementsEmptyProgress =>
      'Nothing in progress yet. Book, attend or review to start.';

  @override
  String get achievementsEmptyDone => 'No finished achievements yet.';

  @override
  String get achievementsEmptyLocked => 'Everything has been started.';

  @override
  String get achievementsComplete => 'All three tiers done';

  @override
  String get foxerStatBookings => 'Bookings done';

  @override
  String get foxerSinceLabel => 'Foxer since';

  @override
  String get foxerSpecialtiesTitle => 'Specialties';

  @override
  String get foxerSpecialtiesNote =>
      'Booked for one thing at a time, across all specialties.';

  @override
  String get foxerStatReplies => 'Replies in time';

  @override
  String get foxerStatCancellations => 'Cancellations';

  @override
  String foxerStatPercent(int percent) {
    return '$percent%';
  }

  @override
  String get foxerLabelTopRated => 'Top rated';

  @override
  String get foxerLabelFastResponder => 'Fast responder';

  @override
  String get foxerLabelReliable => 'Reliable';

  @override
  String get foxerLabelRising => 'Rising';

  @override
  String foxerPlace(int position, String role, String city) {
    return '#$position $role in $city';
  }

  @override
  String foxerPlaceNoCity(int position, String role) {
    return '#$position $role';
  }

  @override
  String get foxerPlaceRoleProviders => 'Providers';

  @override
  String get foxerScoreTitle => 'Foxer Score';

  @override
  String foxerScoreOutOf(int score) {
    return '$score / 100';
  }

  @override
  String get foxerScorePartRating => 'Rating';

  @override
  String get foxerScorePartVolume => 'Volume';

  @override
  String get foxerScorePartReplies => 'Responsiveness';

  @override
  String get foxerScorePartReliability => 'Reliability';

  @override
  String get foxerScorePartTrust => 'Trust';

  @override
  String foxerScorePart(String value, int max) {
    return '$value / $max';
  }

  @override
  String get foxerScorePrivate =>
      'Only you see this score. Guests see your Paws, the facts and your labels.';

  @override
  String get pawsNew => 'New';

  @override
  String pawsSemantics(String paws, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$paws Paws from $_temp0';
  }

  @override
  String get foxerScoreStars => 'Guest rating';

  @override
  String get homeComingUp => 'Coming up';

  @override
  String homeComingUpElsewhere(String city) {
    return 'Nothing in $city yet, so here is what is on elsewhere.';
  }

  @override
  String get homeContinuePlanning => 'Continue planning';

  @override
  String get homeBookOne => 'Or book just one thing';

  @override
  String get homeHappeningSoon => 'Events near you';

  @override
  String homeContinue(String occasion) {
    return 'Continue: $occasion';
  }

  @override
  String homeIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas',
      one: '1 idea',
    );
    return '$_temp0';
  }

  @override
  String homeMoreCount(int count) {
    return '$count more';
  }

  @override
  String get occasionBirthday => 'Birthday';

  @override
  String get occasionWedding => 'Wedding';

  @override
  String get occasionCorporate => 'Corporate';

  @override
  String get occasionSocial => 'Social';

  @override
  String get occasionOther => 'Other';

  @override
  String get occasionAll => 'All';

  @override
  String get categoryVenues => 'Venues';

  @override
  String get categoryPhotography => 'Photos';

  @override
  String get categoryVideography => 'Video';

  @override
  String get categoryDj => 'DJ';

  @override
  String get categoryLiveBand => 'Live band';

  @override
  String get categoryMc => 'MC';

  @override
  String get categoryCatering => 'Catering';

  @override
  String get categoryDesign => 'Design';

  @override
  String get categoryStaff => 'Staff';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categorySound => 'Sound';

  @override
  String get categoryDecor => 'Decor';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryEquipment => 'Equipment';

  @override
  String get categoryLighting => 'Lighting';

  @override
  String get categoryLedScreens => 'LED screens';

  @override
  String get categoryStageTruss => 'Stage & truss';

  @override
  String get categorySpecialEffects => 'Special effects';

  @override
  String get categoryTents => 'Tents';

  @override
  String get categoryLinens => 'Linens & tableware';

  @override
  String get categoryGenerators => 'Generators';

  @override
  String get categoryBackdrops => 'Backdrops & props';

  @override
  String get categoryGowns => 'Gowns & suits';

  @override
  String get categoryPhotoBooth => 'Photo booth';

  @override
  String get categoryDrone => 'Drone coverage';

  @override
  String get categoryLiveStreaming => 'Live streaming';

  @override
  String get categorySoloPerformer => 'Solo performers';

  @override
  String get categoryDancers => 'Dancers';

  @override
  String get categoryKidsEntertainers => 'Kids\' entertainers';

  @override
  String get categoryCakes => 'Cakes & desserts';

  @override
  String get categoryMobileBar => 'Bar & drinks';

  @override
  String get categoryFoodCarts => 'Food carts';

  @override
  String get categoryFlowers => 'Florists';

  @override
  String get categoryBalloons => 'Balloons';

  @override
  String get categoryCoordinators => 'Coordinators';

  @override
  String get categoryUshers => 'Ushers';

  @override
  String get categorySecurity => 'Security';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get categoryHairMakeup => 'Hair & makeup';

  @override
  String get categoryBridalCars => 'Bridal cars';

  @override
  String get categoryShuttles => 'Guest shuttles';

  @override
  String occasionTitle(String occasion) {
    return '$occasion ideas';
  }

  @override
  String occasionTitleIn(String occasion, String city) {
    return '$occasion ideas in $city';
  }

  @override
  String get occasionPackages => 'Ready-made packages';

  @override
  String get occasionAskPrice => 'Ask for a price';

  @override
  String occasionNoPackages(String occasion) {
    return 'No ready-made $occasion packages yet.';
  }

  @override
  String occasionNoPackagesIn(String occasion, String city) {
    return 'No ready-made $occasion packages in $city yet.';
  }

  @override
  String get occasionPlanner => 'Have a Foxer plan it';

  @override
  String get occasionPlannerBody =>
      'Tell a planner what you want and they handle the rest.';

  @override
  String get occasionFindPlanner => 'Find a planner';

  @override
  String get occasionYourself => 'Plan it yourself';

  @override
  String get occasionNoneHere => 'None here yet';

  @override
  String get planAddDate => 'Add date';

  @override
  String get planGuests => 'Guests';

  @override
  String get planWhen => 'When';

  @override
  String get planApply => 'Done';

  @override
  String get guestsUpTo20 => 'Up to 20';

  @override
  String get guests20to50 => '20–50';

  @override
  String get guests50to100 => '50–100';

  @override
  String get guests100plus => '100+';

  @override
  String get allCategoriesTitle => 'Everything you can book';

  @override
  String get allCategoriesFind => 'Find a category';

  @override
  String get allCategoriesOccasions => 'Occasions';

  @override
  String get allCategoriesVenues => 'Venues';

  @override
  String get allCategoriesNone => 'None yet';

  @override
  String get itemBookDays => 'How many days?';

  @override
  String get itemBookQuantity => 'How many?';

  @override
  String itemBookQuantityInvalid(int max) {
    return 'Enter a number from 1 to $max';
  }

  @override
  String get itemBookPickup => 'Pick up';

  @override
  String get itemBookDelivery => 'Delivery';

  @override
  String get itemBookAddress => 'Delivery address';

  @override
  String get itemBookLocation => 'Where is the event?';

  @override
  String get itemBookStarts => 'Starts';

  @override
  String get itemBookNeedAddress => 'Add the street and city for delivery.';

  @override
  String get itemBookUseLocation => 'Use my current location';

  @override
  String get itemBookLocating => 'Finding where you are…';

  @override
  String get itemBookLocationCheck =>
      'Filled from where you are. Check it before you go on.';

  @override
  String get itemBookLocationFailed =>
      'We couldn\'t find your address. Type it in instead.';

  @override
  String get itemBookStreet => 'House/Unit & Street';

  @override
  String get itemBookBarangay => 'Barangay';

  @override
  String get itemBookCity => 'City/Municipality';

  @override
  String get itemBookProvince => 'Province';

  @override
  String get itemBookZip => 'ZIP code';

  @override
  String get itemBookNeedLocation => 'Add where the event is.';

  @override
  String get itemBookNeedDate => 'Pick a date.';

  @override
  String get itemBookBook => 'Book';

  @override
  String get itemBookedSub =>
      'The Provider has been told. Follow it in Messages.';

  @override
  String get itemBookDone => 'Done';

  @override
  String get itemBookedSeeBooking => 'See your booking';

  @override
  String get itemBookedMessage => 'Message the Provider';

  @override
  String get itemBookSignIn => 'Sign in to book.';

  @override
  String get itemBookAbout => 'About this';

  @override
  String get itemBookPriceFrom => 'From';

  @override
  String get itemBookDetailsTitle => 'The details';

  @override
  String get itemBookPlaceLabel => 'Place';

  @override
  String get itemBookPlaceHint => 'Choose where it is';

  @override
  String get itemBookPlaceLoading => 'Finding your bookings and places…';

  @override
  String get itemBookPlaceBookings => 'Your bookings';

  @override
  String get itemBookPlacePlaces => 'Your places';

  @override
  String get itemBookPlaceOther => 'Somewhere else…';

  @override
  String get itemBookVenueName => 'Venue name (optional)';

  @override
  String get itemBookNeedEventAddress =>
      'Add the street and city of the event.';

  @override
  String get itemBookErrPlace => 'Choose where the event is';

  @override
  String get itemBookErrStreet => 'Add the street';

  @override
  String get itemBookErrCity => 'Add the city';

  @override
  String get itemBookNotesTitle => 'Anything the Provider should know?';

  @override
  String get itemBookNotesHint =>
      'Optional. Timing, setup, anything to plan for';

  @override
  String get itemBookReviewWhen => 'When';

  @override
  String get itemBookReviewQuantity => 'How many';

  @override
  String get itemBookReviewGetting => 'Getting it';

  @override
  String get itemBookReviewWhere => 'Where';

  @override
  String get itemBookReviewNote => 'Note';

  @override
  String get itemBookReviewPrice => 'Price';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get reviewsNone => 'No reviews yet.';

  @override
  String reviewsSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String get reviewsLoadFailed => 'We couldn\'t load the reviews.';

  @override
  String get reviewWrite => 'Leave a review';

  @override
  String get ticketReviewed => 'Reviewed';

  @override
  String get ticketBookAgain => 'Book again';

  @override
  String get reviewTitle => 'How was it?';

  @override
  String get reviewHint => 'Tell others what it was like (optional)';

  @override
  String get reviewSubmit => 'Post review';

  @override
  String get reviewThanks => 'Thanks, your review is posted.';

  @override
  String get reviewFailed => 'We couldn\'t post your review. Try again.';

  @override
  String get reviewPickStars => 'Choose a star rating.';

  @override
  String get republicPostTitle => 'Post';

  @override
  String get republicPostGone => 'This post is not available';

  @override
  String get republicPostGoneBody =>
      'It may have been deleted, or it is not shared with you.';

  @override
  String get republicTitle => 'Republic';

  @override
  String get republicViewPosts => 'Posts';

  @override
  String get republicPostVideo => 'Post a reel';

  @override
  String get republicFilterSections => 'Filter by section';

  @override
  String get republicVideos => 'Reels';

  @override
  String get republicVideosSeeAll => 'See all';

  @override
  String get republicVideosEmpty => 'No reels yet';

  @override
  String get republicVideosEmptyHint =>
      'Reels people post in the Republic show up here.';

  @override
  String get republicNearYou => 'Reels near you';

  @override
  String get republicNearYouOff => 'Show all reels';

  @override
  String get republicNearYouDenied =>
      'Allow location access to see reels near you.';

  @override
  String get republicNearYouUnknown => 'Couldn\'t work out where you are.';

  @override
  String get republicNearYouEmpty => 'No reels near you yet';

  @override
  String get republicNearYouEmptyHint =>
      'Reels will show here as Foxers post them.';

  @override
  String get republicComposeWhere => 'Where was this reel taken?';

  @override
  String get republicComposeWhereRequired =>
      'Pick the province and city where this reel was taken.';

  @override
  String get republicVideoFailed => 'This reel could not play.';

  @override
  String get playerForYou => 'For You';

  @override
  String get playerImIn => 'I\'m in';

  @override
  String get playerSave => 'Save';

  @override
  String get playerUnsave => 'Remove from saved';

  @override
  String get playerFullScreen => 'Full screen';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String playerSpeed(String speed) {
    return '${speed}x';
  }

  @override
  String get republicVideoSoundOn => 'Turn sound on';

  @override
  String get republicVideoSoundOff => 'Turn sound off';

  @override
  String get republicRowBody => 'What the community is posting';

  @override
  String get republicTabAll => 'All';

  @override
  String get republicTabCommunity => 'Community';

  @override
  String get republicTabMarketplace => 'Marketplace';

  @override
  String get republicEmpty => 'Nothing posted here yet. Be the first.';

  @override
  String get republicPost => 'Post';

  @override
  String get republicDraftRestored => 'Draft restored';

  @override
  String get republicCompose => 'New post';

  @override
  String get republicComposeHint => 'Share something with the Republic';

  @override
  String get republicPosted => 'Posted.';

  @override
  String get republicPostFailed => 'We couldn\'t post that. Try again.';

  @override
  String get republicLikeFailed => 'We couldn\'t save your like.';

  @override
  String get republicComments => 'Comments';

  @override
  String get republicNoComments => 'No comments yet';

  @override
  String get republicCommentHint => 'Add a comment';

  @override
  String get republicSend => 'Send';

  @override
  String get republicCommentFailed => 'We couldn\'t post your comment.';

  @override
  String get republicAddVideo => 'Add a video';

  @override
  String get republicRemoveVideo => 'Remove video';

  @override
  String get republicVideoTooLarge =>
      'That video is over 100 MB. Pick a shorter one.';

  @override
  String republicVideoSize(String size) {
    return '$size MB';
  }

  @override
  String republicVideoUploading(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get republicEdited => 'edited';

  @override
  String get republicJustNow => 'now';

  @override
  String republicMinutesAgo(int count) {
    return '${count}m';
  }

  @override
  String republicHoursAgo(int count) {
    return '${count}h';
  }

  @override
  String get republicMore => 'More';

  @override
  String get republicSeeMore => 'See more';

  @override
  String get republicSeeLess => 'See less';

  @override
  String get republicMenuCopyLink => 'Copy link';

  @override
  String get republicMenuSave => 'Save post';

  @override
  String get republicMenuUnsave => 'Unsave';

  @override
  String get republicMenuEdit => 'Edit post';

  @override
  String get republicMenuDelete => 'Delete post';

  @override
  String get republicMenuHide => 'Hide post';

  @override
  String get republicMenuReport => 'Report post';

  @override
  String get republicLinkCopied => 'Link copied';

  @override
  String get republicSaved => 'Saved';

  @override
  String get republicUnsaved => 'Removed from saved';

  @override
  String get republicUndo => 'Undo';

  @override
  String get republicHidden => 'Post hidden';

  @override
  String get republicDeleted => 'Post deleted';

  @override
  String get republicEditTitle => 'Edit post';

  @override
  String get republicEditSave => 'Save';

  @override
  String get republicUpdated => 'Post updated';

  @override
  String get republicDeleteTitle => 'Delete this post?';

  @override
  String get republicDeleteBody => 'This cannot be undone.';

  @override
  String get republicDeleteConfirm => 'Delete';

  @override
  String get republicCancel => 'Cancel';

  @override
  String republicMenuBlock(String name) {
    return 'Block $name';
  }

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody =>
      'You will no longer see each other\'s posts and they cannot message you. You can unblock them any time in Settings.';

  @override
  String get blockConfirm => 'Block';

  @override
  String blockDone(String name) {
    return '$name is blocked.';
  }

  @override
  String get blockFailed => 'Could not block them. Try again.';

  @override
  String get foxerMenuBlock => 'Block';

  @override
  String get foxerMenuReport => 'Report';

  @override
  String get citizenNotFound => 'Citizen profile not found';

  @override
  String get citizenNotFoundBody =>
      'This citizen may not exist, has changed their handle, or their passport is private.';

  @override
  String get citizenShare => 'Share profile';

  @override
  String get citizenLinkCopied => 'Profile link copied.';

  @override
  String get citizenMessage => 'Message';

  @override
  String get citizenMessageFailed => 'Could not open the chat. Try again.';

  @override
  String get citizenPartner => 'Partner Foxer';

  @override
  String citizenSince(String year) {
    return 'Citizen since $year';
  }

  @override
  String get citizenFollowers => 'Followers';

  @override
  String get citizenFollowing => 'Following';

  @override
  String get citizenStatStamps => 'Stamps';

  @override
  String get citizenStatBadges => 'Badges';

  @override
  String get citizenStatPosts => 'Posts';

  @override
  String get citizenTabStamps => 'Stamps';

  @override
  String get citizenTabBadges => 'Badges';

  @override
  String get citizenTabActivity => 'Activity';

  @override
  String get citizenTabPosts => 'Posts';

  @override
  String get citizenMore => 'More';

  @override
  String get citizenTabOfferings => 'Offerings';

  @override
  String foxStampLabel(String details) {
    return 'Passport stamp: $details';
  }

  @override
  String get citizenNoStamps => 'No venue stamps yet';

  @override
  String get citizenNoStampsBody =>
      'Going to events at verified Republic venues earns collectible passport stamps.';

  @override
  String get citizenNoBadges => 'No badges earned yet';

  @override
  String get citizenNoBadgesBody =>
      'Badges come from exploring venues and posting in the community.';

  @override
  String get citizenNoPosts => 'No Republic posts yet';

  @override
  String get citizenAddBio => 'Add a bio';

  @override
  String get citizenLinkFailed => 'Could not open that link.';

  @override
  String get citizenLoadMore => 'Load more';

  @override
  String citizenComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get citizenNoPostsBody =>
      'This citizen has not shared anything in the Republic feed yet.';

  @override
  String citizenUnlocked(String date) {
    return 'Unlocked $date';
  }

  @override
  String get citizenVenues => 'Venues hosted';

  @override
  String get citizenServices => 'Talent and services';

  @override
  String get citizenGear => 'Equipment';

  @override
  String get reportUserTitle => 'Report this Foxer';

  @override
  String get reportVenueTitle => 'Report this venue';

  @override
  String get reportFailed => 'Could not send the report. Try again.';

  @override
  String get venueReport => 'Report this venue';

  @override
  String get republicActionFailed => 'That didn\'t work. Try again.';

  @override
  String get republicSavedTitle => 'Saved posts';

  @override
  String get republicSavedEmpty =>
      'Nothing saved yet. Save a post from its menu.';

  @override
  String get republicReportTitle => 'Report this post';

  @override
  String get republicReported => 'Thanks, we\'ll take a look.';

  @override
  String get republicReasonSpam => 'Spam';

  @override
  String get republicReasonHarassment => 'Harassment or bullying';

  @override
  String get republicReasonHate => 'Hate speech';

  @override
  String get republicReasonNudity => 'Nudity or sexual content';

  @override
  String get republicReasonViolence => 'Violence or dangerous content';

  @override
  String get republicReasonMisinfo => 'Misinformation';

  @override
  String get republicReasonOther => 'Something else';

  @override
  String get republicComposePrompt => 'What\'s on your mind?';

  @override
  String get republicLike => 'Like';

  @override
  String get republicReactLove => 'Love';

  @override
  String get republicReactHaha => 'Haha';

  @override
  String get republicReactWow => 'Wow';

  @override
  String get republicReactSad => 'Sad';

  @override
  String get republicReactAngry => 'Angry';

  @override
  String get republicReactions => 'Reactions';

  @override
  String get republicHoldHint => 'Slide, then let go';

  @override
  String republicWhoAll(int count) {
    return 'All $count';
  }

  @override
  String republicSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String republicSearchTagged(int count, String tag) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts tagged $tag',
      one: '1 post tagged $tag',
    );
    return '$_temp0';
  }

  @override
  String get republicSearchRelated => 'Related tags';

  @override
  String republicSearchMeta(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reactions',
      one: '1 reaction',
    );
    return '$time · $_temp0';
  }

  @override
  String get republicSearchClose => 'Close search';

  @override
  String get republicTabPartners => 'Partners';

  @override
  String get republicSearchHint => 'Search the Republic';

  @override
  String republicSearchEmpty(String query) {
    return 'No posts match “$query”.';
  }

  @override
  String get republicClearSearch => 'Clear search';

  @override
  String get republicShare => 'Share';

  @override
  String get republicRepost => 'Repost';

  @override
  String get republicRepostTitle => 'Repost to your feed';

  @override
  String get republicRepostHint => 'Say something about this…';

  @override
  String get republicReposted => 'Reposted to your feed.';

  @override
  String get republicSendInMessage => 'Send in message';

  @override
  String get republicSendPostTitle => 'Send post';

  @override
  String get republicSendSearch => 'Search your chats';

  @override
  String get republicSendCaptionHint => 'Add a message…';

  @override
  String get republicSendNoChats => 'No chats to send to. Start a chat first.';

  @override
  String get republicPostSent => 'Post sent.';

  @override
  String republicPostSentMany(int count) {
    return 'Post sent to $count chats.';
  }

  @override
  String get republicSendPostFailed =>
      'We couldn\'t send that post. Try again.';

  @override
  String get republicVerifiedStamp => 'Verified Venue Stamp';

  @override
  String get republicVerifiedBooking => 'Verified booking';

  @override
  String republicVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get republicVoteFailed => 'Your vote didn\'t go through.';

  @override
  String get republicPinned => 'Featured in Republic';

  @override
  String get republicFromEarlier => 'From earlier';

  @override
  String get republicVenueSpotlight => 'Venue spotlight';

  @override
  String get republicSortPosts => 'Sort posts';

  @override
  String get republicSortForYou => 'For you';

  @override
  String get republicSortRecent => 'Recent';

  @override
  String republicNewPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new posts',
      one: '1 new post',
    );
    return '$_temp0';
  }

  @override
  String get republicBookVenue => 'Book venue';

  @override
  String get republicRentGear => 'Rent gear';

  @override
  String get republicBookService => 'Book service';

  @override
  String get republicGetTickets => 'Get tickets';

  @override
  String get republicMessage => 'Message';

  @override
  String get republicPartnerTitle => 'Official Partner Foxer opportunity';

  @override
  String get republicPartnerBody =>
      'Available for funding, package allocations and co-host production.';

  @override
  String get republicContactPartner => 'Contact partner';

  @override
  String get republicSharedPost => 'Shared a post';

  @override
  String get commentsCreator => 'Creator';

  @override
  String get commentsAddHint => 'Add a comment…';

  @override
  String get commentsMention => 'Mention someone';

  @override
  String commentsViewMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View $count more replies',
      one: 'View 1 more reply',
    );
    return '$_temp0';
  }

  @override
  String get commentsHideReplies => 'Hide replies';

  @override
  String get commentsCopyText => 'Copy text';

  @override
  String get commentsCopied => 'Comment copied';

  @override
  String get shareTitle => 'Share';

  @override
  String get shareSendInMessages => 'Send in Messages';

  @override
  String get shareOnFoxPassport => 'On FoxPassport';

  @override
  String get shareOutside => 'Share outside FoxPassport';

  @override
  String get sharePlanLike => 'Plan one like this';

  @override
  String get shareTextMessage => 'Text message';

  @override
  String get shareEmail => 'Email';

  @override
  String get shareNotInterested => 'Not interested';

  @override
  String shareSendTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $count',
      one: 'Send to 1',
    );
    return '$_temp0';
  }

  @override
  String get shareReposted =>
      'Reposted to your profile · Your followers will see it in Following';

  @override
  String get shareUndo => 'Undo';

  @override
  String get shareRepostUndone => 'Repost removed';

  @override
  String get republicTypeStory => 'Story';

  @override
  String get republicTypePoll => 'Poll';

  @override
  String get republicTypeVenue => 'Spotlight';

  @override
  String get republicVisibility => 'Who can see this';

  @override
  String get republicVisibilityPublic => 'Public';

  @override
  String get republicVisibilityFollowers => 'Followers';

  @override
  String get republicVisibilityOnlyMe => 'Only me';

  @override
  String get republicPosting => 'Posting…';

  @override
  String republicPostingPercent(int percent) {
    return 'Posting… $percent%';
  }

  @override
  String get republicPollHint => 'Ask the Republic a question…';

  @override
  String republicPollOption(int n) {
    return 'Option $n';
  }

  @override
  String get republicAddOption => 'Add option';

  @override
  String get republicAddPhotos => 'Add photos';

  @override
  String republicPhotoCount(int count, int max) {
    return '$count of $max photos';
  }

  @override
  String get republicComposeNeedTwo => 'Fill at least 2 options to post.';

  @override
  String republicComposePhotos(int count, int max) {
    return 'Photos $count of $max';
  }

  @override
  String get republicComposeVideo => 'Video';

  @override
  String get republicComposeTrayNote =>
      'Videos up to 100 MB. Video posts also show up in Home.';

  @override
  String republicComposeCitizenLimit(int count) {
    return 'A post can have up to $count photos, or one video.';
  }

  @override
  String get republicChooseVenue => 'Choose a venue';

  @override
  String get republicNoVenues => 'You don\'t have a venue to spotlight yet.';

  @override
  String get republicReply => 'Reply';

  @override
  String republicReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get republicEditingComment => 'Editing your comment';

  @override
  String get republicEditComment => 'Edit';

  @override
  String get republicDeleteComment => 'Delete comment';

  @override
  String get republicDeleteCommentTitle => 'Delete this comment?';

  @override
  String get republicNoReactions => 'No reactions yet.';

  @override
  String republicCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String republicRepostsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reposts',
      one: '$n repost',
    );
    return '$_temp0';
  }

  @override
  String republicViewsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n views',
      one: '$n view',
    );
    return '$_temp0';
  }

  @override
  String republicSendsCount(String n) {
    return '$n sent';
  }

  @override
  String republicSharesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n shares',
      one: '$n share',
    );
    return '$_temp0';
  }

  @override
  String republicDaysAgo(int count) {
    return '${count}d';
  }

  @override
  String get passportTabProgress => 'Progress';

  @override
  String get passportTabStamps => 'Stamps';

  @override
  String get passportTabMatches => 'Matches';

  @override
  String get passportTabSaved => 'Saved';

  @override
  String get passportShareProfile => 'Share profile';

  @override
  String get passportMenu => 'Passport menu';

  @override
  String get passportSavedPrivate => 'Only you can see what you saved';

  @override
  String get passportMenuWallet => 'Wallet';

  @override
  String get passportMenuRewards => 'Rewards';

  @override
  String get passportMenuMatches => 'Match requests';

  @override
  String get passportMenuBecomeFoxer => 'Become a Foxer';

  @override
  String get passportMenuSettings => 'Settings and privacy';

  @override
  String get passportMenuQr => 'My QR code';

  @override
  String get passportMenuYours => 'Yours only';

  @override
  String get passportMenuGrow => 'Grow';

  @override
  String get passportMenuAccount => 'Account';

  @override
  String passportMenuHandle(String handle) {
    return '@$handle · Citizen';
  }

  @override
  String get passportMenuWalletSub => 'Your Tokens and history';

  @override
  String get passportMenuRewardsSub =>
      'Milestones, challenges and what Tokens buy';

  @override
  String get passportMenuPlacesSub => 'Places you\'ve added';

  @override
  String get passportMenuMatchesSub => 'Also in Bookings';

  @override
  String get passportMenuBecomeFoxerSub => 'Host, list a venue, gear or talent';

  @override
  String get passportTabEarn => 'Earn';

  @override
  String get passportSavedEmpty => 'No saved posts yet.';

  @override
  String get passportSavedAction => 'Browse Republic';

  @override
  String get passportEarnIntro =>
      'Apply to become a Foxer — hosts, venues, gear and talent keep FoxPassport running.';

  @override
  String get passportEarnApply => 'Apply on web';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You will need to log in again to use FoxPassport.';

  @override
  String get signOutStay => 'Stay signed in';

  @override
  String get signOutFailed => 'We couldn\'t sign you out. Try again.';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileUsernameLabel => 'Username';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileSocialTitle => 'Social links';

  @override
  String get profileSocialHint =>
      'Shown on your profile, so people can find you elsewhere.';

  @override
  String get profileSocialAdd => 'Add social link';

  @override
  String get profileSocialRemove => 'Remove';

  @override
  String get profileSocialDone => 'Done';

  @override
  String get profileSocialHandleHint => '@yourname or a link';

  @override
  String get profileSocialWebsiteHint => 'https://your-site.com';

  @override
  String get profilePrivateTitle => 'Private profile';

  @override
  String get profilePrivateBody =>
      'New followers must be approved by you. Your followers and following lists are hidden from everyone else.';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profilePhotoUpdated => 'Your photo was updated.';

  @override
  String get profilePhotoFailed => 'We couldn\'t update your photo. Try again.';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileUpdated => 'Your profile was updated.';

  @override
  String get profileUpdateFailed =>
      'We couldn\'t update your profile. Try again.';

  @override
  String get profileLoadFailed =>
      'We couldn\'t load your full profile, so this shows what we have.';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileVerify => 'Verify your identity';

  @override
  String get identityTitle => 'Verify your identity';

  @override
  String get identityLoadFailed => 'Could not load your verification.';

  @override
  String get identityIntro =>
      'Optional. Send a photo of a government ID and an admin will review it. Approval adds a Verified badge to your profile. You can book without it.';

  @override
  String get identityKind => 'WHAT ARE YOU SENDING?';

  @override
  String get identityTypePassport => 'Passport';

  @override
  String get identityTypeLicense => 'Driver\'s license';

  @override
  String get identityTypeNational => 'National ID';

  @override
  String get identityTypeOther => 'Other';

  @override
  String get identityIdPhoto => 'Photo of your ID';

  @override
  String get identitySelfie => 'Selfie (optional)';

  @override
  String get identityChosen => 'added';

  @override
  String get identitySubmit => 'Send for review';

  @override
  String get identitySent => 'Sent. We\'ll review it soon.';

  @override
  String get identityFailed => 'Could not send your ID. Try again.';

  @override
  String get identityVerified => 'Your identity is verified.';

  @override
  String identityPending(String date) {
    return 'Your ID is being reviewed. Sent $date.';
  }

  @override
  String get identityRejected =>
      'Your last submission was not approved. You can send another.';

  @override
  String identityRejectedWhy(String reason) {
    return 'Your last submission was not approved: $reason';
  }

  @override
  String a11yDecrease(String thing) {
    return 'Decrease $thing';
  }

  @override
  String a11yIncrease(String thing) {
    return 'Increase $thing';
  }

  @override
  String get teamTitle => 'Team';

  @override
  String get bidsTitle => 'Applications';

  @override
  String get openSlotsTitle => 'Open event slots';

  @override
  String get openSlotsEmpty => 'No open slots right now';

  @override
  String get openSlotsEmptyBody => 'Events looking for a service show here.';

  @override
  String get openSlotsAnySlot => 'A service';

  @override
  String get openSlotsAnyGear => 'Gear';

  @override
  String get openSlotsGear => 'Your gear';

  @override
  String get openSlotsNoGear => 'List some gear first.';

  @override
  String get openSlotsApply => 'Apply';

  @override
  String openSlotsApplyTo(String event) {
    return 'Apply to $event';
  }

  @override
  String get openSlotsService => 'Your service';

  @override
  String openSlotsPrice(String currency) {
    return 'Your price ($currency)';
  }

  @override
  String get openSlotsPitch => 'Tell them why you fit';

  @override
  String get openSlotsSend => 'Send application';

  @override
  String get openSlotsApplied => 'Application sent.';

  @override
  String get openSlotsNoService => 'List a service first.';

  @override
  String get openSlotsFailed => 'Could not send. Try again.';

  @override
  String get bidsIntro =>
      'Foxers who applied to supply your events. Accepting one adds them to the event.';

  @override
  String get bidsEmpty => 'No applications yet';

  @override
  String get bidsEmptyBody =>
      'When a Foxer offers a service or gear for this event, it shows here.';

  @override
  String bidFor(String slot) {
    return 'For: $slot';
  }

  @override
  String get bidAccept => 'Accept';

  @override
  String get bidReject => 'Decline';

  @override
  String get bidLowest => 'Lowest';

  @override
  String get bidAccepted => 'Accepted. They are on the event.';

  @override
  String get bidRejected => 'Declined.';

  @override
  String get bidActionFailed => 'Could not answer. Try again.';

  @override
  String get bidStatusAccepted => 'Accepted';

  @override
  String get bidStatusRejected => 'Declined';

  @override
  String get bidStatusWithdrawn => 'Withdrawn';

  @override
  String get teamIntro =>
      'Add Organizers and Check-in Helpers to what you run. Prices, payouts, refunds and the team itself stay with you.';

  @override
  String get teamYourVenues => 'Your venues';

  @override
  String get teamYourEvents => 'Your upcoming events';

  @override
  String get teamNoVenues => 'You have no venues yet.';

  @override
  String get teamNoEvents => 'You have no upcoming events.';

  @override
  String get teamAcceptsTitle => 'Accept requests from Organizers';

  @override
  String get teamAcceptsBody =>
      'Approved Organizers can ask to join. You decide on every request.';

  @override
  String get teamRequests => 'Requests to join';

  @override
  String get teamAccept => 'Accept';

  @override
  String get teamDecline => 'Decline';

  @override
  String get teamKindOrganizer => 'Organizer';

  @override
  String get teamKindHelper => 'Check-in Helper';

  @override
  String get teamHintOrganizer =>
      'An approved Organizer who helps you run this. Find them by name or city, or type their email. They must accept, and the invitation expires after 14 days.';

  @override
  String get teamHintHelper =>
      'Anyone, added straight away, who can only check guests in at the door.';

  @override
  String get teamFieldOrganizer => 'Search by name or city, or type an email';

  @override
  String get teamFieldHelper => 'Their email address';

  @override
  String get teamSendInvite => 'Send invitation';

  @override
  String get teamAddHelper => 'Add helper';

  @override
  String get teamSearching => 'Searching Organizers…';

  @override
  String get teamNoMatches =>
      'No approved Organizers match. You can still invite someone by email.';

  @override
  String get teamInvite => 'Invite';

  @override
  String get teamOnTeamAlready => 'On the team';

  @override
  String get teamOnTheTeam => 'On the team';

  @override
  String get teamWaiting => 'Waiting for an answer';

  @override
  String teamSince(String date) {
    return 'Since $date';
  }

  @override
  String teamExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get teamEmpty => 'No one else yet. Only you can run this.';

  @override
  String get teamLoadFailed => 'Couldn\'t load your team.';

  @override
  String get teamRemove => 'Remove';

  @override
  String get teamWithdraw => 'Withdraw';

  @override
  String teamRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get teamRemoveBody => 'They will no longer be on this team.';

  @override
  String teamWithdrawTitle(String name) {
    return 'Withdraw the invitation to $name?';
  }

  @override
  String get teamWithdrawBody => 'They will no longer be able to accept it.';

  @override
  String teamPast(int count) {
    return 'Past ($count)';
  }

  @override
  String get teamPastExpired => 'Invitation expired';

  @override
  String get teamPastDeclined => 'Declined';

  @override
  String get teamPastFinished => 'Event over';

  @override
  String get teamPastLeft => 'Left';

  @override
  String get teamPastRevoked => 'Organizer role removed';

  @override
  String get teamPastRemoved => 'Removed';

  @override
  String get teamInvited => 'Invitation sent';

  @override
  String get teamHelperAdded => 'Helper added';

  @override
  String get teamRemoved => 'Removed from the team';

  @override
  String get teamWithdrawn => 'Invitation withdrawn';

  @override
  String get teamRequestAccepted => 'Request accepted';

  @override
  String get teamRequestDeclined => 'Request declined';

  @override
  String get teamActionFailed => 'That didn\'t go through. Try again.';

  @override
  String get roleApplyTitle => 'Apply';

  @override
  String get roleApplyAbout => 'About what you offer';

  @override
  String get roleApplyBusiness => 'Business or trade name';

  @override
  String get roleApplyProviderTypes =>
      'Gear, services, or performances you offer';

  @override
  String get roleApplyServiceTypes => 'Services you offer';

  @override
  String get roleApplyCommaHint => 'Separate with commas';

  @override
  String get roleApplyExperience => 'Years of experience';

  @override
  String get roleApplyPortfolio => 'Links to your work';

  @override
  String get profileSpecialties => 'Specialties';

  @override
  String get profileSpecialtiesHint => 'What you offer. Choose at least one.';

  @override
  String get profileSpecialtiesRequired => 'Choose at least one specialty.';

  @override
  String get roleApplySpecializationsProvider =>
      'Specializations (choose at least one)';

  @override
  String get roleApplySpecializationsOther => 'Specializations (up to 3)';

  @override
  String get roleApplySuggestSpecialtyPrompt => 'Suggest a category';

  @override
  String get roleApplySuggestSpecialtyLabel => 'Category name';

  @override
  String get roleApplySuggestSpecialtySend => 'Send for review';

  @override
  String roleApplySuggestSpecialtySent(String name) {
    return 'Thanks! \"$name\" was sent for review. Pick from the list for now.';
  }

  @override
  String get roleApplySuggestSpecialtyFailed =>
      'Couldn\'t send your suggestion. Try again.';

  @override
  String get roleApplySuggestLead => 'Don\'t see yours?';

  @override
  String get roleApplySuggestClose => 'Close';

  @override
  String get roleApplySuggestHint => 'e.g. Drone photography';

  @override
  String get roleApplySuggestHelp =>
      'Our team reviews it. It\'s not added to your picks.';

  @override
  String get provApplyEyebrow => 'Provider Foxer';

  @override
  String get applyWorkKindQuestion => 'What kind of work do you do?';

  @override
  String get applyWorkKindGear => 'Gear & services';

  @override
  String get applyWorkKindCoordination => 'Event coordination';

  @override
  String get provApplyIntroTitle =>
      'Rent out gear or offer a service at events';

  @override
  String get provApplyIntroBody =>
      'Tell us what you do. Citizens and Event Foxers find you by the categories you pick, so choose every one you really work in.';

  @override
  String get provApplyStepBusiness => 'Your business';

  @override
  String get provApplyStepBusinessHint => 'Name, area, experience';

  @override
  String get provApplyStepCategories => 'Your categories';

  @override
  String get provApplyStepCategoriesHint => 'What you offer, and your main one';

  @override
  String get provApplyStepDetails => 'About each category';

  @override
  String get provApplyStepDetailsHint => 'A short line and photos of your work';

  @override
  String get provApplyStepDocuments => 'Documents';

  @override
  String get provApplyStepDocumentsHint =>
      'ID, clearance, tax ID, business permit, selfie';

  @override
  String get provApplyDuration => 'Takes about 10 minutes.';

  @override
  String get provApplyStart => 'Start';

  @override
  String get provApplyClose => 'Close';

  @override
  String get provApplyBack => 'Back';

  @override
  String provApplyStepOf(int number, int total) {
    return 'Step $number of $total';
  }

  @override
  String get provApplyBusinessNameHelp =>
      'Shown on your profile and listings. Your own name is fine.';

  @override
  String get provApplyBasedIn => 'Where you\'re based';

  @override
  String get provApplyBasedInHint => 'City, Province';

  @override
  String get provApplyLocateFailed =>
      'We couldn\'t find your city. Try again, or type it.';

  @override
  String get provApplyTravel => 'How far you\'ll travel for an event';

  @override
  String get provApplyTravelCity => 'My city only';

  @override
  String get provApplyTravelProvince => 'My province';

  @override
  String get provApplyTravelAnywhere => 'Anywhere';

  @override
  String get provApplyYears => 'Years doing events';

  @override
  String expWholeYears(int max) {
    return 'Enter whole years (0–$max)';
  }

  @override
  String expMaxYears(int max) {
    return 'Maximum is $max years. More than that? Tick the box below.';
  }

  @override
  String expMaxYearsClaim(int max) {
    return 'Maximum is $max years';
  }

  @override
  String expClaimTitle(int years) {
    return 'I have more than $years years of experience';
  }

  @override
  String expClaimHint(int max) {
    return 'You can then enter up to $max years, with a CV that proves them.';
  }

  @override
  String expClaimBracket(int years, String bracket) {
    return '$years years counts as $bracket. Experience over 30 is grouped: 30+, 35+, 40+, 45+, 50.';
  }

  @override
  String get expClaimCvRules =>
      'Your CV must be a PDF. It must list every role behind the years you\'re claiming, with dates, and at least 2 references (name, relationship, phone or email) who can confirm them. Our team will contact them before your application is approved.';

  @override
  String get expClaimCvLabel => 'CV with references (PDF)';

  @override
  String expClaimTooFew(int years) {
    return 'Enter more than $years years, or untick the box';
  }

  @override
  String get expClaimCvPdf => 'Upload your CV as a PDF';

  @override
  String expClaimReview(String bracket) {
    return '$bracket (CV attached)';
  }

  @override
  String get provApplyLinks => 'Links to your work (optional)';

  @override
  String get provApplyLinksHelp =>
      'Add any you have. Typing facebook.com/yourpage is enough.';

  @override
  String get provLinkFacebook => 'Facebook';

  @override
  String get provLinkInstagram => 'Instagram';

  @override
  String get provLinkTiktok => 'TikTok';

  @override
  String get provLinkYoutube => 'YouTube';

  @override
  String get provLinkWebsite => 'Website';

  @override
  String get provLinkFacebookHint => 'facebook.com/yourpage';

  @override
  String get provLinkInstagramHint => 'instagram.com/yourname';

  @override
  String get provLinkTiktokHint => 'tiktok.com/@yourname';

  @override
  String get provLinkYoutubeHint => 'youtube.com/@yourchannel';

  @override
  String get provLinkWebsiteHint => 'yourwebsite.com';

  @override
  String get provLinkInvalid => 'That isn\'t a web address';

  @override
  String provLinkWrongSite(String site) {
    return 'That link isn\'t on $site';
  }

  @override
  String get provApplyNextCategories => 'Next: categories';

  @override
  String get provApplyCategoriesTitle => 'What do you offer?';

  @override
  String get provApplyCategoriesBody =>
      'Under each main category, tap everything you do. Use the star to mark your main one.';

  @override
  String get provApplyGroupEyebrow => 'Main category';

  @override
  String get provApplyGroupOther => 'More';

  @override
  String provApplyGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to pick from',
      one: '1 to pick from',
    );
    return '$_temp0';
  }

  @override
  String provApplyGroupPicked(int count) {
    return '$count picked';
  }

  @override
  String provApplyGroupSemantics(String name, int picked) {
    return 'Main category $name, $picked picked';
  }

  @override
  String get provApplyMain => 'MAIN';

  @override
  String get provApplyPicked => 'Picked';

  @override
  String provApplyMakeMain(String name) {
    return 'Make $name your main category';
  }

  @override
  String provApplyIsMain(String name) {
    return '$name is your main category';
  }

  @override
  String get provApplyNothingPicked => 'Nothing picked yet';

  @override
  String provApplyPickedSummary(int count, String main) {
    return '$count picked · $main is your main';
  }

  @override
  String get provApplyNextDetails => 'Next: about each one';

  @override
  String get provApplyPickOne => 'Pick at least one';

  @override
  String get provApplyDetailsTitle => 'Tell us about each one';

  @override
  String get provApplyDetailsBody =>
      'A line and a few photos per category help us approve it.';

  @override
  String get provApplyWhatYouOffer => 'What you offer';

  @override
  String get provApplyPhotos => 'Photos of your work';

  @override
  String provApplyPhotosMax(int max) {
    return '(up to $max)';
  }

  @override
  String get provApplyAddPhoto => 'Add a photo';

  @override
  String get provApplyRemovePhoto => 'Remove photo';

  @override
  String provApplyDetailDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done · $count photos',
      one: 'Done · 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get provApplyDetailTodo => 'Add a line and at least 1 photo';

  @override
  String get provApplyNextDocuments => 'Next: documents';

  @override
  String get provApplyDocumentsTitle => 'Documents';

  @override
  String get provApplyDocumentsBody =>
      'Only our review team sees these. Clear photos speed up approval.';

  @override
  String get provApplyDocId => 'Valid government ID';

  @override
  String get provApplyDocNbi => 'Police or background clearance';

  @override
  String get provApplyDocTin => 'Tax ID document';

  @override
  String get kycDocTaxNote => 'A card, certificate or official letter is fine.';

  @override
  String get provApplyDocBir => 'Business registration or permit';

  @override
  String get provApplyDocSelfie => 'Selfie holding your ID';

  @override
  String get provApplyRequired => 'Required';

  @override
  String get provApplyUpload => 'Upload';

  @override
  String get provApplyReplace => 'Replace';

  @override
  String get provApplyTake => 'Take';

  @override
  String get provApplyForCategories => 'For your categories';

  @override
  String get provApplyForCategoriesBody =>
      'Some categories ask for more, like a food safety permit for catering. We\'ll tell you if yours do.';

  @override
  String provApplyDocsLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents still to add',
      one: '1 document still to add',
    );
    return '$_temp0';
  }

  @override
  String get provApplyReviewButton => 'Review application';

  @override
  String get provApplyReview => 'Review';

  @override
  String get provApplyCheckAndSend => 'Check and send';

  @override
  String get provApplyBusinessSection => 'Business';

  @override
  String get provApplyCategoriesSection => 'Categories';

  @override
  String get provApplyDocumentsSection => 'Documents';

  @override
  String get provApplyEdit => 'Edit';

  @override
  String provApplyYearsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get provApplyEachDescribed => 'Each with a description and photos.';

  @override
  String provApplyAllDocs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents added',
      one: '1 document added',
    );
    return '$_temp0';
  }

  @override
  String get provApplyAgree =>
      'I agree to the Provider Terms and confirm my details and documents are true.';

  @override
  String get provApplyReviewNote =>
      'Our team checks your documents and categories before you go live.';

  @override
  String get provApplySentTitle => 'Application sent';

  @override
  String get provApplySentBody =>
      'We usually reply within 1 to 3 days. We\'ll notify you when it\'s checked.';

  @override
  String get provApplySentStep1 => 'Sent';

  @override
  String provApplySentToday(String time) {
    return 'Today, $time';
  }

  @override
  String get provApplySentStep2 => 'We check your documents and each category';

  @override
  String get provApplyInProgress => 'In progress';

  @override
  String get provApplySentStep3 => 'Approved categories go live';

  @override
  String get provApplySentStep3Hint =>
      'You show up in search, and can list items in them';

  @override
  String get provApplyUnderReview => 'Under review';

  @override
  String get provApplyDone => 'Done';

  @override
  String get provApplyOptional => 'Optional';

  @override
  String get roleWizStepAboutYou => 'About you';

  @override
  String get roleWizAboutYouHint => 'Your experience and where you work';

  @override
  String get roleWizAboutSection => 'About you';

  @override
  String get roleWizDuration => 'Takes about 5 minutes.';

  @override
  String get roleWizVenueIntroTitle => 'List your venue for events';

  @override
  String get roleWizVenueIntroBody =>
      'Tell us about your business. Citizens and Event Foxers find your venues by the categories you pick.';

  @override
  String get roleWizVenueAboutHint => 'Name, contact, address, tax ID';

  @override
  String get roleWizVenueCategoriesHint =>
      'The kinds of venue you run, up to 3';

  @override
  String get roleWizVenueCategoriesTitle => 'What kind of venues?';

  @override
  String get roleWizEventIntroTitle => 'Create and run events on FoxPassport';

  @override
  String get roleWizEventIntroBody =>
      'Tell us about your experience. Citizens find your events by the categories you pick.';

  @override
  String get roleWizEventCategoriesHint => 'The events you run, up to 3';

  @override
  String get roleWizEventCategoriesTitle => 'What events do you run?';

  @override
  String get roleWizEventDocsHint =>
      'ID, clearance, tax ID, business permit, selfie, portfolio';

  @override
  String get roleWizCoordIntroTitle => 'Run the logistics on event day';

  @override
  String get roleWizCoordIntroBody =>
      'Tell us about your experience. Hosts and Event Foxers bring you in to manage on-site operations.';

  @override
  String get roleWizCoordNeedsProviderBody =>
      'Event coordination is a Provider Foxer specialty. Apply as a Provider Foxer and pick Event coordinators; it asks for a police or background clearance.';

  @override
  String get roleWizCoordCategoriesHint =>
      'Events and venues you\'ve helped run, up to 3';

  @override
  String get roleWizCoordCategoriesTitle => 'What have you helped run?';

  @override
  String get roleWizCoordDocsHint => 'ID, background clearance, selfie';

  @override
  String roleWizCategoriesBody(int max) {
    return 'Pick up to $max.';
  }

  @override
  String roleWizPickedOf(int count, int max) {
    return '$count of $max picked';
  }

  @override
  String get roleWizYearsOptional => 'Years doing events (optional)';

  @override
  String get roleWizPortfolioFile => 'Portfolio or resume';

  @override
  String get roleApplyIds => 'Documents';

  @override
  String get roleApplyIdsHint =>
      'An admin checks these. They are kept private.';

  @override
  String get roleApplyNbiNumber => 'Clearance number';

  @override
  String get roleApplyTin => 'Tax ID (optional)';

  @override
  String get roleApplyDocId => 'Primary valid ID';

  @override
  String get roleApplyDocNbi => 'Police or background clearance';

  @override
  String get roleApplyDocTin => 'Tax ID document';

  @override
  String get roleApplyDocBir => 'Business registration or permit';

  @override
  String get roleApplyDocSelfie => 'Verification selfie';

  @override
  String get roleApplyDocClearance => 'Police or background clearance';

  @override
  String get roleResubmitHeading => 'Fix your application';

  @override
  String roleResubmitTitle(String role) {
    return 'Fix your $role application';
  }

  @override
  String get roleResubmitIntro =>
      'Only the documents below were flagged. Everything else you sent stays as it is.';

  @override
  String get roleResubmitNote => 'Reviewer note';

  @override
  String get roleResubmitSend => 'Send documents';

  @override
  String get roleResubmitSent =>
      'Documents sent. Your application is back in review.';

  @override
  String get roleResubmitNothing => 'Nothing to fix here';

  @override
  String get roleResubmitNothingBody =>
      'This application no longer needs changes, or could not be found.';

  @override
  String get roleResubmitBack => 'Go back';

  @override
  String get roleApplyChoose => 'Choose';

  @override
  String get roleApplyChange => 'Change';

  @override
  String get roleApplyRemoveDoc => 'Remove';

  @override
  String get roleApplyTakePhoto => 'Take a photo';

  @override
  String get roleApplyFromGallery => 'Choose from gallery';

  @override
  String get roleApplyCameraDenied =>
      'Camera access is off. Allow it in Settings, or choose a photo from the gallery.';

  @override
  String get roleApplyCameraUnavailable =>
      'No camera found on this device. Choose a photo from the gallery.';

  @override
  String get roleApplyPhotoFailed => 'Could not get that photo. Try again.';

  @override
  String get roleApplySubmit => 'Send application';

  @override
  String get roleApplySent => 'Application sent. We will let you know.';

  @override
  String get roleApplyFailed => 'Could not send. Try again.';

  @override
  String get roleApplyBio => 'About you and your event experience';

  @override
  String get roleApplyPortfolioFile => 'Portfolio or resume (optional)';

  @override
  String get roleApplyPortfolioFormats => 'PDF, DOC or DOCX, up to 15 MB';

  @override
  String get roleApplyDocUnsupported =>
      'Use a PDF or Word document (.pdf, .doc, .docx).';

  @override
  String get roleApplyDocTooLarge =>
      'That file is over 15 MB. Choose a smaller one.';

  @override
  String get roleApplyDocFailed => 'That file couldn\'t be opened. Try again.';

  @override
  String get roleApplyPortfolioLinksHint =>
      'Full web addresses, separated by commas';

  @override
  String roleApplyPortfolioLinkInvalid(String link) {
    return '\"$link\" isn\'t a full web address. Start it with https://';
  }

  @override
  String roleApplyPortfolioTooMany(int max) {
    return 'Add at most $max links.';
  }

  @override
  String get roleSpecCorporate => 'Corporate';

  @override
  String get roleSpecBirthday => 'Birthday';

  @override
  String get roleSpecWedding => 'Wedding';

  @override
  String get roleSpecSocial => 'Social';

  @override
  String get roleApplyVenueName => 'Business or venue name';

  @override
  String get roleApplyContact => 'Contact number';

  @override
  String get roleApplyAddress => 'Complete address';

  @override
  String get roleApplyDescription => 'About your venues (optional)';

  @override
  String get roleApplyTinRequired => 'Tax ID';

  @override
  String get roleApplyCountryHelp =>
      'Sets the format of your contact number and tax ID.';

  @override
  String get roleApplyTaxId => 'Tax ID';

  @override
  String roleApplyTaxIdNamed(String name) {
    return 'Tax ID ($name)';
  }

  @override
  String roleApplyTaxIdExample(String example) {
    return 'For example $example';
  }

  @override
  String roleApplyTaxIdInvalid(String example) {
    return 'That doesn\'t look like a tax ID from this country. For example $example';
  }

  @override
  String get roleApplyTaxIdInvalidAny => 'Use 4 to 20 letters or digits.';

  @override
  String get roleSpecIndoor => 'Indoor';

  @override
  String get roleSpecOutdoor => 'Outdoor';

  @override
  String get roleSpecHotel => 'Hotel';

  @override
  String get roleSpecBeachResort => 'Beach resort';

  @override
  String get roleSpecGarden => 'Garden';

  @override
  String get roleSpecMix => 'Mixed';

  @override
  String get roleSpecDesign => 'Design';

  @override
  String get roleSpecCatering => 'Catering';

  @override
  String get roleSpecStaff => 'Service staff';

  @override
  String get roleSpecPhotography => 'Photography';

  @override
  String get roleSpecVideography => 'Videography';

  @override
  String get roleSpecDj => 'DJ';

  @override
  String get roleSpecLiveBand => 'Live band';

  @override
  String get roleSpecMc => 'MC';

  @override
  String get roleSpecFurniture => 'Furniture';

  @override
  String get roleSpecSound => 'Sound system';

  @override
  String get roleSpecDecorations => 'Decorations';

  @override
  String get roleSpecOther => 'Other';

  @override
  String get studioCover => 'Cover';

  @override
  String studioPhotoCount(int n, int max) {
    return '$n of $max photos';
  }

  @override
  String get studioStepMedia => 'Photos & video';

  @override
  String get studioStepOffer => 'What you offer';

  @override
  String get studioPhotoRemove => 'Remove photo';

  @override
  String get studioVideoTitle => 'Video';

  @override
  String get studioVideoHint =>
      'Optional. One clip up to 30 seconds, played at the top of your page. The cover stays a photo.';

  @override
  String get studioAddVideo => 'Add a video';

  @override
  String get studioVideoUploading =>
      'Uploading your video. This can take a minute.';

  @override
  String get studioVideoRemove => 'Remove video';

  @override
  String get studioVideoFailed => 'The video didn\'t upload. Try again.';

  @override
  String studioVideoFailedWhy(String why) {
    return 'The video didn\'t upload: $why';
  }

  @override
  String get studioVideoTooLarge =>
      'That video is over 100 MB. Pick a shorter one.';

  @override
  String esGuestsLine(int count) {
    return 'Up to $count guests';
  }

  @override
  String get listingDraftNeedsName =>
      'Add a name and a category to save a draft.';

  @override
  String get listingVideoPlay => 'Play video';

  @override
  String get esCardDetails => 'Details';

  @override
  String get esCardGuests => 'Guests and policy';

  @override
  String get esAddTalent => 'Talent';

  @override
  String get esAddServices => 'Services';

  @override
  String get esAddEquipment => 'Equipment';

  @override
  String get esAddHint => 'Add to your package';

  @override
  String get esYourPrice => 'Price to sell at';

  @override
  String get esPackageItems => 'What is included';

  @override
  String spaceSwitched(String space) {
    return 'Now in the $space space';
  }

  @override
  String get spaceGear => 'Gear';

  @override
  String get spaceGearHint => 'Your gear and the requests for it';

  @override
  String get spaceServices => 'Services';

  @override
  String get spaceServicesHint => 'Your services and the requests for them';

  @override
  String get requestsIntroGear =>
      'People adding your gear to their events. Confirm the ones you can supply.';

  @override
  String get inviteTabBookings => 'Bookings';

  @override
  String get inviteTabInvites => 'Package invites';

  @override
  String inviteTabCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get invitesInPackages => 'Packages you\'re in';

  @override
  String invitePerEvent(String price) {
    return '$price per event';
  }

  @override
  String get inviteReview => 'Review invite';

  @override
  String get invitePageTitle => 'Package request';

  @override
  String get inviteEyebrow => 'Join a package';

  @override
  String inviteHeadline(String host, String item, String package) {
    return '$host wants your $item in $package';
  }

  @override
  String inviteHeadlineNoHost(String item, String package) {
    return 'You\'re invited to add $item to $package';
  }

  @override
  String get invitePackage => 'Package';

  @override
  String get inviteArea => 'Area';

  @override
  String get inviteDate => 'Date';

  @override
  String get inviteDateGuests => 'Guests choose';

  @override
  String get inviteOffered => 'Offered per event';

  @override
  String get inviteTheirNote => 'Their note';

  @override
  String get inviteAcceptHint =>
      'Joining means you\'re booked when a guest books this package on a day you\'re free. Keep your busy days blocked.';

  @override
  String get invitePlanGuests => 'Guests';

  @override
  String invitePlanGuestsUpTo(int count) {
    return 'Up to $count';
  }

  @override
  String get invitePlanNotSet => 'Not set yet';

  @override
  String get invitePlanCancellation => 'Cancellation';

  @override
  String get invitePlanNoPolicy => 'No policy';

  @override
  String get invitePlanAbout => 'About the event';

  @override
  String get invitePlanAlsoIn => 'Also in this package';

  @override
  String get invitePlanOnlyYou => 'Nothing else yet: yours is the first item.';

  @override
  String get invitePlanLoadFailed =>
      'The rest of the plan couldn\'t be loaded.';

  @override
  String get invitePlanAgreed => 'Agreed';

  @override
  String get invitePlanWaiting => 'Waiting';

  @override
  String get invitePlanDeclined => 'Declined';

  @override
  String get invitePlanExpired => 'Expired';

  @override
  String get invitePlanOpen => 'Not chosen yet';

  @override
  String get invitePlanOptional => 'Optional';

  @override
  String get invitePlanKindVenue => 'Venue';

  @override
  String get invitePlanKindGear => 'Gear';

  @override
  String get invitePlanKindService => 'Service';

  @override
  String get inviteDecline => 'Decline';

  @override
  String get inviteJoin => 'Join package';

  @override
  String inviteJoined(String package) {
    return 'You joined $package.';
  }

  @override
  String get inviteDeclined => 'Invite declined.';

  @override
  String get inviteFailed => 'Couldn\'t send your answer. Try again.';

  @override
  String get inviteDeclineTitle => 'Why not join this package?';

  @override
  String get inviteDeclineNoteLabel => 'Note (optional, required for Other)';

  @override
  String get inviteDeclineNoteRequired => 'Add a note for Other.';

  @override
  String get inviteDeclineSeen => 'The Event Foxer sees your reason.';

  @override
  String get inviteDeclineSend => 'Decline request';

  @override
  String get inviteBack => 'Back';

  @override
  String get inviteReasonUnavailable => 'Not available on that day';

  @override
  String get inviteReasonPrice => 'Price too low';

  @override
  String get inviteReasonKind => 'I don\'t do this kind of event';

  @override
  String get inviteReasonFar => 'Too far from where I work';

  @override
  String get inviteReasonCapacity => 'I can\'t take on more packages';

  @override
  String get inviteReasonOther => 'Other';

  @override
  String get requestsEmptyGear =>
      'No requests yet. When someone adds your gear to their event, it shows up here.';

  @override
  String get requestsIntroServices =>
      'People adding your services to their events. Confirm the ones you can do.';

  @override
  String get requestsEmptyServices =>
      'No requests yet. When someone adds your service to their event, it shows up here.';

  @override
  String get providerGear => 'Gear';

  @override
  String get providerServices => 'Services';

  @override
  String get providerSearchHint => 'Search your listings';

  @override
  String get providerEmptyGear => 'You have no gear listed yet.';

  @override
  String get providerEmptyServices => 'You have no services listed yet.';

  @override
  String get providerAdd => 'Add';

  @override
  String get providerListingEdit => 'Edit';

  @override
  String providerSwitchLabel(String name) {
    return '$name is available';
  }

  @override
  String providerPauseTitle(String name) {
    return 'Turn off $name?';
  }

  @override
  String get providerPauseBody =>
      'Event Foxers who use it in a package are told it is no longer available. You can turn it back on any time.';

  @override
  String get providerPauseKeep => 'Keep it on';

  @override
  String get providerPauseConfirm => 'Turn off';

  @override
  String get providerNeedsText =>
      'Event Foxers and Citizens want what you supply. Answer in time or the request expires.';

  @override
  String get providerReviewRequests => 'Review requests';

  @override
  String get providerOpenPackagesRow =>
      'Open packages: apply with a listing you already have';

  @override
  String get studioStepPrice => 'Price';

  @override
  String get providerSwitchFailed =>
      'We couldn\'t change that. Check your connection and try again.';

  @override
  String get listingTitleNewService => 'Add a service';

  @override
  String get listingTitleNewGear => 'Add gear';

  @override
  String get listingTitleEdit => 'Edit listing';

  @override
  String get listingLiveNote =>
      'This listing is live. Your changes show to guests as soon as you save.';

  @override
  String get listingCategory => 'Category';

  @override
  String get listingName => 'Name';

  @override
  String get listingDescription => 'Description';

  @override
  String get listingTravel => 'I will travel to the event';

  @override
  String get listingPriceTitle => 'Price';

  @override
  String listingPrice(String currency) {
    return 'Price ($currency)';
  }

  @override
  String get listingBilling => 'Charged';

  @override
  String get listingQuantity => 'How many do you have?';

  @override
  String get listingQuantityHint => 'We stop bookings when they are all out.';

  @override
  String get listingQuantityLess => 'One fewer';

  @override
  String get listingQuantityMore => 'One more';

  @override
  String get listingCondition => 'Condition';

  @override
  String get listingWhere => 'Where';

  @override
  String get listingWhereGearHint =>
      'Optional for gear. It helps people nearby find it.';

  @override
  String get listingMissingPlace => 'Town and country';

  @override
  String get listingPreview => 'Preview';

  @override
  String get listingPreviewBanner =>
      'Preview, not yet published. This is how guests will see your listing.';

  @override
  String get listingPreviewUntitled => 'Untitled listing';

  @override
  String get listingPreviewAbout => 'About';

  @override
  String get listingPreviewNoDescription => 'No description yet.';

  @override
  String get listingPreviewNoPlace => 'No place yet.';

  @override
  String get listingPreviewTravels => 'Willing to travel to the event';

  @override
  String listingPreviewAvailable(int count) {
    return '$count available';
  }

  @override
  String get listingPreviewPhotos => 'Photos';

  @override
  String get listingPreviewBookOff =>
      'Guests book here once your listing is published.';

  @override
  String get listingCatDesign => 'Design';

  @override
  String get listingCatCatering => 'Catering';

  @override
  String get listingCatStaff => 'Service staff';

  @override
  String get listingCatPhotography => 'Photography';

  @override
  String get listingCatVideography => 'Videography';

  @override
  String get listingCatDj => 'DJ';

  @override
  String get listingCatLiveBand => 'Live band';

  @override
  String get listingCatMc => 'MC';

  @override
  String get listingCatFurniture => 'Furniture';

  @override
  String get listingCatSound => 'Sound system';

  @override
  String get listingCatDecorations => 'Decorations';

  @override
  String get listingCatEquipment => 'Equipment';

  @override
  String get listingCatOther => 'Other';

  @override
  String get listingRateHourly => 'Per hour';

  @override
  String get listingRateDaily => 'Per day';

  @override
  String get listingRateWeekly => 'Per week';

  @override
  String get listingRateMonthly => 'Per month';

  @override
  String get listingRateYearly => 'Per year';

  @override
  String get listingRateOneTime => 'One time';

  @override
  String get listingRateFlat => 'Flat rate';

  @override
  String get listingConditionNew => 'New';

  @override
  String get listingConditionGood => 'Good';

  @override
  String get listingConditionFair => 'Fair';

  @override
  String get listingConditionRefurbished => 'Refurbished';

  @override
  String get providerListingView => 'View public page';

  @override
  String get providerStatLive => 'Listings live';

  @override
  String get providerStatJobs => 'Jobs, next 30 days';

  @override
  String get providerComingUp => 'Confirmed and coming up';

  @override
  String get providerNothingComing => 'Nothing confirmed yet.';

  @override
  String providerRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests need your reply',
      one: '1 request needs your reply',
    );
    return '$_temp0';
  }

  @override
  String get openByIdNotFound => 'That page is not available any more.';

  @override
  String get openByIdToSearch => 'Go to Search';

  @override
  String ticketsOfflineNote(String when) {
    return 'No connection. Showing the tickets saved $when.';
  }

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Got it';

  @override
  String get tourTake => 'Take the tour';

  @override
  String get tourWelcomeTitle => 'Welcome, Foxer';

  @override
  String get tourWelcomeBody =>
      'A quick look at what is in your space. It takes under a minute.';

  @override
  String get tourFirstStepsTitle => 'Getting started';

  @override
  String get tourFirstStepsBody =>
      'Your first steps. Each one ticks itself off, and the list goes away once you have a live listing or a booking.';

  @override
  String get tourVenuesTitle => 'Your venues';

  @override
  String get tourVenuesBody =>
      'Add venues with photos and prices. A venue goes live once it has been reviewed.';

  @override
  String get tourEventsTitle => 'Your events';

  @override
  String get tourEventsBody =>
      'Build an event, then publish it. Open a card to edit it or see where it stands.';

  @override
  String get tourGearTitle => 'Your gear';

  @override
  String get tourGearBody =>
      'List the gear you rent out, with a daily rate and how many you have.';

  @override
  String get tourListingsTitle => 'Your listings';

  @override
  String get tourListingsBody =>
      'List what you offer, with packages and prices.';

  @override
  String get tourCalendarTitle => 'Calendar';

  @override
  String get tourCalendarBody =>
      'Your bookings by date, so you can spot clashes and close the days you are not free.';

  @override
  String get tourEarningsTitle => 'Earnings';

  @override
  String get tourEarningsBody =>
      'What you have been paid and what is on its way. Connect your payout account here.';

  @override
  String get tourMoreTitle => 'More';

  @override
  String get tourMoreBody =>
      'Requests, messages, your team, check in and the rest.';

  @override
  String get tourCheckInTitle => 'Check in';

  @override
  String get tourCheckInBody => 'Scan a guest QR code at the door.';

  @override
  String get tourMessagesTitle => 'Messages';

  @override
  String get tourMessagesBody => 'Talk with your guests and partners.';

  @override
  String tourStepOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get tourCitizenHomeTitle => 'Find what\'s on';

  @override
  String get tourCitizenHomeBody =>
      'Search events, venues and Foxers, and see your next booking.';

  @override
  String get tourCitizenRepublicTitle => 'Join the conversation';

  @override
  String get tourCitizenRepublicBody => 'Read and post what\'s happening.';

  @override
  String get tourCitizenBookingsTitle => 'Your tickets live here';

  @override
  String get tourCitizenBookingsBody =>
      'Tickets, requests and your calendar, with a badge when something needs you.';

  @override
  String get tourCitizenMessagesTitle => 'Talk to Foxers';

  @override
  String get tourCitizenMessagesBody =>
      'Ask a venue or a Foxer a question before you book.';

  @override
  String get tourCitizenPassportTitle => 'Your progress';

  @override
  String get tourCitizenPassportBody =>
      'Your stamps and badges. Attend an event to earn your first stamp.';

  @override
  String get settingsTakeTour => 'Take the app tour again';

  @override
  String get earningsTotal => 'Total earnings';

  @override
  String get earningsChartLater =>
      'Your earnings will chart here after your first payouts';

  @override
  String get overviewMyVenues => 'My venues';

  @override
  String get venueViewAll => 'View all';

  @override
  String firstStepsNext(String step) {
    return 'Next: $step';
  }

  @override
  String earningsPendingAmount(String amount) {
    return '$amount pending';
  }

  @override
  String earningsChange(int percent) {
    return '$percent% vs last month';
  }

  @override
  String earningsLastWeeks(int weeks) {
    return 'Last $weeks weeks';
  }

  @override
  String get eventKpiLive => 'Events live';

  @override
  String get overviewMyEvents => 'My events';

  @override
  String get overviewYourPackages => 'Your packages';

  @override
  String eventNeedsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suppliers need a swap',
      one: '1 supplier needs a swap',
    );
    return '$_temp0';
  }

  @override
  String get eventNeedsFix => 'Fix the package';

  @override
  String get pkgSwap => 'Swap';

  @override
  String pkgLockedSwap(String name) {
    return 'Locked: $name said no. Swap them first.';
  }

  @override
  String pkgLockedWaiting(String name) {
    return 'Locked: waiting for $name to answer.';
  }

  @override
  String get spaceOrganizer => 'Organizer';

  @override
  String get spaceOrganizerHint => 'The venues and events you help run';

  @override
  String get organizerInvitations => 'Invitations';

  @override
  String get organizerRoleOrganizer => 'Organizer';

  @override
  String get organizerRoleHelper => 'Check-in helper';

  @override
  String get organizerNextUp => 'Next up';

  @override
  String get organizerYouOrganize => 'You organize';

  @override
  String get organizerOrganizing => 'Organizing';

  @override
  String get organizerNothingNext => 'Nothing coming up yet.';

  @override
  String get organizerNoTeams =>
      'The teams you join show up here once you accept an invitation.';

  @override
  String get organizerNoInvitations => 'No invitations right now.';

  @override
  String get organizerAnswerFailed =>
      'We couldn\'t send your answer. Try again.';

  @override
  String organizerInvitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String get providerAddGear => 'Add gear';

  @override
  String get providerAddService => 'Add service';

  @override
  String get overviewMyGear => 'My gear';

  @override
  String get overviewMyServices => 'My services';

  @override
  String get tourActionsTitle => 'Your shortcuts';

  @override
  String get tourActionsBody =>
      'Add something new from here. Your calendar is in the bar below.';

  @override
  String get tourNeedsTitle => 'Needs you';

  @override
  String get tourNeedsBody =>
      'Requests and invitations waiting for your answer come first, so nothing is missed.';

  @override
  String get tourEarningsCardTitle => 'Your earnings';

  @override
  String get tourEarningsCardBody =>
      'What you have been paid, how it changed since last month, and the last eight weeks.';

  @override
  String get settingsHowItWorks => 'How Tokens work';

  @override
  String get howItWorksTitle => 'How it works';

  @override
  String get howItWorksIntro =>
      'Tokens are what you earn for using FoxPassport. Here is how they work.';

  @override
  String get howItWorksCoinsTitle => 'Tokens are your wallet';

  @override
  String get howItWorksCoinsBody =>
      'You earn them from the events you attend and the reviews you leave. Spend them on booking discounts: 5 Tokens is ₱1 off. Tokens are never cash, and they never expire.';

  @override
  String get howItWorksEarnTitle => 'How to earn';

  @override
  String get howItWorksEarnBody =>
      'Attend an event and the host checks you in. Leave a review for a booking you attended, and share it as a post.';

  @override
  String get howItWorksSpendTitle => 'How to spend';

  @override
  String get howItWorksSpendBody =>
      'Open Rewards from your Wallet and redeem a voucher. Each reward says what size of booking it works on, and a voucher belongs to your account only.';

  @override
  String get rewardsWalletTitle => 'Wallet';

  @override
  String get rewardsOpenWallet => 'Open your Wallet';

  @override
  String get rewardsCoins => 'Tokens';

  @override
  String get rewardsBalanceLabel => 'Balance';

  @override
  String rewardsPending(String count) {
    return '$count pending';
  }

  @override
  String get rewardsPendingHint =>
      'Pending Tokens can be spent once the booking is safe from a refund.';

  @override
  String get rewardsRedeemRewards => 'Redeem rewards';

  @override
  String get rewardsTopUp => 'Top up Tokens';

  @override
  String get rewardsTopUpShort => 'Top up';

  @override
  String rewardsBalanceSplit(String bought, String earned) {
    return '$bought bought, for voice messages · $earned earned, for rewards';
  }

  @override
  String get rewardsEarnedLabel => 'Earned, for rewards';

  @override
  String rewardsBoughtOn(String date) {
    return 'Bought Tokens · $date';
  }

  @override
  String get rewardsBoughtTopUp => 'Topped up Tokens';

  @override
  String rewardsVoiceMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voice messages',
      one: '1 voice message',
    );
    return '$_temp0';
  }

  @override
  String get rewardsVoiceRequest => 'Voice request';

  @override
  String get rewardsHistory => 'History';

  @override
  String get rewardsEmptyTitle => 'No Tokens yet';

  @override
  String get rewardsEmptyBody =>
      'Attend an event or book one and your Tokens show up here. You can spend them on discounts.';

  @override
  String get rewardsFindEvent => 'Find an event';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardsNextReward => 'Next reward';

  @override
  String rewardsNextTo(String more, String track) {
    return '$more to $track';
  }

  @override
  String get rewardsLeaderboardSub => 'See who leads this month';

  @override
  String rewardsMilestonesSub(int reached, int total) {
    return '$reached of $total reached';
  }

  @override
  String rewardsChallengesSub(int count) {
    return '$count active';
  }

  @override
  String rewardsAchievementsSub(int earned, int locked) {
    return '$earned earned · $locked locked';
  }

  @override
  String get rewardsActiveChallenges => 'Active challenges';

  @override
  String rewardsChallengeTokens(int tokens) {
    return '+$tokens';
  }

  @override
  String rewardsBalanceTokens(String balance) {
    return '$balance Tokens';
  }

  @override
  String get rewardsOpenWalletShort => 'Open wallet';

  @override
  String get rewardsSpendTitle => 'Spend your Tokens';

  @override
  String get rewardsFilterAll => 'All';

  @override
  String get rewardsFilterDiscounts => 'Discounts';

  @override
  String get rewardsFilterPerks => 'Perks';

  @override
  String get rewardsNoneHere => 'No rewards here yet';

  @override
  String get rewardsRedeem => 'Redeem';

  @override
  String rewardsToGo(String count) {
    return '$count Tokens to go';
  }

  @override
  String rewardsOffPhp(String amount) {
    return '₱$amount off';
  }

  @override
  String rewardsOffPercent(String percent) {
    return '$percent% off';
  }

  @override
  String get rewardsRedeemSheetTitle => 'Redeem reward';

  @override
  String get rewardsYourBalance => 'Your balance';

  @override
  String get rewardsThisReward => 'This reward';

  @override
  String get rewardsAfterRedeeming => 'After redeeming';

  @override
  String rewardsRedeemFor(String cost) {
    return 'Redeem for $cost Tokens';
  }

  @override
  String get rewardsCancel => 'Cancel';

  @override
  String get rewardsRedeemFailed => 'We couldn\'t redeem that right now.';

  @override
  String get rewardsVoucherReady => 'Your voucher is ready';

  @override
  String get rewardsVoucherHint =>
      'Use it when you pay for a booking. It belongs to your account only.';

  @override
  String get rewardsVoucherCode => 'Voucher code';

  @override
  String get rewardsCopyCode => 'Copy code';

  @override
  String get rewardsCodeCopied => 'Code copied';

  @override
  String rewardsValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get rewardsDone => 'Done';

  @override
  String get perksMine => 'My perks';

  @override
  String perksMineReady(int count) {
    return 'My perks · $count ready';
  }

  @override
  String get perksOffered => 'Offered perks';

  @override
  String get perksOfferedByVenue => 'Offered by venue';

  @override
  String get perksOfferedByHost => 'Offered by host';

  @override
  String perksLeft(int count) {
    return '$count left';
  }

  @override
  String get perksView => 'View';

  @override
  String get perksEmpty =>
      'No perks yet. Venues and event hosts add them here.';

  @override
  String perksHeldNote(String count) {
    return '$count Tokens held until your first paid booking';
  }

  @override
  String get perkUseItOn => 'Use it on';

  @override
  String get perkChange => 'Change';

  @override
  String get perkHowItWorks => 'How it works';

  @override
  String get perkStep1 => 'Confirm, and your code appears.';

  @override
  String get perkStep2 => 'Show it to staff when you arrive.';

  @override
  String get perkStep3 => 'Staff scan it and the perk is yours.';

  @override
  String get perkRule =>
      'Only works for the booking you pick. If you cancel that booking or it goes unused, your Tokens come back.';

  @override
  String perkYouHave(String count) {
    return 'You have $count';
  }

  @override
  String get perkRedeem => 'Redeem';

  @override
  String get perkPickBooking => 'Pick a booking';

  @override
  String get perkNoBooking =>
      'No booking this perk works for yet. Book it first, then come back to use this perk.';

  @override
  String perkUseTokens(String count) {
    return 'Use $count Tokens?';
  }

  @override
  String perkUseTokensBody(String title) {
    return 'You get a code for $title, for the booking below.';
  }

  @override
  String get perkBookingLabel => 'Booking';

  @override
  String get perkCostLabel => 'Cost';

  @override
  String get perkLeftAfter => 'Left after';

  @override
  String get perkConfirmNote =>
      'If the booking is cancelled or the perk goes unused, your Tokens come back.';

  @override
  String perkConfirmButton(String count) {
    return 'Use $count Tokens';
  }

  @override
  String get perkCancel => 'Cancel';

  @override
  String get perkRedeemFailed => 'We could not redeem that perk. Try again.';

  @override
  String get perkYourPerk => 'Your perk';

  @override
  String get perkReadyToUse => 'Ready to use';

  @override
  String perkNewCodeIn(String time) {
    return 'New code in $time';
  }

  @override
  String get perkCodeChanges =>
      'The code changes every 30 seconds, so a screenshot will not work.';

  @override
  String get perkValidUntil => 'Valid until';

  @override
  String get perkPaid => 'Paid';

  @override
  String perkPaidTokens(String count) {
    return '$count Tokens';
  }

  @override
  String perkShowStaff(String count) {
    return 'Show this to staff when you arrive. If it expires unused, your $count Tokens come back.';
  }

  @override
  String get perkBackToRewards => 'Back to Rewards';

  @override
  String get perkCodeUnavailable => 'This perk can no longer be used.';

  @override
  String get perksSectionReady => 'Ready to use';

  @override
  String get perksSectionUsed => 'Used';

  @override
  String get perksSectionExpired => 'Expired';

  @override
  String perkUsedOn(String date) {
    return 'Used $date';
  }

  @override
  String perkExpiredOn(String date) {
    return 'Expired $date';
  }

  @override
  String perkUseBy(String date) {
    return 'Use by $date';
  }

  @override
  String perkTokensReturned(String count) {
    return '$count Tokens returned to your wallet';
  }

  @override
  String get perkShowCode => 'Show code';

  @override
  String get perkReady => 'Ready';

  @override
  String get perksMineEmpty => 'You have no perks yet.';

  @override
  String get perksYours => 'Your perks';

  @override
  String get perksAdd => 'Add a perk';

  @override
  String get perksOfferedEmpty => 'You are not offering any perks yet.';

  @override
  String perksBought(int count) {
    return '$count bought';
  }

  @override
  String get perksOff => 'Taken down';

  @override
  String get perksTakeDown => 'Take down';

  @override
  String get perksTakeDownTitle => 'Take this perk down?';

  @override
  String get perksTakeDownBody =>
      'No one can buy it any more. Anyone who bought it and has not used it gets their Tokens back.';

  @override
  String get perksTakenDown =>
      'Taken down. Tokens went back to anyone holding it.';

  @override
  String get perksTakeDownFailed => 'We could not take that down. Try again.';

  @override
  String get perkAddTitle => 'Add a perk';

  @override
  String get perkForWhich => 'For which event or venue';

  @override
  String get perkWhatYouGive => 'What you give';

  @override
  String get perkTitleHint => 'Free welcome drink';

  @override
  String get perkDescriptionHint => 'One drink at the bar when you arrive.';

  @override
  String get perkWorthLabel => 'Worth (₱)';

  @override
  String get perkHowManyLabel => 'How many';

  @override
  String get perkCitizensPay => 'Citizens pay';

  @override
  String get perkRateNote =>
      'Set from the peso value, at 5 Tokens = ₱1, so the price is fair at every event.';

  @override
  String get perkHostNote =>
      'You provide this perk, so it costs you and not the platform. If you cancel the event or take the perk down, anyone who bought it gets their Tokens back.';

  @override
  String get perkAddButton => 'Add perk';

  @override
  String get perkAddFailed => 'We could not add that perk. Try again.';

  @override
  String get perkNoTargets =>
      'You have no event packages or venues to add a perk to yet.';

  @override
  String get perkRequired => 'Required';

  @override
  String get perkScanTitle => 'Scan a perk code';

  @override
  String get perkScanIntro =>
      'Point the camera at the customer\'s code, or type it.';

  @override
  String get perkScanCamera => 'Scan with the camera';

  @override
  String get perkScanType => 'or type the code';

  @override
  String get perkCodeHint => 'FP-XXXX-XXXX';

  @override
  String get perkCheck => 'Check';

  @override
  String get perkScanFailed => 'We could not check that code. Try again.';

  @override
  String get perkValidTitle => 'Valid perk';

  @override
  String get perkValidBody => 'Safe to give. Mark it used once you have.';

  @override
  String get perkUsedTitle => 'Already used';

  @override
  String get perkUsedBody => 'Do not give the perk. This code was used before.';

  @override
  String get perkExpiredTitle => 'Expired';

  @override
  String get perkExpiredBody =>
      'Do not give the perk. This code can no longer be used.';

  @override
  String get perkFieldPerk => 'Perk';

  @override
  String get perkFieldGuest => 'Guest';

  @override
  String get perkFieldUsed => 'Used';

  @override
  String get perkFieldAt => 'At';

  @override
  String get perkMarkUsed => 'Mark as used';

  @override
  String get perkMarkUsedNote => 'Once marked, this code cannot be used again.';

  @override
  String get perkMarkedUsed => 'Marked as used';

  @override
  String get perkScanAnother => 'Scan another';

  @override
  String get perkForThisEvent => 'Perks for this event';

  @override
  String get perkForEventEmpty => 'No perks for this event yet.';

  @override
  String get rewardsLifeRelease => 'Tokens released';

  @override
  String get rewardsLifeRedemption => 'Redeemed a reward';

  @override
  String get rewardsLifeReversal => 'Tokens reversed';

  @override
  String get rewardsLifeVoucherReturn => 'Voucher expired, Tokens returned';

  @override
  String get foxerPassportPerks => 'Perks';

  @override
  String get foxerPassportNoPerks => 'No perks yet.';

  @override
  String get foxerPassportNoBadges =>
      'Badges you earn in this role show up here.';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardMostBooked => 'Most booked';

  @override
  String get leaderboardRoleVenue => 'Venues';

  @override
  String get leaderboardRoleEvent => 'Events';

  @override
  String get leaderboardRoleProviders => 'Providers';

  @override
  String get leaderboardAllCities => 'All cities';

  @override
  String get leaderboardCityLabel => 'City';

  @override
  String get leaderboardCityApply => 'Apply';

  @override
  String get leaderboardEmpty =>
      'No completed bookings yet this month. Check back soon.';

  @override
  String get leaderboardYou => 'You';

  @override
  String leaderboardYouName(String name) {
    return 'You · $name';
  }

  @override
  String get leaderboardPillVenue => 'Venue';

  @override
  String get leaderboardPillEvent => 'Event';

  @override
  String get leaderboardPillProviders => 'Provider';

  @override
  String get leaderboardTabTopRated => 'Top rated';

  @override
  String get leaderboardTabRising => 'Rising';

  @override
  String get leaderboardNote =>
      'Top rated ranks by Paws with a fair average, so one 5-star review cannot beat many good ones. A Foxer needs a few completed bookings to appear. Rising shows newer Foxers. There is no Citizens leaderboard.';

  @override
  String get dailyLoginLabel => 'Daily login';

  @override
  String get dailyLoginClaimShort => 'Claim';

  @override
  String dailyLoginReward(int amount) {
    return '+$amount Tokens';
  }

  @override
  String dailyLoginStreak(int count) {
    return '$count-day streak';
  }

  @override
  String dailyLoginClaim(int amount) {
    return 'Claim +$amount Tokens';
  }

  @override
  String get dailyLoginClaimed => 'Claimed today';

  @override
  String dailyLoginComeBack(int amount) {
    return 'Come back tomorrow for +$amount Tokens.';
  }

  @override
  String dailyLoginDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String dailyLoginDayDone(int day) {
    return 'Day $day done';
  }

  @override
  String get dailyLoginClaimedBadge => 'Claimed';

  @override
  String get dailyLoginExplain => 'Log in every day to build your streak.';

  @override
  String dailyLoginDay7(int amount) {
    return 'Day 7 pays +$amount.';
  }

  @override
  String get dailyLoginDone => 'Done';

  @override
  String get dailyLoginNewBalance => 'New balance';

  @override
  String get dailyLoginBalance => 'Balance';

  @override
  String dailyLoginBalanceTokens(String count) {
    return '$count Tokens';
  }

  @override
  String dailyLoginDayLabel(int day, int amount) {
    return 'Day $day, $amount Tokens';
  }

  @override
  String get dailyLoginVerifyEmail =>
      'Verify your email to claim your daily Tokens.';

  @override
  String get dailyLoginCapReached =>
      'You have reached this month\'s limit for daily login Tokens. It starts again next month.';

  @override
  String get dailyLoginNeedsBooking =>
      'Daily login Tokens unlock once you have attended a paid booking this month.';

  @override
  String get dailyLoginFailed =>
      'We couldn\'t claim that right now. Try again.';

  @override
  String get milestonesTitle => 'Milestones';

  @override
  String get milestonesClosest => 'Closest reward';

  @override
  String milestonesTokensReward(int tokens) {
    return '+$tokens Tokens';
  }

  @override
  String milestonesBadgeReward(String name) {
    return '$name badge';
  }

  @override
  String get milestonesFindEvent => 'Find an event to book';

  @override
  String get milestonesTracks => 'Your tracks';

  @override
  String get milestonesTracksNote =>
      'Tiers add up: reaching 10 also pays 1 and 5.';

  @override
  String milestonesTierOfTotal(int tier, int total) {
    return 'Tier $tier / $total';
  }

  @override
  String milestonesToReachTier(String more, int tier) {
    return '$more to reach tier $tier';
  }

  @override
  String milestonesMoreToBadge(String more, String badge) {
    return '$more to $badge';
  }

  @override
  String get milestonesWordBooked => 'booked';

  @override
  String get milestonesWordAttended => 'attended';

  @override
  String get milestonesWordCities => 'cities';

  @override
  String get milestonesWordVenues => 'venues';

  @override
  String get milestonesWordReviews => 'reviews';

  @override
  String get milestonesWordSpent => 'spent';

  @override
  String milestonesMoreCount(String count) {
    return '$count more';
  }

  @override
  String get milestonesAllReached => 'Every tier reached';

  @override
  String get milestonesJourney => 'Your journey';

  @override
  String milestonesJourneyTotal(int tokens) {
    return 'All tiers pay $tokens Tokens';
  }

  @override
  String get milestonesReached => 'Reached';

  @override
  String get milestonesNextUp => 'Next up';

  @override
  String get milestonesLocked => 'Locked';

  @override
  String milestonesTierPosition(int tier, int total) {
    return 'Tier $tier of $total';
  }

  @override
  String get milestonesSwipeHint =>
      'Swipe, or tap a dot, to see other tiers. Reaching a tier also pays the ones below it.';

  @override
  String get milestonesPaidNote =>
      'Cancelled and refunded bookings do not count.';

  @override
  String get milestonesEmpty => 'No milestones yet. Check back soon.';

  @override
  String milestonesTabLabel(String name) {
    return 'Open $name';
  }

  @override
  String milestonesUnitBooked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '$count booking',
    );
    return '$_temp0';
  }

  @override
  String milestonesUnitAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events attended',
      one: '$count event attended',
    );
    return '$_temp0';
  }

  @override
  String milestonesUnitCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cities',
      one: '$count city',
    );
    return '$_temp0';
  }

  @override
  String milestonesUnitVenues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues',
      one: '$count venue',
    );
    return '$_temp0';
  }

  @override
  String milestonesUnitReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '$count review',
    );
    return '$_temp0';
  }

  @override
  String milestonesUnitSpend(String amount) {
    return '₱$amount';
  }

  @override
  String milestonesMoreBooked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more bookings',
      one: '$count more booking',
    );
    return '$_temp0';
  }

  @override
  String milestonesMoreAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more events',
      one: '$count more event',
    );
    return '$_temp0';
  }

  @override
  String milestonesMoreCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more cities',
      one: '$count more city',
    );
    return '$_temp0';
  }

  @override
  String milestonesMoreVenues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more venues',
      one: '$count more venue',
    );
    return '$_temp0';
  }

  @override
  String milestonesMoreReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more reviews',
      one: '$count more review',
    );
    return '$_temp0';
  }

  @override
  String milestonesMoreSpend(String amount) {
    return '₱$amount more';
  }

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get challengesBookingSection => 'Booking challenges';

  @override
  String get challengesPendingNote =>
      'Tokens stay pending until the bookings are attended.';

  @override
  String get challengesPeriodDay => 'Day';

  @override
  String get challengesPeriodWeek => 'Week';

  @override
  String get challengesPeriodMonth => 'Month';

  @override
  String challengesProgress(String period, int count, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'bookings',
      one: 'booking',
    );
    return '$period · $count of $target $_temp0';
  }

  @override
  String get challengesDone => 'Done';

  @override
  String get challengesEmpty => 'No challenges right now. Check back soon.';

  @override
  String challengesOpen(String name) {
    return 'Open $name';
  }

  @override
  String get replacementFind => 'Find a replacement';

  @override
  String replacementPickTitle(String item) {
    return 'Replace $item';
  }

  @override
  String get replacementPickBody =>
      'Listings like it that are free on the event\'s dates. The citizen accepts or declines your choice.';

  @override
  String get replacementNone => 'Nothing like it is free on those dates.';

  @override
  String get replacementPartner => 'Partner';

  @override
  String replacementPriceBeforeFees(String price) {
    return '$price before fees';
  }

  @override
  String replacementConfirmTitle(String item) {
    return 'Propose $item?';
  }

  @override
  String get replacementConfirmBody =>
      'The citizen is told and answers. Nothing changes until they accept.';

  @override
  String get replacementPropose => 'Propose';

  @override
  String get replacementProposed => 'Sent. The citizen will answer.';

  @override
  String get replacementWaiting => 'Replacement sent, waiting for the citizen';

  @override
  String get replacementWithdraw => 'Withdraw';

  @override
  String get replacementWithdrawn => 'Proposal withdrawn.';

  @override
  String get proposalTitle => 'Your host proposes a change';

  @override
  String proposalBody(String old, String replacement) {
    return '$old can\'t be part of your event. Your host proposes $replacement instead.';
  }

  @override
  String proposalPriceUp(String amount) {
    return 'Your total goes up by $amount.';
  }

  @override
  String proposalPriceDown(String amount) {
    return 'Your total goes down by $amount.';
  }

  @override
  String get proposalPriceSame => 'Your total stays the same.';

  @override
  String get proposalAccept => 'Accept';

  @override
  String get proposalDecline => 'Decline';

  @override
  String get proposalAccepted => 'Accepted. The new Supplier will confirm.';

  @override
  String get proposalDeclined => 'Declined. Your host was told.';

  @override
  String bookedReplaceBy(String when) {
    return 'Replace by $when, or the citizen can cancel for a full refund.';
  }

  @override
  String get bookedReplacePast =>
      'Past the deadline. The citizen can cancel for a full refund.';

  @override
  String get replacementNoticeTitle => 'A Supplier can\'t make it';

  @override
  String replacementNoticeBody(String items, String when) {
    return '$items can\'t be part of your event. Your host has until $when to find a replacement. If they don\'t, you can cancel for a full refund.';
  }

  @override
  String get replacementAskHost => 'Ask the host';

  @override
  String get replacementSuppliers => 'Suppliers';

  @override
  String get replacementSupplierAgreed => 'Agreed';

  @override
  String get replacementSupplierWaiting => 'Waiting';

  @override
  String get replacementSupplierOut => 'Can\'t make it';

  @override
  String get replacementNextTitle => 'What happens next';

  @override
  String get replacementNextSteps =>
      '1. Your host picks someone free on your date.\n2. You accept or decline their pick.\n3. The new Supplier confirms, then you\'re set.';

  @override
  String get replacementIfAcceptTitle => 'If you accept';

  @override
  String get replacementIfAcceptBody =>
      'The new Supplier is asked to confirm. Nothing changes until you accept. If you decline, your host can pick someone else before the deadline.';

  @override
  String get replacementNoticeFullRefund =>
      'Your host didn\'t find a replacement in time. You can cancel this booking for a full refund.';

  @override
  String get bookAwaitingTitle => 'Waiting for Suppliers';

  @override
  String bookAwaitingSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Suppliers in this package confirm first',
      one: '1 Supplier in this package confirms first',
    );
    return '$_temp0. Nothing has been charged yet.';
  }

  @override
  String get bookAwaitingNext =>
      'Each has 24 hours to answer, and you\'ll be told. Once they confirm, pay from your booking in Bookings.';

  @override
  String get bookAmountToPay => 'To pay once confirmed';

  @override
  String bookAgreedCount(int agreed, int total) {
    return '$agreed of $total agreed';
  }

  @override
  String get bookSupplierAgreed => 'Agreed';

  @override
  String get bookSupplierDeclined => 'Declined';

  @override
  String get bookSupplierWaiting => 'Waiting';

  @override
  String bookSupplierWaitingLeft(int hours) {
    return 'Waiting · $hours h left';
  }

  @override
  String get bookKindVenue => 'Venue';

  @override
  String get bookKindService => 'Service';

  @override
  String get bookKindGear => 'Gear';

  @override
  String get bookCommission => 'Host commission';

  @override
  String bookCommissionPct(String pct) {
    return 'Host commission ($pct%)';
  }

  @override
  String get bookFoxPassportFee => 'FoxPassport fee';

  @override
  String get bookProcessingFee => 'Processing fee';

  @override
  String bookProcessingFeePct(String pct) {
    return 'Processing fee ($pct%)';
  }

  @override
  String get bookStartTime => 'Start time';

  @override
  String bookRunsHours(int hours, String start, String end) {
    return 'Runs $hours hours: $start to $end.';
  }

  @override
  String ticketAwaitingSuppliers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting for $count Suppliers to confirm',
      one: 'Waiting for 1 Supplier to confirm',
    );
    return '$_temp0. You can pay once they do.';
  }

  @override
  String ticketPayNow(String amount) {
    return 'Pay $amount';
  }

  @override
  String ticketPayBy(String when) {
    return 'Pay by $when';
  }

  @override
  String ticketPayByNote(String when) {
    return 'Pay by $when. If it isn\'t paid by then, the booking is cancelled.';
  }

  @override
  String get ticketPaid => 'Paid. You\'re booked.';

  @override
  String proposalAcceptAndPay(String amount) {
    return 'Accept and pay $amount';
  }

  @override
  String proposalPayDifference(String amount) {
    return 'Pay $amount to confirm';
  }

  @override
  String proposalRefundBack(String amount) {
    return 'Your total goes down by $amount, refunded to your card.';
  }

  @override
  String get accountSetupHeadline => 'Finish setting up your account';

  @override
  String get accountSetupBodyBoth =>
      'Choose a username and a password. You can then also sign in with your email and password.';

  @override
  String get accountSetupBodyUsername => 'Choose a username to continue.';

  @override
  String get accountSetupBodyPassword =>
      'Choose a password, so you can also sign in with your email and password.';

  @override
  String get accountSetupUsernameHelper =>
      '3–30 characters: letters, numbers, dots and underscores';

  @override
  String get accountSetupChecking => 'Checking…';

  @override
  String get accountSetupAvailable => 'Available';

  @override
  String get accountSetupTaken => 'Already taken';

  @override
  String get accountSetupPassword => 'Password';

  @override
  String get accountSetupPasswordHelper =>
      'At least 12 characters with upper and lower case letters, a number and a special character.';

  @override
  String get accountSetupContinue => 'Continue';

  @override
  String get accountSetupDone => 'Your account is all set';

  @override
  String bookingDeclineTitleVenue(String venue) {
    return 'Why can\'t $venue host this?';
  }

  @override
  String get bookingDeclineTitleItem => 'Why can\'t you take this?';

  @override
  String get bookingDeclineReasonLabel => 'Reason';

  @override
  String get bookingReasonAlreadyBooked => 'Already booked that day';

  @override
  String get bookingReasonClosed => 'Closed that day';

  @override
  String get bookingReasonClosedHint => 'Repairs, a holiday, a private use';

  @override
  String get bookingReasonUnavailable => 'Not available that day';

  @override
  String get bookingReasonNotSuitable => 'Doesn\'t suit this event';

  @override
  String get bookingReasonNotSuitableHint => 'Size, hours, noise or setup';

  @override
  String get bookingReasonOther => 'Something else';

  @override
  String bookingDeclineBlockDay(String date) {
    return 'Also block $date on my calendar';
  }

  @override
  String get bookingDeclineKeep => 'Keep it';

  @override
  String get bookingDeclineBlockFailed =>
      'Declined, but the day wasn\'t blocked. Block it from your calendar.';

  @override
  String get bookingDeclineNoteLabel => 'Note (optional)';

  @override
  String get bookingDeclineNoteRequired => 'Tell them why';

  @override
  String get bookingDeclineNoteHint => 'The event host sees this';

  @override
  String get bookedDeclineAlreadyBooked => 'Declined: already booked that day';

  @override
  String get bookedDeclineClosedVenue => 'Declined: closed that day';

  @override
  String get bookedDeclineClosedItem => 'Declined: not available that day';

  @override
  String get bookedDeclineNotSuitable =>
      'Declined: the event doesn\'t suit them';

  @override
  String get bookedDeclineOther => 'Declined: another reason';

  @override
  String bookedDeclineNote(String note) {
    return '“$note”';
  }

  @override
  String pkgAgreedOf(int accepted, int total) {
    return '$accepted of $total Suppliers agreed';
  }

  @override
  String pkgToSwapCount(int count) {
    return '$count to replace';
  }

  @override
  String pkgWaitingCount(int count) {
    return '$count waiting';
  }

  @override
  String get pkgLineNoSuppliers => 'No Suppliers added yet';

  @override
  String get pkgLineReady => 'Every Supplier agreed · ready to send for review';

  @override
  String get pkgLineInReview => 'Sent · the admin is checking it';

  @override
  String pkgLineLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Suppliers agreed · live for guests',
      one: '1 Supplier agreed · live for guests',
      zero: 'Live for guests',
    );
    return '$_temp0';
  }

  @override
  String get pkgLineRejected => 'Not approved · edit it and send it again';

  @override
  String get pkgSeeStatus => 'See status';

  @override
  String get pkgStatusTitle => 'Package status';

  @override
  String get pkgStatusNotFound => 'We could not load this package.';

  @override
  String get pkgStageBuilding => 'Building the team';

  @override
  String get pkgStageReady => 'Ready';

  @override
  String get pkgStageInReview => 'In review';

  @override
  String get pkgStageLive => 'Live';

  @override
  String get pkgStageRejected => 'Not approved';

  @override
  String get pkgStageArchived => 'Archived';

  @override
  String pkgHeadWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting for $count Suppliers',
      one: 'Waiting for 1 Supplier',
    );
    return '$_temp0';
  }

  @override
  String pkgHeadToSwap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Suppliers to replace',
      one: '1 Supplier to replace',
    );
    return '$_temp0';
  }

  @override
  String get pkgHeadEmpty => 'Add your Suppliers';

  @override
  String get pkgBodyBuilding =>
      'It can be sent for review once every required Supplier has accepted.';

  @override
  String get pkgHeadReady => 'Every Supplier agreed';

  @override
  String get pkgBodyReady =>
      'Send it for review. The admin checks it, then it goes live for guests.';

  @override
  String get pkgHeadInReview => 'The admin is checking it';

  @override
  String get pkgBodyInReview =>
      'It goes live for guests as soon as it is approved.';

  @override
  String get pkgHeadLive => 'Guests can book it';

  @override
  String get pkgBodyLive =>
      'If a required Supplier leaves, it goes back to building so you can find someone else.';

  @override
  String get pkgHeadRejected => 'Edit it and send it again';

  @override
  String get pkgBodyRejected =>
      'Open it in the builder to fix it, then send it for review again.';

  @override
  String get pkgHeadArchived => 'Not shown to guests';

  @override
  String get pkgNoLines =>
      'No Suppliers yet. Add a venue, gear or a service in the builder.';

  @override
  String get pkgKindVenue => 'Venue';

  @override
  String get pkgKindGear => 'Gear';

  @override
  String get pkgKindService => 'Service';

  @override
  String get pkgOptionalNote => 'Optional, not needed to publish';

  @override
  String get pkgExpiredNote => 'Didn\'t answer in 3 days';

  @override
  String get pkgNextTitle => 'What happens next';

  @override
  String get pkgStepSuppliers => 'Every required Supplier accepts';

  @override
  String get pkgStepSend => 'You send it for review';

  @override
  String get pkgStepReview => 'The admin approves it';

  @override
  String get pkgStepLive => 'Live for guests';

  @override
  String pkgMessage(String name) {
    return 'Message $name';
  }

  @override
  String get pkgOpenBuilder => 'Open in builder';

  @override
  String get pkgSubmitFailed => 'Couldn\'t send it for review. Try again.';

  @override
  String pkgHomeWaiting(String package, String name) {
    return '$package: waiting for $name';
  }

  @override
  String pkgHomeSwap(String package, String name) {
    return '$package: replace $name';
  }

  @override
  String pkgHomeReady(String package) {
    return '$package is ready to send for review';
  }

  @override
  String pkgHomeMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more packages are waiting',
      one: 'and 1 more package is waiting',
    );
    return '$_temp0';
  }

  @override
  String get guestsTitle => 'Guest list';

  @override
  String get guestsYours => 'Your guests';

  @override
  String guestsOf(int count, int capacity) {
    return '$count of $capacity';
  }

  @override
  String get guestsAdd => 'Add a guest';

  @override
  String get guestsAddAnother => 'Save and add another';

  @override
  String get guestsFirstName => 'First name';

  @override
  String get guestsLastName => 'Last name';

  @override
  String get guestsEmail => 'Email (optional)';

  @override
  String get guestsNameRequired => 'Enter a name';

  @override
  String get guestsEmailInvalid => 'Enter a valid email';

  @override
  String get guestsEmailTaken => 'This email is already on your list';

  @override
  String get guestsAddFailed => 'We couldn\'t add this guest. Try again.';

  @override
  String guestsRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get guestsRemoveFailed => 'We couldn\'t remove this guest. Try again.';

  @override
  String get guestsLoadFailed => 'We couldn\'t load the guest list';

  @override
  String get guestsLocked => 'This guest list is closed and can\'t be changed.';

  @override
  String get guestsClose => 'Close the list';

  @override
  String get guestsCloseHint =>
      'The host sees who is coming once you close it.';

  @override
  String get guestsCloseTitle => 'Close the guest list?';

  @override
  String get guestsCloseBody =>
      'The event\'s host will see the names on it, but not their emails. You can\'t add or remove guests while it is closed. You can reopen it until the event starts.';

  @override
  String get guestsReopen => 'Reopen the list';

  @override
  String get guestsReopenHint =>
      'The host stops seeing the names until you close it again.';

  @override
  String get guestsReopenTitle => 'Reopen the guest list?';

  @override
  String get guestsReopenBody =>
      'You can add and remove guests again. The host won\'t see the names until you close it.';

  @override
  String get guestsLockedByYou =>
      'This guest list is closed. The host can see the names.';

  @override
  String get guestsLockFailed =>
      'We couldn\'t change the guest list. Try again.';

  @override
  String get guestsSaveFirst =>
      'Save all your guests before you close the list.';

  @override
  String get guestsHostTitle => 'Guests';

  @override
  String get guestsHostOpen =>
      'The guest list is still open. You\'ll see the names once it is closed.';

  @override
  String get guestsCheckedIn => 'Checked in';

  @override
  String get guestsComing => 'Coming';

  @override
  String get guestsWaiting => 'Waiting for an answer';

  @override
  String get guestsSaidYes => 'Said yes, not signed up';

  @override
  String get guestsSendAgain => 'Send again';

  @override
  String guestsSendAgainLabel(String name) {
    return 'Send the invitation to $name again';
  }

  @override
  String guestsSentAgain(String name) {
    return 'Invitation sent again to $name';
  }

  @override
  String get guestsSendAgainFailed => 'Couldn\'t send it again. Try again.';

  @override
  String get guestsNotComing => 'Not coming';

  @override
  String guestsFull(int capacity) {
    String _temp0 = intl.Intl.pluralLogic(
      capacity,
      locale: localeName,
      other: '$capacity guests',
      one: '1 guest',
    );
    return 'Your list is full: you booked for $_temp0.';
  }

  @override
  String get guestsEmpty => 'No guests added yet';

  @override
  String get guestsOptional => 'Optional. You can do this later.';

  @override
  String guestsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests added',
      one: '1 guest added',
    );
    return '$_temp0';
  }

  @override
  String guestsOverBooked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Your guest list has $_temp0. Remove some, or book for more guests.';
  }

  @override
  String get guestsSaving => 'Saving your guest list';

  @override
  String guestsNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests aren\'t saved yet',
      one: '1 guest isn\'t saved yet',
    );
    return '$_temp0';
  }

  @override
  String get whoTitle => 'Who can come?';

  @override
  String get whoLabel => 'Who can come';

  @override
  String get whoPrivate => 'Private';

  @override
  String get whoPrivateBody => 'Only the people you add can see it.';

  @override
  String get whoPublic => 'Public';

  @override
  String get whoPublicBody =>
      'Anyone on FoxPassport will be able to find it and join for free.';

  @override
  String whoPublicValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Public, $count open spots',
      one: 'Public, 1 open spot',
    );
    return '$_temp0';
  }

  @override
  String get whoName => 'Event name';

  @override
  String get whoAbout => 'What is it about?';

  @override
  String get whoSpots => 'Open spots';

  @override
  String whoSpotsUpTo(int room) {
    return 'Up to $room';
  }

  @override
  String whoSpotsUpToListed(int room, int listed) {
    String _temp0 = intl.Intl.pluralLogic(
      listed,
      locale: localeName,
      other: 'Up to $room. Your $listed listed guests keep theirs.',
      one: 'Up to $room. Your listed guest keeps a place.',
    );
    return '$_temp0';
  }

  @override
  String get whoFewerSpots => 'Fewer open spots';

  @override
  String get whoMoreSpots => 'More open spots';

  @override
  String whoTooManySpots(int room) {
    String _temp0 = intl.Intl.pluralLogic(
      room,
      locale: localeName,
      other:
          'Only $room places are free. Lower the open spots, or book for more guests.',
      one:
          'Only 1 place is free. Lower the open spots, or book for more guests.',
    );
    return '$_temp0';
  }

  @override
  String get whoNoRoom =>
      'Your guest list takes every place. Remove someone, or book for more guests.';

  @override
  String get whoSaving => 'Saving who can come';

  @override
  String get whoNotSaved =>
      'Your event is still private: we couldn\'t save who can come';

  @override
  String get publicEventsTitle => 'Free events to join';

  @override
  String get publicEventsFree => 'Free';

  @override
  String publicEventsFreeSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
    );
    return 'Free · $_temp0';
  }

  @override
  String get publicEventsFreeFull => 'Free · Full';

  @override
  String get publicEventsEmptyTitle => 'No free events here yet';

  @override
  String get publicEventsEmptyBody =>
      'When someone opens their event to the public, it shows up here.';

  @override
  String get publicEventsLoadError => 'We couldn\'t load free events.';

  @override
  String get publicEventHostedBy => 'Hosted by';

  @override
  String get publicEventAddressAfterJoin => 'Full address after you join';

  @override
  String publicEventSpotsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open spots left',
      one: '1 open spot left',
    );
    return '$_temp0';
  }

  @override
  String publicEventSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
    );
    return '$_temp0';
  }

  @override
  String get publicEventAbout => 'About';

  @override
  String get publicEventJoin => 'Join event';

  @override
  String get publicEventFull => 'Full';

  @override
  String get publicEventFullNotice => 'All open spots are taken.';

  @override
  String get publicEventFullHint => 'A spot opens again if someone can\'t go.';

  @override
  String get publicEventSeeOthers => 'See other events';

  @override
  String get publicEventGoingTitle => 'You\'re going';

  @override
  String get publicEventGoingBody => 'Show this ticket at the door.';

  @override
  String publicEventTicketCode(String code) {
    return 'Ticket code $code';
  }

  @override
  String get publicEventCantGo => 'I can\'t go anymore';

  @override
  String get publicEventLeaveTitle => 'Give up your spot?';

  @override
  String get publicEventLeaveBody =>
      'Your ticket stops working and the spot opens for someone else.';

  @override
  String get publicEventLeaveConfirm => 'Give up my spot';

  @override
  String get publicEventKeep => 'Keep my spot';

  @override
  String get publicEventLeft => 'You gave up your spot.';

  @override
  String get publicEventFailed => 'Something went wrong. Try again.';

  @override
  String get publicEventGone => 'This event isn\'t available any more.';

  @override
  String get peoplePublic => 'Public';

  @override
  String get peoplePrivate => 'Private';

  @override
  String peopleSpotsTaken(int taken, int total) {
    return '$taken of $total open spots taken';
  }

  @override
  String get peopleMakePrivate => 'Make private';

  @override
  String get peopleMakePrivateTitle => 'Make this event private?';

  @override
  String get peopleMakePrivateBody =>
      'It will no longer show in free events, and nobody new can join.';

  @override
  String peopleMakePrivateAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'We\'ll tell the $count people who joined and ask if they still want to come. Their spots are held until they answer.',
      one:
          'We\'ll tell the 1 person who joined and ask if they still want to come. Their spot is held until they answer.',
      zero: 'Nobody has joined yet.',
    );
    return '$_temp0';
  }

  @override
  String get peopleKeepPublic => 'Keep public';

  @override
  String get peopleMadePrivate => 'Your event is private now.';

  @override
  String get peopleChangeFailed => 'Couldn\'t change who can come. Try again.';

  @override
  String peoplePrivateAsked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nobody new can join. We asked the $count who joined.',
      one: 'Nobody new can join. We asked the 1 person who joined.',
    );
    return '$_temp0';
  }

  @override
  String get peopleJoinedTitle => 'People who joined';

  @override
  String get peopleStaying => 'Staying';

  @override
  String get peopleNoAnswer => 'No answer yet';

  @override
  String get peopleJoined => 'Joined';

  @override
  String get publicEventStillGoingTitle => 'Do you still want to come?';

  @override
  String get publicEventStillGoingBody =>
      'This event is now private. Nobody new can join, but you still have a spot. If you don\'t answer, you keep it.';

  @override
  String get publicEventKeepSpot => 'Keep my spot';

  @override
  String get publicEventLeaveEvent => 'Leave event';

  @override
  String get publicEventStaying =>
      'You\'re still going. Your ticket works as before.';

  @override
  String get publicEventNowPrivate =>
      'This event is now private. Your spot is still yours.';

  @override
  String get publicEventHouseRules => 'House rules';

  @override
  String get publicRequestsTitle => 'Requests to go public';

  @override
  String get requestsLoadError => 'We couldn\'t load your requests.';

  @override
  String get publicRequestsEmpty => 'No requests are waiting for you.';

  @override
  String requestsFrom(String name) {
    return 'From $name';
  }

  @override
  String requestsAnswerBy(String when) {
    return 'Answer by $when';
  }

  @override
  String get requestsGone => 'This request was already answered.';

  @override
  String requestsOwnerTitle(String name) {
    return '$name wants to open this event to the public';
  }

  @override
  String requestsFoxerTitle(String name) {
    return '$name wants to open your package event to the public';
  }

  @override
  String requestsOwnerBody(String name) {
    return '$name pays, and it goes public, only after you agree.';
  }

  @override
  String requestsFoxerBody(String name) {
    return '$name pays only after you and the venue owner agree.';
  }

  @override
  String get requestsBookedGuests => 'Booked guests';

  @override
  String get requestsOpenToPublic => 'Open to the public';

  @override
  String requestsSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '1 spot',
    );
    return '$_temp0';
  }

  @override
  String get requestsPriceToJoin => 'Price to join';

  @override
  String get requestsAgree => 'Agree to these terms';

  @override
  String get requestsChangeTerms => 'Change terms';

  @override
  String get requestsDecline => 'Decline';

  @override
  String get requestsDeclineTitle => 'Decline the public event?';

  @override
  String get requestsDeclineReason => 'Reason (optional)';

  @override
  String get requestsDeclineHint =>
      'The host sees this. Their booking stays, as a private event.';

  @override
  String get requestsAgreed => 'You agreed.';

  @override
  String get requestsDeclined => 'You declined.';

  @override
  String get requestsFailed => 'Something went wrong. Try again.';

  @override
  String get requestsYourTerms => 'Your terms';

  @override
  String requestsYourTermsBody(String name) {
    return '$name can accept them before paying.';
  }

  @override
  String get requestsMostSpots => 'Most open spots';

  @override
  String requestsAskedFor(String name, int count) {
    return '$name asked for $count';
  }

  @override
  String get requestsFewerSpots => 'Fewer open spots';

  @override
  String get requestsMoreSpots => 'More open spots';

  @override
  String get requestsRulesHint => 'People who join will see these rules.';

  @override
  String requestsSendTerms(String name) {
    return 'Send to $name';
  }

  @override
  String requestsTermsSent(String name) {
    return 'Sent to $name.';
  }

  @override
  String get agreementSendRequest => 'Send request';

  @override
  String get agreementSendFailed =>
      'We couldn\'t send your request. Try again.';

  @override
  String get agreementLoadError =>
      'We couldn\'t load where your request stands.';

  @override
  String get agreementFailed => 'Something went wrong. Try again.';

  @override
  String get agreementSent => 'Request sent';

  @override
  String get agreementSentBody =>
      'Waiting for the venue to agree to a public event.';

  @override
  String get agreementWaitingAll => 'Waiting for everyone to agree';

  @override
  String get agreementWaitingAllBody =>
      'For a package, the venue and your host must both say yes before you pay.';

  @override
  String get agreementDateHeld => 'Your date is held';

  @override
  String get agreementDateHeldBody => 'Nobody else can book it while you wait.';

  @override
  String get agreementPayAfter => 'Pay only after everyone agrees';

  @override
  String get agreementPayAfterBody =>
      'If they decline or don\'t answer, nothing is charged.';

  @override
  String get agreementBackHome => 'Back to home';

  @override
  String get agreementBookPrivateInstead => 'Book as private instead';

  @override
  String get agreementBookPrivate => 'Book as private';

  @override
  String get agreementOwnerChanged => 'The venue changed the terms';

  @override
  String get agreementFoxerChanged => 'Your host changed the terms';

  @override
  String get agreementChangedBody => 'Accept them, then pay to go public.';

  @override
  String get agreementOpenSpots => 'Open spots';

  @override
  String get agreementHeldNoCharge =>
      'Your date is held while you decide. You haven\'t been charged.';

  @override
  String get agreementAcceptTerms => 'Accept terms';

  @override
  String get agreementAgreed => 'You all agreed';

  @override
  String get agreementAgreedBody =>
      'Pay to confirm your booking. Your event goes public right after.';

  @override
  String get agreementWhatAgreed => 'What you agreed';

  @override
  String get agreementTotal => 'Total';

  @override
  String agreementPayBy(String when) {
    return 'Pay by $when or your booking is cancelled. After you pay, the venue\'s cancellation rules apply.';
  }

  @override
  String get agreementContinuePay => 'Continue to payment';

  @override
  String get agreementPaid => 'You\'re booked.';

  @override
  String get agreementBooked => 'You\'re booked';

  @override
  String get agreementBookedBody =>
      'Your event is public now. Your ticket is in the Bookings tab.';

  @override
  String get agreementWhoCanCome => 'Who can come';

  @override
  String get agreementViewTicket => 'View ticket';

  @override
  String get agreementDeclined => 'Your public event was declined';

  @override
  String get agreementNoAnswer => 'No answer came in time';

  @override
  String get agreementNotCharged => 'You were not charged.';

  @override
  String get agreementStaysPrivate => 'Your booking stays, as a private event.';

  @override
  String get agreementReason => 'Their reason';

  @override
  String get agreementCanBookPrivate =>
      'You can still book it as a private event and add people to your guest list.';

  @override
  String get agreementCanAskAgain =>
      'You can book it as a private event if the date is still free, or ask again.';

  @override
  String get agreementAskAgain => 'Ask again';

  @override
  String get agreementFindVenue => 'Find another venue';

  @override
  String get agreementNone => 'This booking isn\'t waiting on anyone.';

  @override
  String get agreementVenueOwner => 'Venue';

  @override
  String get agreementEventFoxer => 'Your host';

  @override
  String get agreementPartyAgreed => 'Agreed';

  @override
  String get agreementPartyChanged => 'Changed the terms';

  @override
  String get agreementPartyDeclined => 'Declined';

  @override
  String get agreementPartyNoAnswer => 'Didn\'t answer';

  @override
  String get agreementPartyWaiting => 'Waiting';

  @override
  String agreementPartyWaitingUntil(String when) {
    return 'Waiting, until $when';
  }

  @override
  String get publicEventsSearchHint => 'Search free events';

  @override
  String get publicEventsAnyCity => 'Any city';

  @override
  String get publicEventsCityTitle => 'Which city?';

  @override
  String get publicEventsCityHint => 'For example, Davao City';

  @override
  String get publicEventsCityAny => 'Any city';

  @override
  String get publicEventsCityApply => 'Show events';

  @override
  String get publicEventsAnyTime => 'Any time';

  @override
  String get publicEventsThisWeek => 'This week';

  @override
  String get publicEventsThisMonth => 'This month';

  @override
  String get publicEventsNoMatchTitle => 'No free events match';

  @override
  String get publicEventsNoMatchBody =>
      'Try other words, another city or more days.';

  @override
  String get publicEventLinkCopied => 'Event link copied.';

  @override
  String get publicEventShare => 'Share';

  @override
  String get publicEventReport => 'Report this event';

  @override
  String get publicEventReportTitle => 'Report this event';

  @override
  String get reportReasonSpam => 'Spam or a scam';

  @override
  String get reportReasonUnsafe => 'Unsafe or harmful';

  @override
  String get reportReasonMisleading => 'Misleading details';

  @override
  String peopleLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people left',
      one: '1 person left',
    );
    return '$_temp0';
  }

  @override
  String agreementDecideBy(String when) {
    return 'Book it as private or ask again by $when, or the booking is cancelled.';
  }

  @override
  String invitationInvitedBy(String host) {
    return '$host invited you';
  }

  @override
  String get invitationTagGoing => 'Going · FoxPassport';

  @override
  String get invitationTagAdmit => 'Admit one · FoxPassport';

  @override
  String get invitationInvitedYou => 'You\'re invited';

  @override
  String get invitationGoing => 'I\'m going';

  @override
  String get invitationDecline => 'Can\'t make it';

  @override
  String get invitationAddressAfterYes => 'Exact address once you say yes';

  @override
  String get invitationAddressSignIn =>
      'The exact address is private. Sign in with the account that holds this invitation to see it.';

  @override
  String get invitationSignInButton => 'Sign in to see the address';

  @override
  String get invitationAddressLink =>
      'The exact address is private. Link this invitation to your account to see it.';

  @override
  String get invitationLinkBody =>
      'You\'ve already said yes, so there\'s nothing to answer again. Linking makes this invitation yours, with its QR pass.';

  @override
  String get invitationLinkButton => 'Link to my account';

  @override
  String get invitationLinked => 'This invitation is in your account now.';

  @override
  String get invitationLinkRefused =>
      'This invitation can\'t be linked to this account. Check that the account\'s email is verified, or sign in with another one.';

  @override
  String get invitationAskHost => 'Ask the host';

  @override
  String get invitationAskedHost =>
      'We asked the host to approve your account.';

  @override
  String get invitationNeedsApproval =>
      'This invitation was sent to a different email, so the host has to approve your account first.';

  @override
  String get invitationPendingApproval =>
      'We asked the host to approve your account. The rest shows here once they do.';

  @override
  String get invitationApprovalDeclined =>
      'The host didn\'t approve this account. Sign in with the email that was invited, or ask the host for a new invitation.';

  @override
  String get invitationAddressIsPrivate => 'The exact address is private.';

  @override
  String invitationAddressPrivate(String note) {
    return 'The exact address is private. $note';
  }

  @override
  String claimTitle(String guest) {
    return 'Is this $guest?';
  }

  @override
  String claimBody(String who, String guest) {
    return '$who opened this invitation with a different email. If you approve, this account takes $guest\'s place and sees the event\'s address. Not sure? Ask your guest first.';
  }

  @override
  String get claimApprove => 'Approve';

  @override
  String get claimDecline => 'Decline';

  @override
  String claimApproved(String who, String guest) {
    return '$who now has $guest\'s invitation.';
  }

  @override
  String get claimDeclined =>
      'Declined. The invitation is still open for your guest.';

  @override
  String get claimFailed => 'Couldn\'t save that. Try again.';

  @override
  String get invitationLinkFailed =>
      'Couldn\'t link the invitation. Try again.';

  @override
  String get invitationDate => 'Date';

  @override
  String get invitationTime => 'Time';

  @override
  String get invitationWhere => 'Where';

  @override
  String get invitationOpenMaps => 'Open in Maps';

  @override
  String get invitationYoureGoing => 'You\'re going';

  @override
  String invitationYoureGoingBody(String host) {
    return 'We\'ll let $host know you\'re coming.';
  }

  @override
  String invitationNotGoing(String host) {
    return 'We let $host know';
  }

  @override
  String get invitationNotGoingTheHost => 'We let the host know';

  @override
  String get invitationChangedMind => 'Changed your mind?';

  @override
  String get invitationChangeToGoing => 'I\'m going after all';

  @override
  String get invitationChangeToNotGoing => 'I can\'t make it after all';

  @override
  String get invitationStampGoing => 'Going';

  @override
  String get invitationStampNotGoing => 'Not going';

  @override
  String get invitationStampEntry => 'Entry';

  @override
  String get invitationStampDeclined => 'Declined';

  @override
  String get invitationNotFound =>
      'This invitation link doesn\'t work any more. Ask the host to send it again.';

  @override
  String get invitationStarted => 'This event has already started.';

  @override
  String get invitationCancelled => 'This event was cancelled.';

  @override
  String get invitationSendFailed => 'Couldn\'t send your answer. Try again.';

  @override
  String invitationSignUp(String email) {
    return 'Sign up with $email to get your pass';
  }

  @override
  String get invitationSignUpButton => 'Create your free account';

  @override
  String get invitedTitle => 'Invited';

  @override
  String get invitedPastTitle => 'Past invitations';

  @override
  String get invitedUnnamed => 'An event';

  @override
  String get invitedLoadFailed => 'Couldn\'t load your invitations.';

  @override
  String get invitedShowMore => 'Show more';

  @override
  String get invitedAnswer => 'Answer';

  @override
  String get invitedShowQr => 'Show my QR';

  @override
  String get invitedWaiting => 'Waiting for your answer';

  @override
  String get invitedDeclined => 'You can\'t make it';

  @override
  String get invitedCheckedIn => 'Checked in';

  @override
  String get invitedAwaitingHost => 'Waiting for the host';

  @override
  String get invitedAwaitingNote =>
      'The invitation was sent to a different email, so the host has to approve your account.';

  @override
  String get invitedHostDeclined => 'Not approved';

  @override
  String get invitedCancelled => 'Cancelled';

  @override
  String get invitedPastNoAnswer => 'You didn\'t answer';

  @override
  String get invitedPastYes => 'You said yes';

  @override
  String get invitedPastNo => 'You said no';

  @override
  String get guestQrFailed => 'We couldn\'t load your QR.';

  @override
  String get invitationPassReady => 'Your pass is in FoxPassport';

  @override
  String get eventChatTitle => 'Group chat';

  @override
  String get eventChatBody =>
      'Talk with everyone who is going. Guests send voice messages; the event\'s Foxers can also type.';

  @override
  String get eventChatOpen => 'Open group chat';

  @override
  String get eventChatVoiceOnly => 'Voice only';

  @override
  String get eventChatCloses => 'This chat closes when the event ends.';

  @override
  String get eventChatPinned => 'Pinned';

  @override
  String get eventChatPin => 'Pin';

  @override
  String get eventChatUnpin => 'Unpin';

  @override
  String get eventChatAdminsOnlyBar =>
      'Only the event\'s Foxers can send right now.';

  @override
  String get eventChatAdminsOnlyNotSent =>
      'A Foxer turned on \"Only Foxers can send\", so your message wasn\'t sent.';

  @override
  String get eventChatMembers => 'People in this chat';

  @override
  String get eventChatMembersHint => 'Who is going, and the event\'s Foxers';

  @override
  String get eventChatAdminsOnlyTurnOn => 'Only Foxers can send';

  @override
  String get eventChatAdminsOnlyTurnOff => 'Let everyone send';

  @override
  String get eventChatAdminsOnlyHint => 'Guests can still listen and react.';

  @override
  String get eventChatTextFoxers => 'Text the Foxers';

  @override
  String get eventChatTextFoxersHint => 'Only the event\'s Foxers see this.';

  @override
  String get foxerChatsTitle => 'Foxers chats';

  @override
  String get foxerChatsHint => 'Chats for this event\'s Foxers only';

  @override
  String get foxerChatsEmpty =>
      'No Foxers chats yet. Start one for part of the team.';

  @override
  String get foxerChatNew => 'New Foxers chat';

  @override
  String get foxerChatName => 'Chat name';

  @override
  String get foxerChatPeople => 'Who\'s in it';

  @override
  String get foxerChatStart => 'Start chat';

  @override
  String get foxerChatAdd => 'Add Foxers';

  @override
  String get foxerChatAddDone => 'Add';

  @override
  String get foxerChatNoneToAdd =>
      'Every Foxer of this event is already in this chat.';

  @override
  String get foxerChatClosed => 'The event is over. This chat is read-only.';

  @override
  String get groupReadOnlyBar =>
      'Group chats are for Foxers now. You can still read this chat or leave it.';

  @override
  String get groupLeave => 'Leave group';

  @override
  String get groupLeaveConfirm =>
      'Leave this group? You won\'t see its messages again.';

  @override
  String get foxerChatClosedTag => 'Closed';

  @override
  String get foxerChatRoleOwner => 'Started this chat';

  @override
  String get foxerChatRoleAdmin => 'Organizer';

  @override
  String foxerChatRemoveConfirm(String name) {
    return 'Take $name out of this chat?';
  }

  @override
  String get foxerKindOrganizer => 'Organizer';

  @override
  String get foxerKindTeam => 'Organizer team';

  @override
  String get foxerKindVenue => 'Venue';

  @override
  String get foxerKindService => 'Service';

  @override
  String get foxerKindAsset => 'Gear';

  @override
  String get eventChatRoleOwner => 'Host';

  @override
  String get eventChatRoleAdmin => 'Foxer';

  @override
  String get eventChatRemove => 'Take out of chat';

  @override
  String eventChatRemoveConfirm(String name) {
    return 'Take $name out of this chat? They stay on the guest list.';
  }

  @override
  String get eventChatRecord => 'Record a voice message';

  @override
  String get eventChatEmpty =>
      'Everyone going joins here as they accept or join. Send the first voice message.';

  @override
  String get chatEmpty => 'No messages yet.';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get republicSendNoteLeftOut =>
      'Your note wasn\'t sent: chats between citizens are voice only.';

  @override
  String get voicePlay => 'Play voice message';

  @override
  String get voicePause => 'Pause voice message';

  @override
  String get voicePlayFailed => 'Couldn\'t play that voice message.';

  @override
  String get voiceRecord => 'Record a voice message';

  @override
  String get voiceTapToRecord => 'Tap to record';

  @override
  String get voiceRecording => 'Recording';

  @override
  String get voiceSend => 'Send';

  @override
  String get voiceMicDenied =>
      'Allow microphone access to record a voice message.';

  @override
  String get voiceRecordFailed => 'Couldn\'t record that. Try again.';

  @override
  String get voiceSendFailed => 'Couldn\'t send your voice message. Try again.';

  @override
  String voiceLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voice messages left',
      one: '1 voice message left',
    );
    return '$_temp0';
  }

  @override
  String get voiceStoppedByYou => 'You stopped paying for this chat.';

  @override
  String voiceWaitForPayer(String name) {
    return '$name is paying. You can reply after their first message.';
  }

  @override
  String voicePayerStopped(String name) {
    return '$name stopped paying for this chat.';
  }

  @override
  String voicePayerEmpty(String name) {
    return '$name has no messages left.';
  }

  @override
  String voicePayerPaying(String name) {
    return '$name is paying for this chat.';
  }

  @override
  String get voiceStopPaying => 'Stop paying';

  @override
  String get voiceResumePaying => 'Resume paying';

  @override
  String get voiceGetMore => 'Get more';

  @override
  String get voiceGetMessages => 'Get messages';

  @override
  String get voicePayInstead => 'Pay instead';

  @override
  String get voiceActionFailed => 'Something went wrong. Try again.';

  @override
  String get voiceShopTitle => 'Voice messages';

  @override
  String voiceShopBalance(int messages, int tokens) {
    return 'You have $messages voice messages and $tokens Tokens.';
  }

  @override
  String voiceShopPackage(int count) {
    return '$count messages';
  }

  @override
  String voiceShopTokens(int count) {
    return '$count Tokens';
  }

  @override
  String voiceWalletLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count voice messages left',
      one: 'You have 1 voice message left',
    );
    return '$_temp0';
  }

  @override
  String get voiceWalletLow => 'Running low. Get a package to keep talking.';

  @override
  String get voiceWalletEmpty =>
      'You\'re out of voice messages. Get a package to keep talking.';

  @override
  String voiceWalletTokens(int tokens) {
    return 'You have $tokens Tokens.';
  }

  @override
  String voiceWalletPesos(num price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '₱$priceString';
  }

  @override
  String get voiceWalletShow => 'Show packages';

  @override
  String get voiceWalletHide => 'Hide';

  @override
  String get voiceWalletTopUp => 'Or top up Tokens with money';

  @override
  String get voiceWalletPayOpened =>
      'Finish paying on the page that opened. Your balance updates when you come back.';

  @override
  String get voiceWalletPayFailed => 'Couldn\'t start the payment. Try again.';

  @override
  String get voiceWalletNeedTokens =>
      'Not enough Tokens for a package yet. Earn more by completing challenges.';

  @override
  String get voiceShopNotOnSale => 'This isn\'t on sale yet.';

  @override
  String get voiceShopLoadFailed => 'Couldn\'t load the packages.';

  @override
  String voiceShopBought(int count) {
    return '$count voice messages added.';
  }

  @override
  String get voiceShopHistory => 'Your purchases';

  @override
  String get voiceShopTopUp => 'Top up Tokens';

  @override
  String get voiceShopCardNote =>
      'Test build: pay with a Stripe test card. No real money moves.';

  @override
  String get voiceShopPaid =>
      'Payment received. Your balance updates in a moment.';

  @override
  String voiceNoteLabel(String length) {
    return 'Voice note, $length';
  }

  @override
  String voiceSpeed(String speed) {
    return 'Playback speed $speed';
  }

  @override
  String get voiceTranscript => 'Transcript';

  @override
  String get voiceTranscriptPending => 'Transcript not ready yet';

  @override
  String get voiceShowTranscript => 'Show transcript';

  @override
  String voiceQuoted(String text) {
    return '“$text”';
  }

  @override
  String get voiceHoldToRecord => 'Hold to record a voice note';

  @override
  String get voiceHoldHint =>
      'Hold the mic to record. Release to send, slide left to cancel.';

  @override
  String get voicePrivateSubtitle => 'Private voice';

  @override
  String get voiceChatBanner =>
      'Voice only between Citizens. Never send money to someone you met here.';

  @override
  String voiceChatAcceptedYours(String name) {
    return '$name accepted your request';
  }

  @override
  String voiceChatAcceptedMine(String name) {
    return 'You accepted $name’s request';
  }

  @override
  String get voiceChatTapToTalk => 'Tap to talk';

  @override
  String get voiceChatNoText =>
      'Or hold the mic. No text here, notes up to 30 s.';

  @override
  String get voiceHeard => 'Heard';

  @override
  String get commentsRecordVoice => 'Record a voice comment';

  @override
  String get commentsSendVoice => 'Send voice comment';

  @override
  String get commentsDiscardVoiceTitle => 'Discard voice comment?';

  @override
  String get commentsDiscard => 'Discard';

  @override
  String get commentsKeep => 'Keep';

  @override
  String get commentsEmptyVoice => 'Type below, or tap the mic to say it';

  @override
  String get commentsEmptyText => 'Be the first to say something';

  @override
  String voiceRecordingAt(String time) {
    return 'Recording, $time';
  }

  @override
  String get voiceDelete => 'Delete recording';

  @override
  String get voiceSlideToCancel => 'Slide left to cancel';

  @override
  String get commentsPinnedByCreator => 'Pinned by creator';

  @override
  String get commentsLikedByCreator => 'Liked by creator';

  @override
  String commentsFilterAll(int count) {
    return 'All $count';
  }

  @override
  String commentsFilterVoice(int count) {
    return 'Voice $count';
  }

  @override
  String commentsFilterText(int count) {
    return 'Text $count';
  }

  @override
  String get voiceAdultVerified => '18+ verified';

  @override
  String get voiceViewPassport => 'View Passport';

  @override
  String voiceMoreFor(String name) {
    return 'More for $name';
  }

  @override
  String get voiceIntro => 'Voice intro';

  @override
  String voiceBothGoing(String event) {
    return 'You’re both going to $event';
  }

  @override
  String voiceFriendsInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends in common',
      one: '1 friend in common',
    );
    return '$_temp0';
  }

  @override
  String voiceAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String voicePrivateButton(int price) {
    return 'Private voice · $price';
  }

  @override
  String voiceCardFootnote(String name) {
    return '$name allows voice requests from adults with a verified age, and chooses whether to accept.';
  }

  @override
  String get voiceNeedVerifiedMe =>
      'Private voice is for adults with a verified age. Verify your ID in Profile to send a request.';

  @override
  String voiceNeedVerifiedThem(String name) {
    return '$name hasn’t verified their age yet, so they can’t take private voice requests.';
  }

  @override
  String voiceCitizensOnly(String name) {
    return 'Private voice is between Citizens. Message $name in their inbox instead.';
  }

  @override
  String voiceNotTakingRequests(String name) {
    return '$name isn’t taking voice requests from you right now.';
  }

  @override
  String voiceBlockName(String name) {
    return 'Block $name';
  }

  @override
  String voiceReportName(String name) {
    return 'Report $name';
  }

  @override
  String get voiceReport => 'Report';

  @override
  String get messageReport => 'Report';

  @override
  String get messageReportTitle => 'Report this message';

  @override
  String chatMemberMore(String name) {
    return 'More for $name';
  }

  @override
  String get chatBlockedMessage => 'Message from someone you blocked';

  @override
  String get chatBlockedMessageShow => 'Show';

  @override
  String voiceOpenCard(String name) {
    return 'Open $name’s voice card';
  }

  @override
  String voiceAskToTalk(String name) {
    return 'Ask $name to talk';
  }

  @override
  String get voiceRecordHelloIntro =>
      'Record a short hello. They hear it before deciding. Voice only between Citizens.';

  @override
  String voiceHelloClock(String elapsed, String max) {
    return '$elapsed / $max';
  }

  @override
  String get voiceStartRecording => 'Start recording your hello';

  @override
  String get voiceStopRecording => 'Stop recording';

  @override
  String get voicePrivateChat => 'Private voice chat';

  @override
  String voiceTokens(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Tokens',
      one: '1 Token',
    );
    return '$_temp0';
  }

  @override
  String voiceRequestRules(String name, int price) {
    return 'Opens 24 hours of voice notes with $name once they accept. If they decline or don’t answer in 48 hours, your $price Tokens come back.';
  }

  @override
  String get voiceYourBalance => 'Your balance';

  @override
  String voiceBalanceShort(int balance, int short) {
    return '$balance Tokens · need $short more';
  }

  @override
  String get voiceTopUpAndSend => 'Top up and send';

  @override
  String get voiceSendRequest => 'Send request';

  @override
  String get voicePrivateButtonFree => 'Send voice request';

  @override
  String get voiceOpenChat => 'Open chat';

  @override
  String voiceRequestRulesFree(String name) {
    return 'Opens a voice chat with $name once they accept. If they decline or don’t answer in 48 hours, the request closes. It’s free for now.';
  }

  @override
  String get voiceStillShort =>
      'Your balance is still short. Try another pack.';

  @override
  String voiceDailyLimit(int count) {
    return 'You’ve sent $count voice requests today. Try again tomorrow.';
  }

  @override
  String get voiceSamplePrices => 'Sample prices';

  @override
  String get voiceBalance => 'Bought Tokens, for voice messages';

  @override
  String voiceNeed(int count) {
    return 'Need $count';
  }

  @override
  String get voiceNoPacks => 'Token packs aren’t on sale yet.';

  @override
  String voiceSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String voicePayWithCard(String amount) {
    return 'Pay $amount with card';
  }

  @override
  String get voiceTopUpNote => 'Paid with your card through Stripe.';

  @override
  String get voiceTopUpOnWeb =>
      'Token packs are sold on the FoxPassport website for now.';

  @override
  String get voiceRequestSent => 'Request sent';

  @override
  String voiceRequestSentBody(String name, String length) {
    return '$name will hear your $length hello. You’ll get a notification when they answer.';
  }

  @override
  String voiceTokensOnHold(int count) {
    return '$count Tokens on hold';
  }

  @override
  String get voiceOnHoldBody =>
      'Charged only if they accept. Back in 48 hours if not.';

  @override
  String get voiceOnly => 'Voice only';

  @override
  String get voiceOnlyBody =>
      'Text is off between Citizens. Keep it friendly: notes can be reported.';

  @override
  String get voiceSeeInMessages => 'See it in Messages';

  @override
  String get voiceBackToVideo => 'Back to the video';

  @override
  String get voiceSheetHeadline => 'Say hi in your own voice';

  @override
  String voiceSheetIntro(String name) {
    return 'Up to 30 seconds. $name hears it first, then decides. Text is off between Citizens.';
  }

  @override
  String get voiceHintWhere => 'Where you saw them';

  @override
  String get voiceHintEvent => 'The event you share';

  @override
  String get voiceHintWhy => 'Why you\'d like to talk';

  @override
  String get voiceOrHold => 'or hold, and let go to stop';

  @override
  String get voiceFreeForNow => 'Free for now';

  @override
  String voiceAlsoGoing(String event) {
    return 'Also going to $event';
  }

  @override
  String voiceReviewNote(String name) {
    return 'Listen before you send. A transcript is made after sending. If $name doesn\'t answer in 48 hours, the request closes.';
  }

  @override
  String get voiceRedo => 'Redo';

  @override
  String get voiceDone => 'Done';

  @override
  String get voiceCloseSheet => 'Close';

  @override
  String get voiceDiscardHelloTitle => 'Discard your hello?';

  @override
  String get voiceRequestTitle => 'Voice request';

  @override
  String get voiceRequestSettings => 'Who can send you voice requests';

  @override
  String get voiceRequestSettingsTitle => 'Who can send you voice requests';

  @override
  String get voiceRequestNote =>
      'Nothing is charged to you. They pay only if you accept.';

  @override
  String voiceStamps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stamps',
      one: '1 stamp',
    );
    return '$_temp0';
  }

  @override
  String get voiceFoundYouIn => 'Found you in the comments on ';

  @override
  String voiceHelloFrom(String name) {
    return '$name’s hello';
  }

  @override
  String get voiceDecline => 'Decline';

  @override
  String get voiceAccept => 'Accept';

  @override
  String get voiceDeclined => 'Declined. Their Tokens go back to them.';

  @override
  String get voiceAudienceEveryone => 'Everyone';

  @override
  String get voiceAudienceFollowing => 'People you follow';

  @override
  String get voiceAudienceNobody => 'No one';

  @override
  String get voiceAudienceNote =>
      'Only adults with a verified age can send voice requests.';

  @override
  String get voiceRequestsSection => 'Voice requests';

  @override
  String get voiceSentRequestsSection => 'Sent requests';

  @override
  String voiceSentTo(String name) {
    return 'To $name';
  }

  @override
  String voiceSentWaiting(String time) {
    return 'Waiting · closes in $time';
  }

  @override
  String get voiceSentDeclined => 'Declined';

  @override
  String get voiceSentNoAnswer => 'No answer';

  @override
  String voiceRequestFrom(String name) {
    return '$name wants to talk';
  }

  @override
  String voiceRequestTileSub(Object length) {
    return 'Voice request · $length hello';
  }

  @override
  String get launchSemantics => 'FoxPassport is loading';

  @override
  String get launchStillLoading => 'Still getting things ready';

  @override
  String get launchOfflineTitle => 'Can\'t reach FoxPassport';

  @override
  String get launchOfflineBody => 'Check your connection, then try again.';

  @override
  String get launchTryAgain => 'Try again';

  @override
  String get bookingsTonight => 'Tonight';

  @override
  String get bookingsToday => 'Today';

  @override
  String get bookingsTomorrow => 'Tomorrow';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String nextUpComing(int coming, int total) {
    return '$coming of $total coming';
  }

  @override
  String get nextUpGuests => 'Guests';

  @override
  String get nextUpPerks => 'Perks';

  @override
  String nextUpPerksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count for this event',
      one: '1 for this event',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get historyAttended => 'Attended';

  @override
  String get historyRate => 'Rate the night';

  @override
  String get historyView => 'View booking';

  @override
  String passBookingCode(String code) {
    return 'Booking $code';
  }

  @override
  String passAdmits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Admits $count',
      one: 'Admits 1',
    );
    return '$_temp0';
  }

  @override
  String get passShowHint => 'Show this at the door.';

  @override
  String get passShowHintGroup => 'Show this at the door for your whole group.';

  @override
  String get passOpen => 'Open pass';

  @override
  String get getDirections => 'Get directions';

  @override
  String get groupYou => 'You';

  @override
  String get groupBookedByYou => 'Booked by you';

  @override
  String get groupInvite => 'Invite a friend';

  @override
  String get groupChat => 'Group chat';

  @override
  String get groupComing => 'Coming';

  @override
  String get groupInvited => 'Invited';

  @override
  String get groupNotComing => 'Can\'t come';

  @override
  String perksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perks',
      one: '1 perk',
    );
    return '$_temp0';
  }

  @override
  String perkTokens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tokens',
      one: '1 Token',
    );
    return '$_temp0';
  }

  @override
  String get manageContactHost => 'Contact the host';

  @override
  String get areaSearchHint => 'Search a place, mall or barangay';

  @override
  String get areaSearchNotFound =>
      'We couldn\'t find that place. Try another name.';

  @override
  String get areaPinSearchHint => 'Search a place';

  @override
  String get areaAddPlace => 'Add place';

  @override
  String get areaAddPlaceHint => 'Gym, school…';

  @override
  String get areaUsedToday => 'Today';

  @override
  String get areaUsedYesterday => 'Yesterday';

  @override
  String areaUsedDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get areaUsedLastWeek => 'Last week';

  @override
  String areaUsedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String areaUsedMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get areaSaveAs => 'Save as (optional)';

  @override
  String get areaSaveHome => 'Home';

  @override
  String get areaSaveWork => 'Work';

  @override
  String get areaSaveOther => 'Other';

  @override
  String get areaSaveFailed =>
      'We couldn\'t save this place, but your area is set.';

  @override
  String get locationOpenMap => 'Open the map';

  @override
  String get locationCloseMap => 'Close the map';

  @override
  String get ticketPersonalQrTitle => 'Your personal QR';

  @override
  String get ticketPersonalQrNote =>
      'This is the QR on your profile, not one made for this event. The same code checks you in at every event.';

  @override
  String get payAgreePrefix => 'I agree to the';

  @override
  String get payAgreeTerms => 'Terms of Service';

  @override
  String get payAgreeAnd => 'and the';

  @override
  String get payAgreeCancellation => 'cancellation policy';

  @override
  String get payConfirmTitle => 'Confirm your payment';

  @override
  String payConfirmBody(String amount) {
    return 'Your card will be charged $amount now. Cancelling later follows the cancellation policy.';
  }

  @override
  String get payConfirmNotYet => 'Not yet';

  @override
  String get paySuccessTitle => 'Payment successful';

  @override
  String paySuccessBody(String amount, String venue) {
    return '$amount paid for $venue. Your booking is confirmed.';
  }

  @override
  String get paySuccessDone => 'See my booking';

  @override
  String get voiceSent => 'Sent';

  @override
  String get searchProviders => 'Providers';

  @override
  String searchCountEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String searchCountVenues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues',
      one: '1 venue',
    );
    return '$_temp0';
  }

  @override
  String searchCountFoxers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Foxers',
      one: '1 Foxer',
    );
    return '$_temp0';
  }

  @override
  String searchCountProviders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Providers',
      one: '1 Provider',
    );
    return '$_temp0';
  }

  @override
  String get homeShortcutMore => 'More';

  @override
  String get homeCategoryAll => 'All';

  @override
  String get homeCategoryEvents => 'Events';

  @override
  String get homeCategoryPhotoVideo => 'Photo & video';

  @override
  String get homeCategorySound => 'Sound';

  @override
  String get homeCategoryLights => 'Lights';

  @override
  String get homeCategoryHostDj => 'Host & DJ';

  @override
  String get homeCategoryDecor => 'Decor';

  @override
  String get homeMoreTitle => 'More categories';

  @override
  String get homeMoreHint => 'Pick one to see its Foxers on Home.';

  @override
  String get homeMoreGroupFood => 'Food';

  @override
  String get homeMoreGroupLook => 'Look';

  @override
  String get homeMoreGroupStage => 'Stage & gear';

  @override
  String get homeMoreGroupTalent => 'Talent';

  @override
  String get homeMoreGroupCoverage => 'Coverage';

  @override
  String get homeMoreGroupTeam => 'Event team';

  @override
  String get homeMoreGroupOther => 'Other';

  @override
  String get homeGridPhotos => 'Photos';

  @override
  String get homeMapYou => 'You are here';

  @override
  String get homeSearchClear => 'Clear search';

  @override
  String homeGridEmptySearch(String words) {
    return 'No reels match “$words”.';
  }

  @override
  String homeMapFoxers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Foxers near you',
      one: '1 Foxer near you',
      zero: 'No Foxers here yet',
    );
    return '$_temp0';
  }

  @override
  String homeMapNearYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count near you',
      zero: 'Nothing near you yet',
    );
    return '$_temp0';
  }

  @override
  String homeMapInArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in this area',
      zero: 'Nothing in this area yet',
    );
    return '$_temp0';
  }

  @override
  String homeMapFoxersInArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Foxers in this area',
      one: '1 Foxer in this area',
      zero: 'No Foxers in this area yet',
    );
    return '$_temp0';
  }

  @override
  String get homeMapCategory => 'Choose a category';

  @override
  String get homeMapCategoriesTitle => 'Categories';

  @override
  String get homeMapCategoriesTop => 'Most booked';

  @override
  String homeMapCluster(int count) {
    return '$count places here. Tap to zoom in.';
  }

  @override
  String get homeMapSearchArea => 'Search this area';

  @override
  String homeMapAway(String distance) {
    return '$distance away';
  }

  @override
  String homeMapMeters(int meters) {
    return '$meters m';
  }

  @override
  String homeMapKilometers(String km) {
    return '$km km';
  }

  @override
  String homeMapPinGroup(String title, int count) {
    return '$title and $count more here';
  }

  @override
  String get homeMapHasVideo => 'Has a video';

  @override
  String get homeMapLocationOff => 'Turn on location to see Foxers near you';

  @override
  String get homeMapLocationSettings => 'Settings';

  @override
  String get homeMapLocationDismiss => 'Not now';

  @override
  String get allCategoriesProviders => 'Providers';

  @override
  String conflictNote(int count, String names, String more) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things',
      one: 'something',
    );
    return 'You already have $_temp0 on these days: $names$more. This won\'t stop the booking, it\'s just a heads-up.';
  }

  @override
  String get conflictAndMore => ', and more';

  @override
  String get conflictVenue => 'Venue';

  @override
  String get conflictEvent => 'Event';

  @override
  String get conflictGear => 'Provider';

  @override
  String get conflictService => 'Provider';

  @override
  String get cardSheetTitle => 'Pay by card';

  @override
  String get cardSheetPay => 'Pay';

  @override
  String cardSheetPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get cardSheetFailed =>
      'The payment did not go through. Check the card and try again.';

  @override
  String get cardSaveForNextTime => 'Save this card for next time';

  @override
  String cardSavedLabel(String brand, String last4) {
    return '$brand •••• $last4';
  }

  @override
  String cardExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get cardExpired => 'Expired';

  @override
  String get cardUseAnother => 'Use another card';

  @override
  String get savedCardsTitle => 'Saved cards';

  @override
  String get savedCardsNote =>
      'Pick one when you pay, instead of typing it in. Stripe keeps the card; we only see its last 4 digits.';

  @override
  String get savedCardsRemove => 'Remove';

  @override
  String savedCardsRemoveTitle(String card) {
    return 'Remove $card?';
  }

  @override
  String get savedCardsRemoveBody =>
      'You\'ll type it in again the next time you pay with it.';

  @override
  String get savedCardsKeep => 'Keep';

  @override
  String get savedCardsRemoved => 'Card removed';

  @override
  String get savedCardsRemoveFailed => 'Couldn\'t remove the card. Try again.';

  @override
  String get apiActionFailed => 'That didn\'t go through. Try again.';

  @override
  String get itemPassTitle => 'Your booking';

  @override
  String get itemPassNotFound => 'We couldn\'t find this booking.';

  @override
  String itemPassProvider(String name) {
    return 'By $name';
  }

  @override
  String get itemPassProviderUnnamed => 'See the Provider';

  @override
  String itemPassDeliverTo(String place) {
    return 'Delivered to $place';
  }

  @override
  String itemPassPickUpIn(String place) {
    return 'Pick up in $place';
  }

  @override
  String itemPassServiceAt(String place) {
    return 'At $place';
  }

  @override
  String itemPassNote(String note) {
    return 'Note: $note';
  }

  @override
  String itemPassMessage(String name) {
    return 'Message $name';
  }

  @override
  String get itemPassMessageProvider => 'Message the Provider';

  @override
  String get itemPassMessageCitizen => 'Message them';

  @override
  String itemPassBookedBy(String name) {
    return 'Booked by $name';
  }

  @override
  String itemPassReported(String reason) {
    return 'Problem reported: $reason';
  }

  @override
  String itemPassSupplierCancelled(String reason) {
    return 'Cancelled by the Provider: $reason';
  }

  @override
  String get itemPassGearArrived => 'It arrived';

  @override
  String get itemPassServiceDone => 'It was done';

  @override
  String get itemPassRate => 'Rate it';

  @override
  String get itemPassReviewed => 'Reviewed';

  @override
  String get itemPassArrivedDone => 'Thanks, it\'s marked as received.';

  @override
  String get itemPassReport => 'Report a problem';

  @override
  String get itemPassReportTitle => 'What went wrong?';

  @override
  String get itemPassReportDone =>
      'Reported. We\'ll look into it and get back to you.';

  @override
  String get bookingProblemTitle => 'Problem with this booking?';

  @override
  String get bookingProblemLoadFailed => 'We couldn\'t check your reports.';

  @override
  String get bookingProblemPrompt =>
      'Tell us as soon as you can. Our team reviews it before the Foxers are paid.';

  @override
  String get bookingProblemReport => 'Report a problem';

  @override
  String get bookingProblemDetailsLabel => 'What went wrong?';

  @override
  String get bookingProblemVisibilityHint =>
      'The Foxers on this booking can read what you write.';

  @override
  String get bookingProblemSendFailed =>
      'We couldn\'t send your report. Please try again.';

  @override
  String get bookingProblemSending => 'Sending…';

  @override
  String get bookingProblemSend => 'Send report';

  @override
  String get bookingProblemNotNow => 'Not now';

  @override
  String get bookingProblemOpen => 'Being reviewed';

  @override
  String get bookingProblemUpheld => 'Decided in your favor';

  @override
  String get bookingProblemDismissed => 'Closed';

  @override
  String bookingProblemReportedOn(String date) {
    return 'Reported $date';
  }

  @override
  String get bookingProblemUnderReview =>
      'Our team is reviewing it. The Foxers aren\'t paid for this booking until it\'s decided.';

  @override
  String bookingProblemAnswer(String answer) {
    return 'Our team\'s answer: $answer';
  }

  @override
  String get itemPassCancel => 'I can\'t deliver this';

  @override
  String get itemPassCancelTitle => 'Cancel this booking?';

  @override
  String get itemPassCancelBody =>
      'The citizen gets all their money back. Tell them why.';

  @override
  String get itemPassCancelDone => 'Cancelled. The citizen gets a full refund.';

  @override
  String get itemCitizenCancelButton => 'Cancel booking';

  @override
  String get itemCitizenCancelTitle => 'Cancel this booking?';

  @override
  String get itemCitizenCancelIntro =>
      'Please review the cancellation terms before continuing.';

  @override
  String get itemCitizenCancelPolicyHeading => 'Cancellation terms';

  @override
  String itemCitizenCancelPolicyRule(num hours, num percent) {
    return '$hours or more hours before the booking starts: $percent% refund.';
  }

  @override
  String get itemCitizenCancelNoMatchingRule =>
      'If none of these time windows applies, no refund applies.';

  @override
  String get itemCitizenCancelNoPolicySnapshot =>
      'No cancellation policy was set when you booked. A full refund applies if you cancel before the booking starts; after it starts, no refund applies.';

  @override
  String get itemCitizenCancelLegacyPolicy =>
      'This booking predates saved cancellation terms. The current listing policy applies.';

  @override
  String get itemCitizenCancelLegacyNoPolicy =>
      'This booking predates saved cancellation terms, and no policy is listed now. A full refund applies before the booking starts; after it starts, no refund applies.';

  @override
  String get itemCitizenCancelKeep => 'Keep booking';

  @override
  String get itemCitizenCancelConfirm => 'Cancel booking';

  @override
  String itemCitizenCancelRefundSucceeded(String amount) {
    return 'Booking cancelled. A refund of $amount was issued.';
  }

  @override
  String get itemCitizenCancelRefundPending =>
      'Booking cancelled. Your refund is still being processed.';

  @override
  String get itemCitizenCancelRefundFailed =>
      'Booking cancelled, but the refund didn\'t go through. Our team will follow it up.';

  @override
  String get itemCitizenCancelRefundNone =>
      'Booking cancelled. No refund applies under the cancellation policy.';

  @override
  String get itemCitizenCancelRefundUnknown =>
      'Booking cancelled. If a refund applies, it will show on this booking.';

  @override
  String get itemCitizenCancelNotCompleted =>
      'The booking could not be confirmed as cancelled. Refresh the booking and try again.';

  @override
  String itemPassRefundFailed(String amount) {
    return 'Your refund of $amount didn\'t go through. Our team will follow it up.';
  }

  @override
  String itemPassRefundPending(String amount) {
    return 'Your refund of $amount is being processed.';
  }

  @override
  String itemPassRefundDone(String amount) {
    return 'Refunded: $amount.';
  }

  @override
  String get itemPassRefundNone =>
      'No refund applied under the cancellation policy.';

  @override
  String get itemPassDeclineTitle => 'Why are you saying no?';

  @override
  String get itemPassChangeApproved => 'Change approved.';

  @override
  String get itemPassChangeDeclined => 'Change declined.';

  @override
  String get itemPassDifferencePaid => 'Paid. The change is on your booking.';

  @override
  String get itemPassReasonHint => 'Tell them why';

  @override
  String get itemPassReasonBack => 'Back';

  @override
  String get itemPassReasonSend => 'Send';

  @override
  String get itemStatusPending => 'Waiting for payment';

  @override
  String get itemStatusConfirmed => 'Confirmed';

  @override
  String get itemStatusActive => 'Under way';

  @override
  String get itemStatusCompleted => 'Done';

  @override
  String get itemStatusCancelled => 'Cancelled';

  @override
  String get itemStatusDisputed => 'Problem reported';

  @override
  String get itemChangeTitle => 'Change request';

  @override
  String get itemChangePending => 'Waiting for the Provider\'s answer';

  @override
  String get itemChangeAwaitsPayment =>
      'Approved. Pay the difference to make the change.';

  @override
  String get itemChangeApproved => 'Approved';

  @override
  String get itemChangeDeclined => 'Declined';

  @override
  String get itemChangeClosed => 'Ended. The booking stays as it was.';

  @override
  String itemChangeDates(String from, String to) {
    return 'New dates: $from – $to';
  }

  @override
  String itemChangeTotal(String from, String to) {
    return 'Total: $from → $to';
  }

  @override
  String itemChangeDeclineReason(String reason) {
    return 'Why: $reason';
  }

  @override
  String get itemChangeWaitsForYou => 'Waiting for your answer';

  @override
  String get itemChangeAwaitsCitizen =>
      'Approved. The booking changes once the citizen pays the difference.';

  @override
  String itemChangePayBy(String when) {
    return 'Pay by $when, or the change ends.';
  }

  @override
  String itemChangeDate(String date) {
    return 'New date: $date';
  }

  @override
  String itemChangeLastDay(String date) {
    return 'New last day: $date';
  }

  @override
  String itemChangeQuantity(int count) {
    return 'New quantity: $count';
  }

  @override
  String itemChangeGuests(int count) {
    return 'New number of guests: $count';
  }

  @override
  String get venueChangeTitle => 'Booking change';

  @override
  String get venueChangeNone => 'There is no change to answer on this booking.';

  @override
  String venueChangeBookedNow(String dates) {
    return 'Booked now: $dates';
  }

  @override
  String get itemChangeApprove => 'Approve';

  @override
  String get itemChangeDecline => 'Decline';

  @override
  String itemChangePay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get itemBookingsTitle => 'Provider bookings';

  @override
  String get itemBookingsReceivedTitle => 'Bookings';

  @override
  String get itemBookingsReceivedEmpty =>
      'No one has booked your listings yet.';

  @override
  String get rescheduleTitle => 'Change the date';

  @override
  String get rescheduleBody =>
      'Pick a new start. The event keeps its length and its price, and the citizen accepts or declines.';

  @override
  String get reschedulePick => 'Pick a new date and time';

  @override
  String get rescheduleFree => 'Free';

  @override
  String get rescheduleFreeReconfirm => 'Free, will confirm';

  @override
  String get rescheduleBusy => 'Busy then';

  @override
  String rescheduleSkipped(String names) {
    return 'Already out of the event, so not moved: $names';
  }

  @override
  String get rescheduleNotFree =>
      'Not every Supplier is free then. Pick another time.';

  @override
  String get rescheduleNote => 'Why the new date? (optional)';

  @override
  String get rescheduleSend => 'Propose this date';

  @override
  String get rescheduleSent => 'Sent. The citizen will answer.';

  @override
  String get rescheduleCheckFailed => 'Couldn\'t check that date. Try again.';

  @override
  String get rescheduleSendFailed => 'Couldn\'t propose that date. Try again.';

  @override
  String get proposalNewDateTitle => 'New date proposed';

  @override
  String proposalNewDateBody(String when, String was) {
    return 'The host wants to move your event to $when. It\'s now on $was.';
  }

  @override
  String get proposalNewDateAccepted =>
      'Accepted. Your event moves to the new date.';

  @override
  String get addItemsTitle => 'Add from Providers';

  @override
  String get addItemsBody =>
      'Prices include all fees. Each one is added to your total right away, and comes off if its Supplier says no. You pay once they have all answered.';

  @override
  String addItemsInTotal(String price) {
    return '$price in total';
  }

  @override
  String addItemsBeforeFees(String price) {
    return '$price before fees';
  }

  @override
  String get addItemsPricesFailed =>
      'Couldn\'t load the full prices. Try again.';

  @override
  String get addItemsAdd => 'Add';

  @override
  String get addItemsAdded => 'Added. Waiting for the Supplier to confirm.';

  @override
  String get addItemsFailed => 'Couldn\'t add that. Try again.';

  @override
  String get addItemsEmpty => 'Nothing to add here yet.';

  @override
  String get searchGear => 'Gear';

  @override
  String get searchServices => 'Services';

  @override
  String eventUnavailableItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count package items are no longer available. The price reflects the current items.',
      one:
          '1 package item is no longer available. The price reflects the current items.',
    );
    return '$_temp0';
  }

  @override
  String get allCategoriesPeople => 'People';

  @override
  String get allCategoriesGear => 'Gear';

  @override
  String get supplierWithdrawalReviewTitle =>
      'A Supplier can no longer provide this item';

  @override
  String supplierWithdrawalReviewBody(String itemName) {
    return '$itemName was removed. Review and accept the updated booking price to continue.';
  }

  @override
  String supplierWithdrawalReviewBefore(String amount) {
    return 'Before: $amount';
  }

  @override
  String supplierWithdrawalReviewAfter(String amount) {
    return 'After: $amount';
  }

  @override
  String get supplierWithdrawalReviewManual =>
      'The updated price needs to be checked by the host before you can continue.';

  @override
  String get supplierWithdrawalReviewAccept => 'Accept updated price';

  @override
  String get supplierWithdrawalReviewAccepted =>
      'Updated booking price accepted.';

  @override
  String eventOwnerOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages',
      one: '1 package',
    );
    return 'Event Owner of $_temp0';
  }

  @override
  String venueMayorOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count venues',
      one: '1 venue',
    );
    return 'Mayor of $_temp0';
  }

  @override
  String gearOwnerOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Gear Owner of $_temp0';
  }

  @override
  String servicesOwnerOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '1 service',
    );
    return 'Service Provider of $_temp0';
  }

  @override
  String organizerOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return 'Organizer on $_temp0';
  }

  @override
  String get eventsSubtitle => 'Packages you build and run';

  @override
  String get eventsNewPackage => 'New package';

  @override
  String pkgWithCommission(String line, String pct) {
    return '$line · your commission $pct%';
  }

  @override
  String eventKpiLivePackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Live packages',
      one: 'Live package',
    );
    return '$_temp0';
  }

  @override
  String get eventKpiCommission => 'Commission';

  @override
  String commissionTitle(String pct) {
    return 'Your commission: $pct%';
  }

  @override
  String get commissionNone =>
      'You earn nothing on your events until you set it.';

  @override
  String get commissionBody =>
      'Added to the price customers see. Booked events keep the rate they were booked with.';

  @override
  String get commissionEdit => 'Set your commission';

  @override
  String get commissionInvalid => 'Enter 0 to 100, like 10 or 12.5.';

  @override
  String get commissionSave => 'Save';

  @override
  String get commissionCancel => 'Cancel';

  @override
  String commissionSaved(String pct) {
    return 'Your commission is now $pct%.';
  }

  @override
  String get commissionFailed => 'Couldn\'t save your commission. Try again.';

  @override
  String eventBidsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bids waiting for your answer',
      one: '1 bid waiting for your answer',
    );
    return '$_temp0';
  }

  @override
  String get bidsSubtitle => 'Providers offering to fill your open slots';

  @override
  String get bidsAcceptHint =>
      'Accepting sets the agreed price and asks them to confirm. The others are told it is filled.';

  @override
  String get pkgOpenBadge => 'Open';

  @override
  String get pkgYourCommission => 'Your commission';

  @override
  String pkgCommissionOfPrices(String pct) {
    return '$pct% of supplier prices';
  }

  @override
  String get earningsSubtitleEvent => 'What you earn as the Event Owner';

  @override
  String get earningsPaidOut => 'Paid out so far';

  @override
  String earningsPendingPayouts(String amount) {
    return '$amount is still on its way';
  }

  @override
  String get earningsYourRate => 'Your rate';

  @override
  String get earningsPayouts => 'Payouts';

  @override
  String pkgKindRequired(String kind) {
    return '$kind, required';
  }

  @override
  String pkgKindOptional(String kind) {
    return '$kind, optional';
  }
}
