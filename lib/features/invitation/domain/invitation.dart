import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';

/// A guest's answer to an invitation.
enum InvitationStatus { pending, accepted, declined }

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
    this.city,
    this.placeName,
    this.photoUrl,
    this.category,
    this.hostFirstName,
    this.guestFirstName,
    this.address,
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
      address: text(json['address']),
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

  /// Only once the guest has said yes.
  final String? address;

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
