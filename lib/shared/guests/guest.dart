import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';

/// What a guest answered to their invitation.
enum GuestAnswer {
  pending,
  accepted,
  declined;

  static GuestAnswer parse(Object? raw) => switch (raw) {
        'accepted' => accepted,
        'declined' => declined,
        _ => pending,
      };
}

/// Someone on a booking's guest list. [id] is null until the server has it.
class Guest extends Equatable {
  const Guest({
    required this.firstName,
    required this.lastName,
    this.id,
    this.email,
    this.answer = GuestAnswer.pending,
    this.checkedIn = false,
    this.joinedAt,
    this.invitedAt,
    this.askedToStay = false,
    this.stays,
    this.hasAccount = true,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    final email = json['email']?.toString().trim();
    return Guest(
      id: json['id']?.toString(),
      firstName: '${json['firstName'] ?? ''}',
      lastName: '${json['lastName'] ?? ''}',
      email: email == null || email.isEmpty ? null : email,
      answer: GuestAnswer.parse(json['inviteStatus']),
      checkedIn: json['checkedIn'] == true,
      joinedAt: DateTime.tryParse('${json['joinedAt']}')?.toLocal(),
      invitedAt: DateTime.tryParse('${json['invitedAt']}')?.toLocal(),
      // Only an explicit null: a list that leaves the account out says nothing.
      hasAccount: !json.containsKey('userId') || json['userId'] != null,
      askedToStay: json['askedToStayAt'] != null,
      stays: json['staysAfterPrivate'] is bool
          ? json['staysAfterPrivate'] as bool
          : null,
    );
  }

  final String? id;
  final String firstName;
  final String lastName;
  final String? email;
  final GuestAnswer answer;
  final bool checkedIn;

  /// When they joined from the public list (api#566); null for everyone the
  /// citizen who booked added.
  final DateTime? joinedAt;

  /// When their invitation was sent (api#569); null until the list is closed.
  final DateTime? invitedAt;

  /// Asked whether they still go after the event turned private (api#577).
  final bool askedToStay;

  /// Their answer: true = still going; null = no answer yet.
  final bool? stays;

  /// False for a guest invited by email who hasn't signed up (api#651).
  final bool hasAccount;

  bool get joined => joinedAt != null;

  /// Their invitation went out and they haven't answered: the booker can send
  /// it again (mobile#569).
  bool get awaitsAnswer => invitedAt != null && answer == GuestAnswer.pending;

  String get name => '$firstName $lastName'.trim();

  /// The letters in the guest's circle.
  String get initials {
    String first(String s) =>
        s.isEmpty ? '' : String.fromCharCode(s.runes.first).toUpperCase();
    return '${first(firstName)}${first(lastName)}';
  }

  /// The same entry, whether or not the server has given it an id yet.
  String get key => [firstName, lastName, email ?? '']
      .map((s) => s.trim().toLowerCase())
      .join('|');

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        if (email != null) 'email': email,
      };

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        answer,
        checkedIn,
        joinedAt,
        invitedAt,
        askedToStay,
        stays,
        hasAccount,
      ];
}

/// A booking's guest list as the server has it.
class BookingGuests extends Equatable {
  const BookingGuests({
    required this.guests,
    required this.capacity,
    this.locked = false,
    this.isMine = false,
    this.open = true,
    this.started = false,
    this.ended = false,
    this.total,
    this.doorTeam = const [],
  });

  factory BookingGuests.fromJson(Map<String, dynamic> json, String? userId) {
    final rows = json['attendees'];
    final status = json['status'];
    final start = DateTime.tryParse('${json['startAt']}');
    return BookingGuests(
      guests: [
        if (rows is List)
          for (final row in rows)
            if (row is Map) Guest.fromJson(row.cast<String, dynamic>()),
      ],
      total: (json['attendeeCount'] as num?)?.toInt(),
      open: (status == 'pending' || status == 'confirmed') &&
          start != null &&
          start.isAfter(DateTime.now()),
      started: start != null && !start.isAfter(DateTime.now()),
      ended: status == 'cancelled' || status == 'completed',
      capacity: (json['guestCount'] as num?)?.toInt() ?? 0,
      locked: json['isGuestListLocked'] == true,
      isMine: userId != null && json['userId'] == userId,
      doorTeam: parseDoorTeam(json['doorTeam']),
    );
  }

  final List<Guest> guests;

  /// How many guests were booked: the list never holds more.
  final int capacity;

  /// The list was closed, so nobody can be added or removed.
  final bool locked;

  /// The signed-in person made the booking.
  final bool isMine;

  /// The booking is live and hasn't started.
  final bool open;

  /// The event has begun: the door team works from this list now.
  final bool started;

  /// Cancelled or over, so the list is only a record.
  final bool ended;

  /// Who runs the door, for the one who booked; empty for anyone else.
  final List<DoorTeamMember> doorTeam;

  /// What the server counts on the list; null from an older one.
  final int? total;

  /// How many are on the list, including those this person can't see.
  int get count => total ?? guests.length;

  bool get canEdit => isMine && !locked && !ended;

  /// Nobody is taken off once the event starts (the API refuses it).
  bool get canRemove => canEdit && !started;

  /// The person who booked can close the list, or open a closed one again.
  bool get canLock => isMine && open;

  @override
  List<Object?> get props =>
      [guests, capacity, locked, isMine, open, started, ended, total, doorTeam];
}

/// Of [wanted], the guests [saved] doesn't have yet. Two guests with the same
/// name and no email are two entries, so each saved one covers one of them.
List<Guest> guestsNotIn(List<Guest> saved, List<Guest> wanted) {
  final left = <String, int>{};
  for (final g in saved) {
    left[g.key] = (left[g.key] ?? 0) + 1;
  }
  return wanted.where((g) {
    final n = left[g.key] ?? 0;
    if (n == 0) return true;
    left[g.key] = n - 1;
    return false;
  }).toList();
}
