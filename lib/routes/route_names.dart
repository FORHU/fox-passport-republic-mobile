/// Path constants for go_router. Reference these instead of raw strings.
class RouteNames {
  RouteNames._();

  /// First-launch carousel, shown once before sign-in.
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboarding = '/onboarding';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  /// A Google account picks the username and password it lacks (api#419).
  static const String accountSetup = '/account-setup';

  /// Builds `/verify-email?email=...` (email is query-encoded).
  static String verifyEmailFor(String email) =>
      Uri(path: verifyEmail, queryParameters: {'email': email}).toString();

  /// Builds `/login?email=...&updated=1`: Log in after a password reset, the
  /// email filled in and a note that the password was updated.
  static String loginAfterReset(String email) => Uri(
        path: login,
        queryParameters: {'email': email, 'updated': '1'},
      ).toString();

  /// Builds `/reset-password?email=...`.
  static String resetPasswordFor(String email) =>
      Uri(path: resetPassword, queryParameters: {'email': email}).toString();

  /// Bottom-nav tabs.
  static const String home = '/';
  static const String search = '/search';

  /// `/search?kind=venues` — opens Search on one of its switches.
  static String searchFor(
    String kind, {
    String? city,
    int? minCapacity,
    DateTime? date,
    String? category,
  }) =>
      Uri(
        path: search,
        queryParameters: {
          'kind': kind,
          if (category != null) 'category': category,
          if (city != null) 'city': city,
          if (minCapacity != null) 'capacity': '$minCapacity',
          if (date != null) 'date': date.toIso8601String().split('T').first,
        },
      ).toString();

  /// Planning by occasion: `/occasion/wedding`.
  static String occasion(String name) =>
      '/occasion/${Uri.encodeComponent(name)}';

  /// Every category, grouped: "Everything you can book".
  static const String allCategories = '/categories';
  static const String tickets = '/tickets';

  /// A guest's invitation (mobile#569): by the link's token (the email's
  /// `/invite/<token>`, reachable signed out), or by the guest's id from the
  /// in-app notice.
  static String invitationByToken(String token) =>
      '/invite/${Uri.encodeComponent(token)}';
  static String invitationByGuest(String id) =>
      '/invitation/${Uri.encodeComponent(id)}';

  /// Root route of each bottom-nav tab, left to right. The shell branches in
  /// `app_routes.dart` and the tab bar in `main_layout.dart` both follow this
  /// order, because the tab index is the branch index.
  static const List<String> shellTabs = [
    home,
    republic,
    tickets,
    messages,
    passport,
  ];

  /// Tickets, opened on the Requests switch.
  static const String ticketsRequests = '/tickets?segment=requests';

  /// Bookings, opened on the Calendar switch: everything booked, hosted,
  /// organized or supplied, by day.
  static const String ticketsCalendar = '/tickets?segment=calendar';
  static const String messages = '/messages';

  /// Someone's Voice card, a sheet over the comments it was opened from.
  static String voiceCard(String userId, [String? postId]) => Uri(
        path: '/voice/card/$userId',
        queryParameters: {
          if (postId != null) 'post': postId,
        },
      ).toString();
  static const String voiceCardPattern = '/voice/card/:userId';

  /// Record a hello and send a private voice request.
  static String voiceRequestRecord(String userId, [String? postId]) => Uri(
        path: '/voice/request/$userId',
        queryParameters: {
          if (postId != null) 'post': postId,
        },
      ).toString();
  static const String voiceRequestRecordPattern = '/voice/request/:userId';

  /// Token packs, opened from the Wallet or when a request needs more Tokens.
  static String voiceTopUp(int need) => '/voice/top-up?need=$need';
  static const String voiceTopUpPattern = '/voice/top-up';

  /// A request someone sent me, and the private chat it opens.
  static String voiceRequestDetail(String id) =>
      '$messages/voice-request/${Uri.encodeComponent(id)}';
  static const String voiceRequestDetailPattern =
      '$messages/voice-request/:requestId';
  static String chat(String conversationId) =>
      '$messages/${Uri.encodeComponent(conversationId)}';

