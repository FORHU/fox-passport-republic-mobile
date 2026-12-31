/// Centralized API paths. Keep every endpoint here — never inline path strings
/// in data sources. Paths are relative to `AppConfig.instance.baseUrl`.
///
/// Parameterised paths are functions so callers can't forget an id segment.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth (Better Auth) ─────────────────────────────────────────────────
  static const String login = '/auth/sign-in/email';
  static const String consentCurrent = '/consent/documents/current';
  static const String consentAcceptances = '/consent/acceptances';
  // Sign-up, email confirmed before the password (api#817): start mails a
  // code, verify-email trades it for a token, complete creates the account.
  static const String signUpStart = '/auth/sign-up/start';
  static const String signUpVerifyEmail = '/auth/sign-up/verify-email';
  static const String signUpComplete = '/auth/sign-up/complete';
  static const String logout = '/auth/sign-out';
  // Email codes: Better Auth's emailOTP plugin.
  static const String verifyEmail = '/auth/email-otp/verify-email';
  static const String resendVerificationOtp =
      '/auth/email-otp/send-verification-otp';
  static const String forgotPassword = '/auth/email-otp/request-password-reset';
  static const String resetPassword = '/auth/email-otp/reset-password';
  // Checks a code without using it up; wrong tries count as on reset.
  static const String checkResetCode = '/auth/email-otp/check-verification-otp';

  // Social sign-in: a provider token minted on-device, verified by Better Auth.
  static const String socialSignIn = '/auth/sign-in/social';

  // ── Profile / users ─────────────────────────────────────────────────────
  static const String me = '/profile';
  static const String profile = '/profile';
  static const String changePassword = '/profile/change-password';

  /// A Google account sets the username and password it lacks (api#419).
  static const String usernameAvailability = '/profile/username-availability';
  static const String credentials = '/profile/credentials';
  static const String users = '/users';

  /// The optional government-ID check (multipart on POST).
  static const String identityVerification = '/identity-verification';
  static const String identityMine = '/identity-verification/me';

  /// The people the signed-in user has blocked.
  static const String blocks = '/blocks';
  static String unblock(String userId) => '/blocks/$userId';
  static const String foxers = '/users/foxers';
  static String foxerById(String id) => '/users/foxers/$id';
  static const String matches = '/matches';
  static const String calendar = '/calendar';
  static const String categories = '/categories';
  static const String providerSpecialties = '/categories/provider-specialties';
  static const String providerSpecialtySuggestions =
      '/categories/provider-specialties/suggestions';
  static const String matchesMine = '/matches/my';

  // Match requests (api#525, api#526): agreed first, paid last.
  static const String matchRequests = '/match-requests';
  static const String matchRequestsMine = '/match-requests/mine';
  static const String matchRequestsInbox = '/match-requests/inbox';
  static String matchRequest(String id) => '/match-requests/$id';
  static String matchRequestMayorResponse(String id) =>
      '/match-requests/$id/mayor-response';
  static String matchRequestFoxerResponse(String id) =>
      '/match-requests/$id/foxer-response';
  static String matchRequestQuote(String id) => '/match-requests/$id/quote';
  static String matchRequestQuoteAccept(String id) =>
      '/match-requests/$id/quote/accept';
  static String matchRequestQuoteDecline(String id) =>
      '/match-requests/$id/quote/decline';
  static String matchRequestCancel(String id) => '/match-requests/$id/cancel';
  static String matchRequestPay(String id) => '/match-requests/$id/pay';

  /// The signed-in person's Places (api#518).
  static const String places = '/places';
  static const String placesMine = '/places/mine';
  static String place(String id) => '/places/${Uri.encodeComponent(id)}';
  static String publicProfile(String idOrUsername) =>
      '/users/profile/$idOrUsername';

  // ── Roles & locations (onboarding) ──────────────────────────────────────
  static const String roleRequestsMine = '/role-requests/my';
  static const String roleRequestsApply = '/role-requests/apply';
  static String roleRequestResubmit(String id) =>
      '/role-requests/$id/resubmit-documents';
  static String roleRequestWithdraw(String id) => '/role-requests/$id/withdraw';
  static const String locationCountries = '/locations/countries';
  static String locationStates(String countryCode) =>
      '/locations/countries/$countryCode/states';
  static String locationBarangays(String countryCode) =>
      '/locations/countries/$countryCode/barangays';
  static String locationCities(String countryCode) =>
      '/locations/countries/$countryCode/cities';
  static String locationTinFormats(String countryCode) =>
      '/locations/countries/$countryCode/tin-formats';

  // ── Browse ──────────────────────────────────────────────────────────────
  static const String events = '/event-templates';
  static const String eventsBrowse = '/event-templates/browse';
  static const String publicEventsBrowse = '/events/browse';
  static String eventPublicVisibility(String id) =>
      '/events/${Uri.encodeComponent(id)}/public-visibility';
  static const String eventRecommendations = '/event-templates/recommendations';
  static String eventBrowseById(String id) => '/event-templates/browse/$id';

  // ── Following people
  static const String follows = '/follows';
  static String followTarget(String id) => '/follows/$id';
  static const String followRequests = '/follows/requests';
  static String followAccept(String id) => '/follows/$id/accept';
  static String followDecline(String id) => '/follows/$id/decline';
  static String followers(String id) => '/follows/$id/followers';
  static String following(String id) => '/follows/$id/following';
  static String followStatus(String id) => '/follows/$id/status';
  static String followCounts(String id) => '/follows/$id/counts';

  // ── Event waitlist (keyed by the event template) ────────────────────────
  static const String waitlist = '/waitlist';
  static const String waitlistMine = '/waitlist/me';
  static String waitlistEntry(String id) => '/waitlist/$id';
  static String eventById(String id) => '/event-templates/$id';

  /// Package invites a Provider received, and their answer (api#447).
  static const String packageInvitesIncoming =
      '/event-templates/matches/incoming';
  static String packageInviteRespond(String id) =>
      '/event-templates/matches/$id/respond';

  /// The whole package behind an invite, for its Supplier (api#600).
  static String packageInvitePreview(String id) =>
      '/event-templates/matches/$id/preview';

  /// Leave a package you joined (api#461).
  static String packageInviteLeave(String id) =>
      '/event-templates/matches/$id/leave';

  /// Open packages and applications (api#460).
  static const String openPackages = '/package-applications/open';
  static String openPackage(String id) => '/package-applications/open/$id';
  static String openPackageApply(String id) =>
      '/package-applications/open/$id/applications';
  static String openPackageWithdraw(String id, String applicationId) =>
      '/package-applications/open/$id/applications/$applicationId';
  static String packageApplications(String templateId) =>
      '/package-applications/packages/$templateId/applications';
  static String packageApplication(String templateId, String id) =>
      '/package-applications/packages/$templateId/applications/$id';
  static const String assets = '/asset';
  static const String services = '/service';
  static String eventSubmit(String id) => '/event-templates/$id/submit';
  static String eventVenues(String id) => '/event-templates/$id/venues';
  static String eventPlace(String id) => '/event-templates/$id/place';
  static String eventVenue(String id, String venueId) =>
      '/event-templates/$id/venues/$venueId';
  static String eventAssets(String id) => '/event-templates/$id/assets';
  static String eventAsset(String id, String assetId) =>
      '/event-templates/$id/assets/$assetId';
  static String eventServices(String id) => '/event-templates/$id/services';
  static String eventService(String id, String serviceId) =>
      '/event-templates/$id/services/$serviceId';
  static const String assetsBrowse = '/asset/browse';
  static const String servicesBrowse = '/service/browse';

  // ── Venues ──────────────────────────────────────────────────────────────
  /// What suppliers are asked to confirm for other people's events.
  static const String providerRequests = '/event-transactions/provider';
  static const String eventsNeedingAttention =
      '/event-transactions/needs-attention';
  static String bookedEvent(String eventId) =>
      '/event-transactions/event/${Uri.encodeComponent(eventId)}';
  static String bookingDecline(String bookingId) =>
      '/bookings/${Uri.encodeComponent(bookingId)}/decline';
  static String requestReview(String id) => '/event-transactions/$id/review';

  /// Replacing a Supplier on a booked event (API ADR 0010): what could take a
  /// line's place, the host's proposal, and the citizen's answer.
  static String eventReplacements(String transactionId) =>
      '/event-transactions/${Uri.encodeComponent(transactionId)}/replacements';
  static String eventReplace(String transactionId) =>
      '/event-transactions/${Uri.encodeComponent(transactionId)}/replace';
  static const String eventEditProposals = '/event-transactions/proposals';

  /// Moving a booked event (ADR 0010 decision 6): what a new start would
  /// mean, then proposing it to the citizen.
  static String eventReschedulePreview(String eventId) =>
      '/event-transactions/event/${Uri.encodeComponent(eventId)}/reschedule-preview';
  static String eventReschedule(String eventId) =>
      '/event-transactions/event/${Uri.encodeComponent(eventId)}/reschedule';
  static String bookingReplacement(String bookingId) =>
      '/event-transactions/booking/${Uri.encodeComponent(bookingId)}/replacement';
  static String eventEditProposalAnswer(String proposalId, String action) =>
      '/event-transactions/proposals/${Uri.encodeComponent(proposalId)}/$action';

  /// What the person has been paid and is owed, newest first.
  static const String venueAffiliationsMine = '/venue-affiliations/mine';

  /// The events (not templates) a person organizes, and the team of one venue
  /// or event: Organizers and Check-in Helpers.
  static const String organizerEvents = '/events';
  static const String organizerSearch = '/appointments/organizers';

  /// A guest's invitation to an event (mobile#569): by the link's token in
  /// the email (no session needed), or by the guest's id from the in-app
  /// notice (the guest signed in).
  static String invitationByToken(String token) =>
      '/invitations/${Uri.encodeComponent(token)}';
  static String invitationByTokenRespond(String token) =>
      '/invitations/${Uri.encodeComponent(token)}/respond';
  static String invitationByGuest(String id) =>
      '/bookings/attendees/${Uri.encodeComponent(id)}/invitation';
  static String invitationByGuestRespond(String id) =>
      '/bookings/attendees/${Uri.encodeComponent(id)}/respond';

  /// The invitations and teams of the signed-in person, and answering one.
  static const String appointmentsMine = '/appointments/mine';
  static String appointmentAnswer(String id, {required bool accept}) =>
      '/appointments/${Uri.encodeComponent(id)}/${accept ? 'accept' : 'decline'}';
  static String venueTeam(String id) =>
      '/venues/${Uri.encodeComponent(id)}/appointments';
  static String eventTeam(String id) =>
      '/events/${Uri.encodeComponent(id)}/appointments';

  // Bids on an event: service and gear applications, answered by the host.
  static const String bidOpenSlots = '/bids/open-slots';
  static const String bidServiceSubmit = '/bids/service';
  static const String bidAssetSubmit = '/bids/asset';
  static String serviceBidsForEvent(String eventId) =>
      '/bids/service/event/${Uri.encodeComponent(eventId)}';
  static String assetBidsForEvent(String eventId) =>
      '/bids/asset/event/${Uri.encodeComponent(eventId)}';
  static String bidAccept(String id, {required bool isService}) =>
      '/bids/${isService ? 'service' : 'asset'}/${Uri.encodeComponent(id)}/accept';
  static String bidReject(String id, {required bool isService}) =>
      '/bids/${isService ? 'service' : 'asset'}/${Uri.encodeComponent(id)}/reject';
  static const String venueAffiliationApply = '/venue-affiliations/apply';
  static const String venueAffiliationInvite = '/venue-affiliations/invite';
  static String venueAffiliationApprove(String id) =>
      '/venue-affiliations/$id/approve';
  static String venueAffiliationReject(String id) =>
      '/venue-affiliations/$id/reject';
  static String venueAffiliationCancel(String id) =>
      '/venue-affiliations/$id/cancel';
  static String venueAffiliation(String id) => '/venue-affiliations/$id';
  static const String payoutsMe = '/payouts/me';
  static const String payoutsUpcoming = '/payouts/me/upcoming';

  /// How far the person's payout account (Stripe) is set up.
  static const String stripeStatus = '/stripe-connect/status';

  /// Stripe's hosted payout setup link; creates the account the first time.
  static const String stripeOnboard = '/stripe-connect/onboard';

  /// The signed-in citizen's own personal code and the link their QR holds.
  static const String personalCodeMe = '/personal-code/me';

  /// Makes a new personal code; the old one stops working at once.
  static const String personalCodeReplace = '/personal-code/me/replace';

  /// Checks a citizen in by their personal code (api#605).
  static const String bookingCheckInPerson = '/bookings/check-in/person';
  static const String venues = '/venues';
  static const String venuesNear = '/venues/near';
  static const String venuesCatalog = '/venues/catalog';

  /// Where a new venue is created. The API keeps creation on its own path,
  /// `POST /venues/create`; `POST /venues` is not a route.
  static const String venueCreate = '/venues/create';

  static String venueById(String id) => '/venues/$id';
  static String venueUnavailableDates(String id) =>
      '/venues/$id/unavailable-dates';

  /// The days the venue's owner has closed. POST `{date}` to close one;
  /// DELETE [venueBlockedDate] (a `YYYY-MM-DD`) to open it again.
  static String venueBlockedDates(String id) => '/venues/$id/blocked-dates';
  static String venueBlockedDate(String id, String date) =>
      '/venues/$id/blocked-dates/$date';

  // ── Bookings ────────────────────────────────────────────────────────────
  static const String bookingDraft = '/bookings/draft';
  static const String bookingFromTemplate = '/bookings/from-template';
  static const String bookingsUpcoming = '/bookings/upcoming';
  static const String bookingsInvited = '/bookings/invited';
  static String bookingSupplierWithdrawalPriceReview(String id) =>
      '/bookings/$id/supplier-withdrawal-price-review';
  static String bookingSupplierWithdrawalPriceReviewAccept(String id) =>
      '/bookings/$id/supplier-withdrawal-price-review/accept';

  /// Gear or a service added to an unpaid booking (`Idempotency-Key` needed).
  static String bookingItems(String bookingId) => '/bookings/$bookingId/items';
  static String bookingItemPrices(String bookingId) =>
      '/bookings/$bookingId/items/prices';

  /// What the signed-in person already has booked between `startDate` and
  /// `endDate`: events, venues, gear and services. A heads-up, never a block.
  static const String bookingScheduleConflicts = '/bookings/schedule-conflicts';
  static const String bookingsAvailability = '/bookings/availability';
  static const String venuePricePreview = '/bookings/venue-price-preview';

  /// A package's price for its dates and left-out items (api#850).
  static const String packagePricePreview = '/bookings/package-price-preview';
  static String bookingsOfUser(String userId) => '/bookings/user/$userId';
  static String bookingById(String id) => '/bookings/$id';
  static String bookingProblems(String id) =>
      '/bookings/${Uri.encodeComponent(id)}/problems';
  static String bookingAttendees(String id) => '/bookings/$id/attendees';
  static String bookingVisibility(String id) => '/bookings/$id/visibility';

  /// Free public events (api#566): the list, one event, and joining it.
  static String bookingChat(String id) => '/bookings/$id/chat';
  static const String publicEvents = '/bookings/public';
  static String publicEvent(String id) =>
      '/bookings/public/${Uri.encodeComponent(id)}';
  static String publicEventJoin(String id) => '${publicEvent(id)}/join';
  static String publicEventAnswer(String id) => '${publicEvent(id)}/answer';

  /// The venue owner's agreement before an event goes public (api#578).
  static const String publicAgreements = '/public-agreements';
  static String publicAgreementAct(String id, String action) =>
      '/public-agreements/${Uri.encodeComponent(id)}/$action';
  static String publicAgreementOfBooking(String bookingId) =>
      '/public-agreements/booking/${Uri.encodeComponent(bookingId)}';
  static String publicAgreementAccept(String bookingId) =>
      '${publicAgreementOfBooking(bookingId)}/accept';
  static String bookingAttendee(String id) => '/bookings/attendees/$id';

  /// Sends one guest a new invitation link, the booker only (api#569).
  static String bookingGuestResend(String id) =>
      '/bookings/attendees/${Uri.encodeComponent(id)}/invitation/resend';

  /// Who asks to use a guest's invitation from another account, and the
  /// booker's answer (api#840).
  static String invitationClaims(String bookingId) =>
      '/bookings/${Uri.encodeComponent(bookingId)}/invitation-claims';
  static String invitationClaim(String id) =>
      '/bookings/invitation-claims/${Uri.encodeComponent(id)}';
  static String bookingConfirm(String id) => '/bookings/$id/confirm';
  static String bookingCancelCheck(String id) => '/bookings/$id/cancel/check';
  static String bookingCancel(String id) => '/bookings/$id/cancel';
  static String bookingCloseGuests(String id) => '/bookings/$id/finalize';
  static String bookingReopenGuests(String id) => '/bookings/$id/reopen-guests';
  static const String bookingEditRequests = '/booking-edit-requests';

  /// What a change would cost, without asking for it (api#851).
  static const String bookingEditRequestPreview =
      '/booking-edit-requests/preview';
  static String bookingEditRequestWithdraw(String id) =>
      '/booking-edit-requests/$id/withdraw';

  static const String assetBookings = '/asset/bookings';
  static const String assetPricePreview = '/asset/bookings/price-preview';
  static String assetBookingById(String id) => '/asset/bookings/$id';
  static String assetBookingConfirm(String id) => '/asset/bookings/$id/confirm';

  static const String serviceBookings = '/service/bookings';
  static const String servicePricePreview = '/service/bookings/price-preview';
  static String serviceBookingById(String id) => '/service/bookings/$id';
  static String serviceBookingConfirm(String id) =>
      '/service/bookings/$id/confirm';

  // ── Republic feed ───────────────────────────────────────────────────────
  static const String feed = '/feed';
  static String feedReaction(String id) => '/feed/$id/reaction';
  static String feedReactions(String id) => '/feed/$id/reactions';
  static String feedComments(String id) => '/feed/$id/comments';
  // Not in the API yet: answered by the mock backend (contract in the PR).
  static String feedVoiceComments(String id) => '/feed/$id/comments/voice';
  static String feedComment(String id, String commentId) =>
      '/feed/$id/comments/$commentId';
  static String feedCommentLike(String id, String commentId) =>
      '/feed/$id/comments/$commentId/like';
  static String feedPost(String id) => '/feed/$id';
  static String feedSave(String id) => '/feed/$id/save';
  static String feedRepost(String id) => '/feed/$id/repost';
  static String feedShare(String id) => '/feed/$id/share';
  static const String feedViews = '/feed/views';
  static String feedPollVote(String id) => '/feed/$id/poll/vote';
  static String feedHide(String id) => '/feed/$id/hide';
  static const String feedSaved = '/feed/saved';
  static const String feedReels = '/feed/reels';

  /// Foxers with a listing in a category and no reel yet (api#871).
  static const String feedProviders = '/feed/providers';

  /// The Home map's pins near a place: events, venues and Foxers (api#871).
  static const String feedMap = '/feed/map';
  static const String feedNewCount = '/feed/new-count';
  static const String feedMentionSearch = '/feed/mentions/search';
  static const String reports = '/reports';

  // ── Promotions ──────────────────────────────────────────────────────────
  static const String promotionsMine = '/promotions/mine';
  static String promotionMine(String id) => '$promotionsMine/$id';

  // ── Reviews ─────────────────────────────────────────────────────────────
  static String reviewsOfListing(String id) => '/reviews/listing/$id';
  static const String reviewsCreate = '/reviews/create';

  // ── Payments ────────────────────────────────────────────────────────────
  static const String createPaymentIntent = '/payments/create-intent';

  /// The signed-in person's saved cards (api#879).
  static const String paymentCards = '/payments/cards';
  static String paymentCard(String id) => '$paymentCards/$id';

  // ── Passport ────────────────────────────────────────────────────────────
  static const String passportMe = '/passport/me';
  static const String passportBadges = '/passport/badges';
  static const String leaderboardFoxers = '/leaderboard/foxers';
  static String passportByUser(String userId) => '/passport/$userId';

  // ── Rewards (Tokens) ────────────────────────────────────────────────────
  static const String rewardsMe = '/rewards/me';
  static const String rewardsCatalog = '/rewards/catalog';
  static const String rewardsRedeem = '/rewards/redeem';

  /// Today's daily login (GET) and claiming it (POST).
  static const String rewardsDailyLogin = '/rewards/daily-login';

  // ── Token perks: a drink, a starter or a +1, bought with Tokens
  static const String perks = '/perks';
  static const String perksMine = '/perks/mine';
  static const String perksOffered = '/perks/offered';
  static const String perksCheck = '/perks/check';
  static String perkTakeDown(String id) =>
      '/perks/${Uri.encodeComponent(id)}/take-down';
  static String perkUse(String redemptionId) =>
      '/perks/redemptions/${Uri.encodeComponent(redemptionId)}/use';
  static String perk(String id) => '/perks/${Uri.encodeComponent(id)}';
  static String perkRedeem(String id) =>
      '/perks/${Uri.encodeComponent(id)}/redeem';
  static String perkCode(String redemptionId) =>
      '/perks/redemptions/${Uri.encodeComponent(redemptionId)}/code';

  static const String achievementsMe = '/achievements/me';

  /// The signed-in citizen's milestone tracks and their progress.
  static const String milestonesMe = '/milestones/me';

  /// The signed-in Foxer's own Foxer Score and its parts.
  static const String foxerScoreMe = '/foxer-score/me';

  /// A Foxer's public reputation: rating, facts and earned labels.
  static String foxerScoreFor(String userId) =>
      '/foxer-score/${Uri.encodeComponent(userId)}';

  // ── Onboarding steps ─────────────────────────────────────────────────────
  static const String onboarding = '/onboarding';
  static String onboardingStep(String step) =>
      '/onboarding/${Uri.encodeComponent(step)}';

  // ── Favorites ───────────────────────────────────────────────────────────
  static const String favorites = '/favorites';
  static String favoritesByUser(String userId) => '/favorites/user/$userId';
  static const String favoriteAdd = '/favorites/add';
  static const String favoriteRemoveByListing = '/favorites/remove/listing';

  // ── Notifications ───────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';

  // ── Messages ───────────────────────────────────────────────────────────
  static const String conversations = '/conversations';
  static String conversationMessages(String id) =>
      '/conversations/$id/messages';
  static String conversationRead(String id) => '/conversations/$id/read';
  static String conversationAccept(String id) => '/conversations/$id/accept';
  static String conversationDecline(String id) => '/conversations/$id/decline';
  static const String conversationsInbox = '/conversations/inbox';
  static String conversationVoice(String id) => '/conversations/$id/voice';

  // Private voice requests (api#810).
  static String userVoiceCard(String id) => '/users/$id/voice-card';
  static const String voiceRequests = '/voice-requests';
  static String voiceRequest(String id) => '/voice-requests/$id';
  static String voiceRequestAccept(String id) => '/voice-requests/$id/accept';
  static String voiceRequestDecline(String id) => '/voice-requests/$id/decline';
  static const String voiceRequestSettings = '/users/me/voice-request-settings';
  static String conversationVoicePayer(String id) =>
      '/conversations/$id/voice-payer';
  static const String voiceBalance = '/voice/balance';
  static const String voiceShop = '/voice/shop';
  static const String voicePurchases = '/voice/purchases';
  static String voicePackageBuy(String id) => '/voice/packages/$id/buy';
  static String voicePackagePay(String id) => '/voice/packages/$id/pay';
  static String voiceTokenPackPay(String id) => '/voice/token-packs/$id/pay';
  static String voiceTokenPackBuy(String id) => '/voice/token-packs/$id/buy';
  static const String socketTicket = '/auth/socket-ticket';
  static const String uploadFile = '/files/upload-direct';

  /// An identity document, kept private; answers with its file id.
  static const String uploadPrivate = '/files/upload-private';
  static const String venueBoundaries = '/venues/boundaries';
  static const String cancellationPolicies = '/cancellation-policies';
  static String cancellationPolicy(String id) =>
      '/cancellation-policies/${Uri.encodeComponent(id)}';
  static const String fxRates = '/fx/rates';
  static String conversationMute(String id) => '/conversations/$id/mute';
  static String conversationPin(String id) => '/conversations/$id/pin';
  static String conversationAdminsOnly(String id) =>
      '/conversations/$id/admins-only';
  static String conversationParticipant(String id, String userId) =>
      '/conversations/$id/participants/$userId';
  static String conversationParticipants(String id) =>
      '/conversations/$id/participants';

  /// An event's Foxers, and its Foxers-only side chats.
  static String eventFoxers(String eventId) => '/events/$eventId/foxers';
  static String eventFoxerChats(String eventId) =>
      '/events/$eventId/foxer-chats';
  static String conversationMessagePin(String id, String messageId) =>
      '/conversations/$id/messages/$messageId/pin';

  /// The chat's pinned message, or null data when none is pinned (api#888).
  static String conversationPinnedMessage(String id) =>
      '/conversations/$id/pinned-message';
  static String conversationMessage(String id, String messageId) =>
      '/conversations/$id/messages/$messageId';
  static String conversationReaction(String id, String messageId) =>
      '/conversations/$id/messages/$messageId/reaction';
}
