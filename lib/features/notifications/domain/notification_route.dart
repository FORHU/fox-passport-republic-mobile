import 'package:flutter_template/routes/route_names.dart';

/// The screen in this app for a notification's web [link], or null when the
/// app has no such screen (a host page, an invoice, another user's profile).
///
/// The API sends web paths, so only the ones that have a mobile screen map:
///
/// | Web link | Mobile |
/// |---|---|
/// | `/booking/<id>`, `/bookings/<id>`, `/booking/fulfillment/...` | Tickets |
/// | `/messages?conversationId=<id>` | that chat |
/// | `/messages`, `/messages?userId=<id>` | Messages |
/// | `/user/passport` | Passport |
/// | `/calendar` | Bookings, on the Calendar switch |
/// | `/republic?postId=<id>` | that post, with its comments when `&comments=1` |
/// | `/creator-dashboard/events?eventId=<id>` | that booked event, with its Suppliers |
/// | `/free-events/<id>` (app only) | that free event |
/// | `/booking-guests/<bookingId>` (app only) | that booking's guest list |
/// | `/venue-booking-change/<bookingId>` (app only) | a change to answer at your venue |
/// | `/public-requests` (app only) | requests to go public to answer |
/// | `/public-agreement/<bookingId>` (app only) | where that agreement stands |
/// | `/invitation/<guestId>` (app only) | that invitation |
/// | `/event/<templateId>` | that event |
/// | `/user/<id>` | that person's profile |
/// | `/kyc` | the ID check |
/// | `/foxer/apply` | Roles |
/// | `/foxer/resubmit/<requestId>` | fixing that application's documents |
/// | `/creator-dashboard/events/<templateId>/edit` | where that package stands |
/// | `/creator-dashboard/events`, `/creator-dashboard/venues` | the Space list |
///
/// Links whose screen depends on the user's role (`/foxer/affiliations`,
/// `/foxer/marketplace-requests`, `/creator-dashboard/partnerships`, the
/// studio home and its check-in and team pages) and pages with no screen here
/// (`/republic/investments`, gear and service lists) map to nothing (api#600).
String? notificationRoute(String? link) {
  if (link == null || link.isEmpty) return null;
  final uri = Uri.tryParse(link);
  if (uri == null) return null;
  final segments = uri.pathSegments;
  if (segments.isEmpty) return null;

  switch (segments.first) {
    case 'booking' || 'bookings':
      // `/booking/fulfillment/<asset|service>/<id>`: that gear or service.
      if (segments.length == 4 &&
          segments[1] == 'fulfillment' &&
          (segments[2] == 'asset' || segments[2] == 'service')) {
        return RouteNames.itemBookingPassOf(segments[2], segments[3]);
      }
      return RouteNames.tickets;
    case 'messages':
      final conversationId = uri.queryParameters['conversationId'];
      return conversationId == null || conversationId.isEmpty
          ? RouteNames.messages
          : RouteNames.chat(conversationId);
    case 'user':
      if (segments.length != 2) return null;
      // The web app's own pages under `/user/`; anything else is a person.
      return switch (segments[1]) {
        'passport' => RouteNames.passport,
        'rewards' => RouteNames.rewards,
        'achievements' => RouteNames.achievements,
        'leaderboard' => RouteNames.leaderboard,
        'settings' => RouteNames.settings,
        final id => RouteNames.citizen(id),
      };
    case 'invitation':
      return segments.length == 2
          ? RouteNames.invitationByGuest(segments[1])
          : null;
    case 'event':
      return segments.length == 2 ? RouteNames.eventById(segments[1]) : null;
    case 'match-requests':
      // One request (mobile#534), or the list.
      return segments.length == 2
          ? RouteNames.matchRequest(segments[1])
          : RouteNames.matchRequests;
    case 'kyc':
      return segments.length == 1 ? RouteNames.identity : null;
    case 'foxer':
      if (segments.length == 2 && segments[1] == 'apply') {
        return RouteNames.roles;
      }
      return segments.length == 3 && segments[1] == 'resubmit'
          ? RouteNames.roleResubmit(segments[2])
          : null;
    case 'republic':
      // `/republic/investments` and the like have no screen here.
      if (segments.length > 1) return null;
      final postId = uri.queryParameters['postId'];
      return postId == null || postId.isEmpty
          ? RouteNames.republic
          : RouteNames.republicPost(
              postId,
              comments: uri.queryParameters['comments'] == '1',
            );
    case 'calendar':
      return RouteNames.ticketsCalendar;
    case 'free-events':
      return segments.length == 2 ? RouteNames.publicEvent(segments[1]) : null;
    case 'booking-guests':
      return segments.length == 2
          ? RouteNames.bookingGuests(segments[1])
          : null;
    case 'venue-booking-change':
      return segments.length == 2
          ? RouteNames.venueBookingChange(segments[1])
          : null;
    case 'public-requests':
      return RouteNames.publicRequests;
    case 'public-agreement':
      return segments.length == 2
          ? RouteNames.publicAgreement(segments[1])
          : null;
    case 'creator-dashboard':
      // An event that lost a Supplier: `/creator-dashboard/events?eventId=<id>`
      // (a valid page on the web too). The plain list has no screen here.
      final eventId = uri.queryParameters['eventId'];
      if (segments.length == 2 &&
          segments[1] == 'events' &&
          eventId != null &&
          eventId.isNotEmpty) {
        return RouteNames.bookedEvent(eventId);
      }
      // A package's answers and applications: `/creator-dashboard/events/<id>/edit`.
      if (segments.length == 4 &&
          segments[1] == 'events' &&
          segments[3] == 'edit') {
        return RouteNames.packageStatus(segments[2]);
      }
      // An approved or rejected listing opens its Space list.
      if (segments.length == 2 && segments[1] == 'events') {
        return RouteNames.spaceEventList;
      }
      if (segments.length == 2 && segments[1] == 'venues') {
        return RouteNames.spaceVenueVenues;
      }
      return null;
    default:
      return null;
  }
}
