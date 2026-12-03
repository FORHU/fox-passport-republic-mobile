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
/// | `/public-requests` (app only) | requests to go public to answer |
/// | `/public-agreement/<bookingId>` (app only) | where that agreement stands |
String? notificationRoute(String? link) {
  if (link == null || link.isEmpty) return null;
  final uri = Uri.tryParse(link);
  if (uri == null) return null;
  final segments = uri.pathSegments;
  if (segments.isEmpty) return null;

  switch (segments.first) {
    case 'booking' || 'bookings':
      return RouteNames.tickets;
    case 'messages':
      final conversationId = uri.queryParameters['conversationId'];
      return conversationId == null || conversationId.isEmpty
          ? RouteNames.messages
          : RouteNames.chat(conversationId);
    case 'user':
      return segments.length == 2 && segments[1] == 'passport'
          ? RouteNames.passport
          : null;
    case 'republic':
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
      return segments.length == 2 &&
              segments[1] == 'events' &&
              eventId != null &&
              eventId.isNotEmpty
          ? RouteNames.bookedEvent(eventId)
          : null;
    default:
      return null;
  }
}
