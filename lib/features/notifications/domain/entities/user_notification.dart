import 'package:equatable/equatable.dart';
import 'package:flutter_template/features/notifications/domain/notification_category.dart';

class UserNotification extends Equatable {
  const UserNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.link,
    this.eventTemplateId,
  });

  factory UserNotification.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    final id = json['id']?.toString();
    if (id == null || id.isEmpty || createdAt == null) {
      throw const FormatException('Notification is missing its id or date');
    }
    return UserNotification(
      id: id,
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      createdAt: createdAt.toLocal(),
      isRead: json['isRead'] == true,
      link: _invitationLinkOf(json['type'], json['metadata']) ??
          _claimLinkOf(json['type'], json['metadata']) ??
          _matchRequestLinkOf(json['type'], json['metadata']) ??
          _publicEventLinkOf(json['type'], json['metadata']) ??
          _venueChangeLinkOf(json['type'], json['metadata']) ??
          _linkOf(json['metadata']) ??
          _postLinkOf(json['type'], json['metadata']),
      eventTemplateId: _waitlistTemplateOf(json['type'], json['metadata']),
    );
  }

  final String id;
  final String type;

  /// The tab this notification is under (mobile#587).
  NotificationCategory get category => categoryOfType(type);

  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// Where the web app sends this notification (`metadata.link`), e.g.
  /// `/booking/<id>` or `/messages?conversationId=<id>`; null when it has none.
  final String? link;

  /// The event a "a spot opened up" notification is about
  /// (`metadata.templateId`); null for every other kind.
  final String? eventTemplateId;

  static String? _waitlistTemplateOf(Object? type, Object? metadata) {
    if ((type != waitlistSpotType && type != waitlistHoldEndedType) ||
        metadata is! Map) {
      return null;
    }
    final id = metadata['templateId'];
    return id is String && id.isNotEmpty ? id : null;
  }

  /// "You're invited" (mobile#569): the notice holds the guest's id, not a
  /// link, and opens the invitation by it. So does the host's yes to this
  /// account (api#840); after a no there is nothing to open.
  static String? _invitationLinkOf(Object? type, Object? metadata) {
    if (type != invitationType && type != claimApprovedType) return null;
    if (metadata is! Map) return null;
    final id = metadata['attendeeId'];
    if (id is! String || id.isEmpty) return null;
    return '/invitation/${Uri.encodeComponent(id)}';
  }

  /// Someone asks to use a guest's invitation (api#840): open that booking's
  /// guest list, where the person who booked answers. Its `metadata.link` is
  /// the web's booking page.
  static String? _claimLinkOf(Object? type, Object? metadata) {
    if (type != claimType || metadata is! Map) return null;
    final id = metadata['bookingId'];
    if (id is! String || id.isEmpty) return null;
    return '/booking-guests/${Uri.encodeComponent(id)}';
  }

  static const claimType = 'BOOKING_INVITATION_CLAIM';

  /// The `type` of a guest's invitation notice.
  static const invitationType = 'BOOKING_INVITATION';

  /// The host approved this account for an invitation.
  static const claimApprovedType = 'BOOKING_INVITATION_CLAIM_APPROVED';

  /// A match request moved on (mobile#534): open the request itself. Its
  /// `metadata.link` is the web's passport page, kept for the web.
  static String? _matchRequestLinkOf(Object? type, Object? metadata) {
    if (type != matchRequestType || metadata is! Map) return null;
    final id = metadata['matchRequestId'];
    if (id is! String || id.isEmpty) return null;
    return '/match-requests/${Uri.encodeComponent(id)}';
  }

  /// The `type` of every match-request notification.
  static const matchRequestType = 'MATCH_REQUEST_STATE_CHANGED';

  /// The `type` the API gives a waitlist notification.
  static const waitlistSpotType = 'waitlist_spot_available';

  /// The spot held for you went to the next person (api#865).
  static const waitlistHoldEndedType = 'waitlist_hold_ended';

  /// A Republic reaction, comment or mention names its post, not a link:
  /// the post's own address, with its comments open for the ones about them.
  static String? _postLinkOf(Object? type, Object? metadata) {
    if (type is! String || !type.startsWith('feed:') || metadata is! Map) {
      return null;
    }
    final postId = metadata['postId'];
    if (postId is! String || postId.isEmpty) return null;
    final about = type == 'feed:comment' || metadata['commentId'] != null;
    return Uri(
      path: '/republic',
      queryParameters: {'postId': postId, if (about) 'comments': '1'},
    ).toString();
  }

  /// A public event someone joined turned private (api#577): open it, where
  /// they say whether they still go.
  static String? _publicEventLinkOf(Object? type, Object? metadata) {
    if (type is! String || metadata is! Map) return null;
    // A request for the venue owner or Event Foxer to answer (api#578).
    if (agreementRequestTypes.contains(type)) return '/public-requests';
    final id = metadata['bookingId'];
    if (id is! String || id.isEmpty) return null;
    final encoded = Uri.encodeComponent(id);
    if (type == publicEventPrivateType) return '/free-events/$encoded';
    // Where the citizen's agreement stands (api#578).
    if (agreementCitizenTypes.contains(type)) {
      return '/public-agreement/$encoded';
    }
    return null;
  }

  static const agreementRequestTypes = {
    'PUBLIC_EVENT_AGREEMENT_REQUESTED',
    'PUBLIC_EVENT_AGREEMENT_REMINDER',
  };

  static const agreementCitizenTypes = {
    'PUBLIC_EVENT_AGREED',
    'PUBLIC_EVENT_AGREEMENT_DECLINED',
    'PUBLIC_EVENT_AGREEMENT_COUNTERED',
    'PUBLIC_EVENT_AGREEMENT_EXPIRED',
  };

  /// A citizen asks to change a booking at this person's venue (mobile#746):
  /// open the change, where they answer it. Its `metadata.link` is the web's
  /// booking page, which here would be Tickets, without that booking. A gear or
  /// service booking's link already opens its own page.
  static String? _venueChangeLinkOf(Object? type, Object? metadata) {
    if (type != changeRequestedType) return null;
    final segments = Uri.tryParse(_linkOf(metadata) ?? '')?.pathSegments;
    if (segments == null || segments.length != 2) return null;
    if (segments.first != 'booking' || segments.last.isEmpty) return null;
    return '/venue-booking-change/${Uri.encodeComponent(segments.last)}';
  }

  /// The `type` a provider gets when a citizen asks to change a booking.
  static const changeRequestedType = 'booking_edit_requested';

  /// The `type` of that notification.
  static const publicEventPrivateType = 'PUBLIC_EVENT_TURNED_PRIVATE';

  /// The `type` the API gives a guest the host took off a public event.
  static const publicEventRemovedType = 'PUBLIC_EVENT_REMOVED';

  static String? _linkOf(Object? metadata) {
    final link = metadata is Map ? metadata['link'] : null;
    return link is String && link.isNotEmpty ? link : null;
  }

  @override
  List<Object?> get props =>
      [id, type, title, message, createdAt, isRead, link, eventTemplateId];
}
