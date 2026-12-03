/// Who must agree before an event goes public (api#578).
enum AgreementRole {
  venueOwner,
  eventFoxer;

  static AgreementRole parse(Object? raw) =>
      raw == 'event_foxer' ? eventFoxer : venueOwner;
}

/// Where one party's answer stands.
enum AgreementAnswer {
  pending,
  agreed,
  declined,
  countered,
  expired;

  static AgreementAnswer parse(Object? raw) => switch (raw) {
        'agreed' => agreed,
        'declined' => declined,
        'countered' => countered,
        'expired' => expired,
        _ => pending,
      };
}

/// Where the whole agreement stands, for the citizen who booked.
enum AgreementStatus {
  none,
  waiting,
  countered,
  agreed,
  declined,
  expired;

  static AgreementStatus parse(Object? raw) => switch (raw) {
        'waiting' => waiting,
        'countered' => countered,
        'agreed' => agreed,
        'declined' => declined,
        'expired' => expired,
        _ => none,
      };
}

DateTime? _date(Object? raw) => DateTime.tryParse('$raw')?.toLocal();

String? _text(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

int? _int(Object? raw) => raw is num ? raw.toInt() : null;

/// One party's answer, as the citizen sees it.
class AgreementParty {
  const AgreementParty({
    required this.id,
    required this.role,
    required this.firstName,
    required this.answer,
    this.proposedOpenSpots,
    this.proposedNotes,
    this.reason,
    this.deadlineAt,
  });

  factory AgreementParty.fromJson(Map<String, dynamic> json) => AgreementParty(
        id: '${json['id']}',
        role: AgreementRole.parse(json['role']),
        firstName: _text(json['firstName']) ?? '',
        answer: AgreementAnswer.parse(json['status']),
        proposedOpenSpots: _int(json['proposedOpenSpots']),
        proposedNotes: _text(json['proposedNotes']),
        reason: _text(json['reason']),
        deadlineAt: _date(json['deadlineAt']),
      );

  final String id;
  final AgreementRole role;
  final String firstName;
  final AgreementAnswer answer;
  final int? proposedOpenSpots;
  final String? proposedNotes;
  final String? reason;
  final DateTime? deadlineAt;
}

/// `GET /public-agreements/booking/:bookingId`.
class AgreementView {
  const AgreementView({
    required this.status,
    required this.parties,
    this.payBy,
    this.decideBy,
  });

  factory AgreementView.fromJson(Map<String, dynamic> json) {
    final rows = json['parties'];
    return AgreementView(
      status: AgreementStatus.parse(json['status']),
      payBy: _date(json['payBy']),
      decideBy: _date(json['decideBy']),
      parties: [
        if (rows is List)
          for (final r in rows)
            if (r is Map) AgreementParty.fromJson(r.cast<String, dynamic>()),
      ],
    );
  }

  final AgreementStatus status;
  final DateTime? payBy;

  /// After a no or no answer: until when it can be booked as private or
  /// asked again, before the booking is cancelled (api#582).
  final DateTime? decideBy;
  final List<AgreementParty> parties;

  AgreementParty? get countered =>
      parties.where((p) => p.answer == AgreementAnswer.countered).firstOrNull;

  AgreementParty? get ended => parties
      .where(
        (p) =>
            p.answer == AgreementAnswer.declined ||
            p.answer == AgreementAnswer.expired,
      )
      .firstOrNull;
}

/// What the agreement page shows of the booking itself.
class AgreementBooking {
  const AgreementBooking({
    required this.id,
    required this.eventName,
    required this.startAt,
    required this.totalAmount,
    required this.paid,
    this.currency = 'PHP',
    this.openSpots = 0,
  });

  final String id;
  final String eventName;
  final DateTime startAt;
  final num totalAmount;
  final bool paid;

  /// What the total is in: the booking's venue line, else the platform's.
  final String currency;

  /// The open spots asked for (the listing's, or 0 once private).
  final int openSpots;
}

/// A request waiting for this person's answer (owner or Event Foxer).
class AgreementRequest {
  const AgreementRequest({
    required this.id,
    required this.bookingId,
    required this.role,
    required this.citizenFirstName,
    required this.eventName,
    required this.startAt,
    required this.guestCount,
    required this.openSpots,
    this.deadlineAt,
    this.venueName,
    this.listingName,
    this.description,
    this.notes,
  });

  factory AgreementRequest.fromJson(Map<String, dynamic> json) {
    final listing = json['listing'];
    final l = listing is Map
        ? listing.cast<String, dynamic>()
        : const <String, dynamic>{};
    return AgreementRequest(
      id: '${json['id']}',
      bookingId: '${json['bookingId']}',
      role: AgreementRole.parse(json['role']),
      citizenFirstName: _text(json['citizenFirstName']) ?? '',
      eventName: _text(json['eventName']) ?? '',
      startAt: _date(json['startAt']) ?? DateTime.now(),
      guestCount: _int(json['guestCount']) ?? 0,
      deadlineAt: _date(json['deadlineAt']),
      venueName: _text(json['venueName']),
      listingName: _text(l['name']),
      description: _text(l['description']),
      openSpots: _int(l['openSpots']) ?? 0,
      notes: _text(l['notes']),
    );
  }

  final String id;
  final String bookingId;
  final AgreementRole role;
  final String citizenFirstName;
  final String eventName;
  final DateTime startAt;
  final int guestCount;
  final int openSpots;
  final DateTime? deadlineAt;
  final String? venueName;
  final String? listingName;
  final String? description;
  final String? notes;

  /// The name the citizen gave the public event, else the event's.
  String get title => listingName ?? eventName;
}