  /// An event's Foxers-only side chats, for its Foxers.
  static String foxerChats(String eventId) =>
      '$messages/event/${Uri.encodeComponent(eventId)}/foxers';
  static const String foxerChatsPattern = '$messages/event/:eventId/foxers';
  static const String passport = '/passport';

  /// The Passport opened on its Badges tab.
  static const String passportBadges = '$passport?tab=badges';
  static const String profile = '/profile';

  /// Someone's public profile, by id or username. Opened from a post's
  /// author in the Republic.
  static String citizen(String idOrUsername) =>
      '/citizen/${Uri.encodeComponent(idOrUsername)}';
  static const String citizenPattern = '/citizen/:id';

  /// The optional ID check and Verified badge. Pushed from Profile.
  static const String identity = '/profile/identity';

  /// Edit the profile: photo, name, username, phone, privacy. Pushed from
  /// Profile and Settings.
  static const String profileEdit = '/profile/edit';

  /// Your followers, who you follow, and follow requests. Pushed from Profile.
  static const String people = '/profile/people';

  /// Asked once after sign-in, before Home: use the device location?
  static const String location = '/location';

  /// Applying for a role from the phone: `/roles/apply/<roleType>`.
  static String roleApply(String roleType) =>
      '/roles/apply/${Uri.encodeComponent(roleType)}';

  /// Fixing the documents an admin flagged on an application:
  /// `/roles/resubmit/<requestId>`.
  static String roleResubmit(String requestId) =>
      '/roles/resubmit/${Uri.encodeComponent(requestId)}';

  /// Become a Foxer: the roles to apply for and where each stands.
  static const String roles = '/roles';

  /// Settings: location, account, sign out. Pushed from Passport.
  static const String settings = '/settings';

  /// Change the password. Pushed from Settings.
  static const String changePassword = '/settings/password';

  /// The people you blocked, with a way to unblock. Pushed from Settings.
  static const String blockedUsers = '/settings/blocked';

  /// What Tokens are, in plain words. Pushed from Settings.
  static const String howItWorks = '/how-it-works';

  /// A Foxer's profile. Takes the Foxer's catalog row as `extra`.
  static const String foxer = '/foxer';

  /// Match request to a Foxer. Takes the Foxer's catalog row as `extra`.
  static const String match = '/match';

  /// Match requests (mobile#534): the ones sent, and the ones to answer as
  /// Event Foxer or venue Mayor.
  static const String matchRequests = '/match-requests';
  static const String matchRequestsInbox = '/match-requests?tab=inbox';
  static const String matchRequestPattern = '/match-requests/:id';
  static String matchRequest(String id) =>
      '/match-requests/${Uri.encodeComponent(id)}';

  /// The Republic: the community feed. The second bottom-nav tab.
  static const String republic = '/republic';

  /// The posts saved from the Republic. Pushed from its header.
  static const String republicSaved = '/republic/saved';

  /// The person's own Places, pushed from the Passport.
  static const String myPlaces = '/places';

  /// The Coins wallet, pushed from the Coins chip and the Passport.
  static const String wallet = '/wallet';

  /// A Foxer's Passport for one XP path, pushed from a space's More tab.
  static const String foxerPassport = '/foxer-passport';
  static String foxerPassportFor(String path) =>
      '$foxerPassport?path=${Uri.encodeQueryComponent(path)}';

  /// Tiers earned and progress on each achievement. Opened from the Passport.
  static const String achievements = '/achievements';

  /// Milestone tracks and the closest reward. Opened from the Passport.
  static const String milestones = '/milestones';

  /// Booking challenges that start over every day, week and month. Opened from
  /// the Passport.
  static const String challenges = '/challenges';

  /// One track's journey: `/milestones/booked_events`.
  static String milestoneJourney(String key) =>
      '$milestones/${Uri.encodeComponent(key)}';

  /// The Foxer leaderboard (the only one), opened on one role (`venue`,
  /// `event`, ...).
  static const String leaderboard = '/leaderboard';
  static String leaderboardFor(String role) =>
      '$leaderboard?role=${Uri.encodeQueryComponent(role)}';

