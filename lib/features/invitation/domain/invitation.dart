import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';

/// A guest's answer to an invitation.
enum InvitationStatus { pending, accepted, declined }

/// Why an invitation's address is or isn't here (api#840).
enum AddressStatus {
  /// It is in the address.
  visible,

  /// It comes with a yes.
  accept,

  /// Accepted: the guest's own account has to be signed in.
  signIn,

  /// Signed in, but no account holds the invitation yet.
  linkAccount,

  /// Cancelled, over, or there is none.
  unavailable,
}

/// How the signed-in account stands to an invitation (api#840). Null when it
/// can't be linked, nobody is signed in, or the API doesn't say yet.
enum AccountLink {
  /// It holds it.
  linked,

  /// Its email was invited: linking works right away.
  available,

  /// Another email: the host has to approve it.
  needsApproval,

  /// The host was asked.
  pending,

  /// The host said no.
  declined;

  static AccountLink? tryParse(Object? value) => switch (value) {
        'linked' => linked,
        'available' => available,
        'needs_approval' => needsApproval,
        'pending' => pending,
        'declined' => declined,
        _ => null,
      };
}

/// The address an invitation may show, or what stands in the way. The API
/// decides; this only reads it.
class InvitationAddress extends Equatable {
  const InvitationAddress._(this.status, {this.line, this.accountLink});

  /// Reads `address` and `addressStatus` from [json]. An API without
  /// `addressStatus` yet sends the address with the yes ([accepted]). A status
  /// this version doesn't know shows nothing.
  factory InvitationAddress.parse(
    Map<Object?, Object?> json, {
    required bool accepted,
  }) {
    final value = json['address'];
    final line = value is String && value.isNotEmpty ? value : null;
    final status = switch (json['addressStatus']) {
      null => accepted ? AddressStatus.visible : AddressStatus.accept,
      'visible' => AddressStatus.visible,
      'accept' => AddressStatus.accept,
      'sign_in' => AddressStatus.signIn,
      'link_account' => AddressStatus.linkAccount,
      _ => AddressStatus.unavailable,
    };
    final hidden =
        status == AddressStatus.visible ? AddressStatus.unavailable : status;
    final shows = status == AddressStatus.visible && line != null && accepted;
    return InvitationAddress._(
      shows ? status : hidden,
      line: shows ? line : null,
      accountLink: AccountLink.tryParse(json['accountLink']),
    );
  }

  /// What a started event's 409 still says to a guest who had said yes to an
  /// event at a private Place. Null in every other case.
  static InvitationAddress? fromClosed(Object? body) =>
      body is Map && body['addressStatus'] is String
          ? InvitationAddress.parse(body, accepted: true)
          : null;

  final AddressStatus status;

  /// Only when [status] is [AddressStatus.visible].
  final String? line;

  /// Whether this account can link the invitation, or has to ask.
  final AccountLink? accountLink;

  @override
  List<Object?> get props => [status, line, accountLink];
}

/// Where an invitation is read from: the link in the email (a [token]) or the
/// guest's own in-app notice (the [attendeeId] of their place on the guest
/// list). Both end on the same screen and the same server record, so an answer
/// given in one place is what the other shows.
class InvitationSource extends Equatable {
  const InvitationSource.token(String this.token) : attendeeId = null;
  const InvitationSource.guest(String this.attendeeId) : token = null;

  final String? token;
  final String? attendeeId;

  @override
  List<Object?> get props => [token, attendeeId];
}

/// What an invitation shows: the event, the host, the guest's answer. Never
/// the address before they say yes (the API leaves it out).
class Invitation extends Equatable {
  const Invitation({
    required this.eventName,
    required this.startAt,
    required this.status,
    required this.eventCancelled,
    required this.hasAccount,
    required this.address,
    this.city,
    this.placeName,
    this.photoUrl,
    this.category,
    this.hostFirstName,
    this.guestFirstName,
    this.inviteEmail,
    this.doorTeam = const [],
  });

  /// Reads the API's invitation (`data` of `GET /invitations/:token`).
  /// Null when it isn't one.
  static Invitation? tryParse(Object? json) {
    if (json is! Map) return null;
    final event = json['event'];
    if (event is! Map) return null;
    final startAt = DateTime.tryParse('${event['startAt']}');
    final status = switch (json['status']) {
      'accepted' => InvitationStatus.accepted,
      'declined' => InvitationStatus.declined,
      'pending' => InvitationStatus.pending,
      _ => null,
    };
    if (startAt == null || status == null) return null;
    String? text(Object? v) => v is String && v.isNotEmpty ? v : null;
    return Invitation(
      eventName: text(event['name']) ?? '',
      startAt: startAt.toLocal(),
      status: status,
      eventCancelled: json['eventCancelled'] == true,
      hasAccount: json['hasAccount'] == true,
      city: text(event['city']),
      placeName: text(event['placeName']),
      photoUrl: text(event['photoUrl']),
      category: text(event['category']),
      hostFirstName: text(json['hostFirstName']),
      guestFirstName: text(json['guestFirstName']),
      address: InvitationAddress.parse(
        json,
        accepted: status == InvitationStatus.accepted,
      ),
      inviteEmail: text(json['inviteEmail']),
      doorTeam: parseDoorTeam(json['doorTeam']),
    );
  }

  final String eventName;
  final DateTime startAt;
  final InvitationStatus status;
  final bool eventCancelled;

  /// An account holds this invitation (their pass).
  final bool hasAccount;
  final String? city;
  final String? placeName;
  final String? photoUrl;
  final String? category;
  final String? hostFirstName;
  final String? guestFirstName;

  /// The address, or how to get it.
  final InvitationAddress address;

  /// The email to sign up with, masked, while no account holds it.
  final String? inviteEmail;

  /// Who runs the door, so the guest knows who may check them in.
  final List<DoorTeamMember> doorTeam;

  @override
  List<Object?> get props => [
        eventName,
        startAt,
        status,
        eventCancelled,
        hasAccount,
        city,
        placeName,
        photoUrl,
        category,
        hostFirstName,
        guestFirstName,
        address,
        inviteEmail,
        doorTeam,
      ];
}
