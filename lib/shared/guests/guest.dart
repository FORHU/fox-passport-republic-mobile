import 'package:equatable/equatable.dart';

/// Someone on a booking's guest list. [id] is null until the server has it.
class Guest extends Equatable {
  const Guest({
    required this.firstName,
    required this.lastName,
    this.id,
    this.email,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    final email = json['email']?.toString().trim();
    return Guest(
      id: json['id']?.toString(),
      firstName: '${json['firstName'] ?? ''}',
      lastName: '${json['lastName'] ?? ''}',
      email: email == null || email.isEmpty ? null : email,
    );
  }

  final String? id;
  final String firstName;
  final String lastName;
  final String? email;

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
  List<Object?> get props => [id, firstName, lastName, email];
}

/// A booking's guest list as the server has it.
class BookingGuests extends Equatable {
  const BookingGuests({
    required this.guests,
    required this.capacity,
    this.locked = false,
    this.isMine = false,
  });

  factory BookingGuests.fromJson(Map<String, dynamic> json, String? userId) {
    final rows = json['attendees'];
    return BookingGuests(
      guests: [
        if (rows is List)
          for (final row in rows)
            if (row is Map) Guest.fromJson(row.cast<String, dynamic>()),
      ],
      capacity: (json['guestCount'] as num?)?.toInt() ?? 0,
      locked: json['isGuestListLocked'] == true,
      isMine: userId != null && json['userId'] == userId,
    );
  }

  final List<Guest> guests;

  /// How many guests were booked: the list never holds more.
  final int capacity;

  /// The list was closed, so nobody can be added or removed.
  final bool locked;

  /// The signed-in person made the booking.
  final bool isMine;

  bool get canEdit => isMine && !locked;

  @override
  List<Object?> get props => [guests, capacity, locked, isMine];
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