  /// What Coins can buy.
  static const String rewards = '/rewards';

  /// Token perks: the person's own (`/perks/mine`), one perk by id, and the
  /// live code to show at the door for a redemption.
  static const String perksMine = '/perks/mine';

  /// The perks a host or Mayor offers, adding one, and checking a perk code at
  /// the door; plus the perks of one event package, for someone booked on it.
  static const String perksOffered = '/perks/offered';
  static const String perkNew = '/perks/new';
  static const String perkScan = '/perks/scan';

  /// The citizen's own QR (api#605).
  static const String myQr = '/my-qr';

  /// The route from the person to a booking, full screen over the tabs.
  /// The booking travels as `extra`.
  static const String directions = '/directions';

  /// Home's map of events with videos, full screen over the tabs.
  static const String homeMap = '/home-map';

  /// The videos, full screen over the tabs, opened at one post's video;
  /// `tab` is the feed they come from (Home's narrowed one), null for all.
  static const String videos = '/videos';
  static String videosAt(String postId, {String? tab}) => Uri(
        path: videos,
        queryParameters: {'post': postId, if (tab != null) 'tab': tab},
      ).toString();
  static String packagePerks(String templateId) =>
      '/perks/package/${Uri.encodeComponent(templateId)}';
  static String perkDetail(String id) => '/perks/${Uri.encodeComponent(id)}';

  /// Free public events to join (mobile#568).
  static const String publicEvents = '/free-events';

  /// The owner's agreement before an event goes public (mobile#571).
  static const String publicRequests = '/public-requests';
  static String publicRequest(String id) =>
      '/public-requests/${Uri.encodeComponent(id)}';
  static String publicAgreement(String bookingId) =>
      '/public-agreement/${Uri.encodeComponent(bookingId)}';
  static String publicEvent(String id) =>
      '/free-events/${Uri.encodeComponent(id)}';

  /// A booking's guest list, for the person who booked to answer a request to
  /// use an invitation (api#840).
  static String bookingGuests(String bookingId) =>
      '/booking-guests/${Uri.encodeComponent(bookingId)}';

  /// A change a citizen asked for on a booking at the person's venue, to
  /// approve or decline (mobile#746).
  static String venueBookingChange(String bookingId) =>
      '/venue-booking-change/${Uri.encodeComponent(bookingId)}';
  static String perkCode(String redemptionId) =>
      '/perk-code/${Uri.encodeComponent(redemptionId)}';

  /// One post on its own: `/republic/post/<id>`. With `?comments=1` its
  /// comments open at once.
  static String republicPost(String id, {bool comments = false}) => Uri(
        path: '/republic/post/${Uri.encodeComponent(id)}',
        queryParameters: comments ? {'comments': '1'} : null,
      ).toString();

  /// Writing a post. Pushed from the Republic.
  static const String republicCompose = '/republic/compose';

  /// The composer, opening on the video picker.
  static const String republicComposeVideo = '/republic/compose?video=1';

  /// The Venue space, for someone who holds the VenueFoxer role. Five tabs:
  /// Overview, Venues, Calendar, Earnings and More.
  static const String spaceVenue = '/space/venue';
  static const String spaceVenueVenues = '/space/venue/venues';

  /// One of their venues: what they can do with it.
  static String spaceVenueHub(String venueId) => '$spaceVenueVenues/$venueId';
  static const String spaceVenueCalendar = '/space/venue/calendar';
  static const String spaceVenueEarnings = '/space/venue/earnings';
  static const String spaceVenueMore = '/space/venue/more';
  static const String spaceVenuePartners = '/space/venue/more/partners';
  static const String spaceVenuePromotions = '/space/venue/more/promotions';

  /// Adding or editing a venue: full screen, outside the tabs, so it can be
  /// pushed from the Venues tab and from a venue's hub alike.
  static const String spaceVenueStudio = '/space/venue/studio';
  static String spaceVenueStudioEdit(String venueId) =>
      '$spaceVenueStudio/$venueId';

  /// Opened from More: requests for their venues, check-in and messages.
  static const String spaceVenueRequests = '/space/venue/more/requests';

  /// One request for a venue, on its own screen.
  static String spaceVenueRequest(String requestId) =>
      '$spaceVenueRequests/$requestId';
  static const String spaceVenueOpenPackages =
      '/space/venue/more/open-packages';
  static const String spaceVenueCheckIn = '/space/venue/more/check-in';
  static const String spaceVenueMessages = '/space/venue/more/messages';

  /// The Organizer space: the teams they help run, check-in and messages.
  static const String spaceOrganizer = '/space/organizer';
  static const String spaceOrganizerCalendar = '/space/organizer/calendar';
  static const String spaceOrganizerCheckIn = '/space/organizer/check-in';
  static const String spaceOrganizerMessages = '/space/organizer/messages';
  static const String spaceOrganizerMore = '/space/organizer/more';
  static const String spaceOrganizerInvitations =
      '/space/organizer/invitations';

  /// The Event space, for an EventFoxer: their events, check-in and messages.
  static const String spaceEvent = '/space/event';
  static const String spaceEventList = '/space/event/events';
  static const String spaceEventCalendar = '/space/event/calendar';
  static const String spaceEventEarnings = '/space/event/earnings';
  static const String spaceEventMore = '/space/event/more';

  /// Creating or editing an event: full screen, outside the tabs.
  /// The team of a venue or event: Organizers and Check-in Helpers. The list
  /// of what can have a team is one per space; the team itself takes the
  /// venue or event as `extra`.
  static const String spaceTeamVenues = '/space/team/venues';
  static const String spaceTeamEvents = '/space/team/events';
  static const String spaceTeamDetail = '/space/team/detail';

  /// The events that can have bids, and the bids on one. The second takes the
  /// event as `extra`.
  static const String spaceBidEvents = '/space/event/bids';
  static const String spaceBidDetail = '/space/event/bids/detail';

  static const String spaceEventStudio = '/space/event/studio';

  /// One booked event of the Event Foxer's, with its Suppliers and any that
  /// need replacing. Pushed from Overview and from a notification.
  /// One gear (`asset`) or service booking, for its citizen or Supplier.
  static const String itemBookingPass = '/bookings/item';
  static String itemBookingPassOf(String kind, String id) =>
      '$itemBookingPass/$kind/$id';

  static String bookedEvent(String eventId) =>
      '/space/event/booked/${Uri.encodeComponent(eventId)}';
  static String spaceEventStudioEdit(String eventId) =>
      '$spaceEventStudio/$eventId';

  /// Where one of the Event Foxer's packages stands (mobile#509): each
  /// Supplier's answer and what comes next.
  static String packageStatus(String eventId) =>
      '/space/event/packages/${Uri.encodeComponent(eventId)}/status';
  static const String packageStatusPattern = '/space/event/packages/:id/status';
  static const String spaceEventCheckIn = '/space/event/more/check-in';
  static const String spaceEventPartners = '/space/event/partners';
  static const String spaceEventMessages = '/space/event/more/messages';
  static const String spaceEventOpenPackages =
      '/space/event/more/open-packages';

  /// One piece of gear or one service, with its booking. Takes the row as
  /// `extra`.
  static const String itemBooking = '/book/item';

  /// One venue in full, with Book now. Takes the venue row as `extra`.
  static const String venueDetail = '/venue';

  /// One event package: what is in it, customised and booked.
  static const String eventDetail = '/event';

  /// The same three pages from a link that carries only the id:
  /// `/venue/<id>`, `/event/<id>`, `/foxer/<id>`. The page loads the row.
  static String venueById(String id) =>
      '$venueDetail/${Uri.encodeComponent(id)}';
  static String eventById(String id) =>
      '$eventDetail/${Uri.encodeComponent(id)}';
  static String foxerById(String id) => '$foxer/${Uri.encodeComponent(id)}';

  /// An event that its owner chose to publish.
  static const String scheduledEventDetail = '/scheduled-event';

  /// Venue booking flow, full screen. Takes the venue as `extra`.
  static const String book = '/book';

  /// Pushed from the app-bar bell.
  static const String notifications = '/notifications';
}
