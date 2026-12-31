import 'package:equatable/equatable.dart';

/// Match requests (epic api#517, mobile#534): a Citizen asks an Event Foxer
/// for an event as one of their packages, at one of their Venues, or as an
/// own idea at one of the Citizen's Places. Agreed first, paid last. Shapes
/// follow the API's `/v1/match-requests` responses; money fields are
/// decimals, which arrive as strings.

enum MatchRequestKind {
  package('package'),
  venue('venue'),
  ownIdea('own_idea');

  const MatchRequestKind(this.api);

  /// The value the API uses.
  final String api;

  static MatchRequestKind fromApi(Object? v) => MatchRequestKind.values
      .firstWhere((k) => k.api == v, orElse: () => MatchRequestKind.ownIdea);
}

enum MatchRequestState {
  awaitingMayor('awaiting_mayor'),
  awaitingFoxer('awaiting_foxer'),
  awaitingQuote('awaiting_quote'),
  quoted('quoted'),
  accepted('accepted'),
  paid('paid'),
  declined('declined'),
  expired('expired'),
  cancelled('cancelled');

  const MatchRequestState(this.api);

  final String api;

  static MatchRequestState fromApi(Object? v) =>
      MatchRequestState.values.firstWhere(
        (s) => s.api == v,
        orElse: () => MatchRequestState.awaitingFoxer,
      );

  /// Nothing more will happen to the request.
  bool get isFinished => const {
        MatchRequestState.paid,
        MatchRequestState.declined,
        MatchRequestState.expired,
        MatchRequestState.cancelled,
      }.contains(this);
}

enum MatchQuoteStatus {
  sent('sent'),
  accepted('accepted'),
  declined('declined'),
  expired('expired');

  const MatchQuoteStatus(this.api);

  final String api;

  static MatchQuoteStatus fromApi(Object? v) => MatchQuoteStatus.values
      .firstWhere((s) => s.api == v, orElse: () => MatchQuoteStatus.expired);
}

/// Who is looking at a request.
enum MatchViewer { client, foxer, mayor, none }

num _num(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;

String? _str(Object? v) {
  if (v == null) return null;
  final s = '$v';
  return s.isEmpty ? null : s;
}

DateTime? _date(Object? v) => v == null ? null : DateTime.tryParse('$v');

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : null;

/// Someone on a request: the Citizen, the Event Foxer or the venue's Mayor.
class MatchPerson extends Equatable {
  const MatchPerson({required this.id, this.name = '', this.imageUrl});

  static MatchPerson? tryParse(Object? json) {
    final m = _map(json);
    final id = _str(m?['id']);
    if (m == null || id == null) return null;
    return MatchPerson(
      id: id,
      name: _str(m['name']) ?? '',
      imageUrl: _str(m['imgId']),
    );
  }

  final String id;
  final String name;
  final String? imageUrl;

  @override
  List<Object?> get props => [id, name, imageUrl];
}

/// A package, Venue or Place a request names: its id, name and city. A
/// Place's address is never sent; it is shared only once the event is booked.
class MatchSubject extends Equatable {
  const MatchSubject({required this.id, required this.name, this.city});

  static MatchSubject? tryParse(Object? json) {
    final m = _map(json);
    final id = _str(m?['id']);
    if (m == null || id == null) return null;
    return MatchSubject(
      id: id,
      name: _str(m['name']) ?? '',
      city: _str(m['city']),
    );
  }

  final String id;
  final String name;
  final String? city;

  /// "Name, City", or just the name.
  String get label => [name, if (city != null) city!].join(', ');

  @override
  List<Object?> get props => [id, name, city];
}

/// One match request, as every read returns it.
class MatchRequest extends Equatable {
  const MatchRequest({
    required this.id,
    required this.clientId,
    required this.foxerId,
    required this.kind,
    required this.state,
    required this.startAt,
    required this.guests,
    this.endAt,
    this.note,
    this.mayorId,
    this.mayorDeadline,
    this.declineReason,
    this.bookingId,
    this.bookingTotal,
    this.client,
    this.foxer,
    this.mayor,
    this.template,
    this.venue,
    this.place,
    this.createdAt,
  });

  factory MatchRequest.fromJson(Map<String, dynamic> json) {
    final id = _str(json['id']);
    final start = _date(json['startAt']);
    if (id == null || start == null) {
      throw const FormatException('Match request is missing its id or date');
    }
    final booking = _map(json['booking']);
    return MatchRequest(
      id: id,
      clientId: _str(json['clientId']) ?? '',
      foxerId: _str(json['foxerId']) ?? '',
      kind: MatchRequestKind.fromApi(json['kind']),
      state: MatchRequestState.fromApi(json['state']),
      startAt: start.toLocal(),
      endAt: _date(json['endAt'])?.toLocal(),
      guests: _num(json['guestCount']).toInt(),
      note: _str(json['note']),
      mayorId: _str(json['mayorId']),
      mayorDeadline: _date(json['mayorDeadline'])?.toLocal(),
      declineReason: _str(json['declineReason']),
      bookingId: _str(json['bookingId']) ?? _str(booking?['id']),
      bookingTotal: booking == null ? null : _num(booking['totalAmount']),
      client: MatchPerson.tryParse(json['client']),
      foxer: MatchPerson.tryParse(json['foxer']),
      mayor: MatchPerson.tryParse(json['mayor']),
      template: MatchSubject.tryParse(json['template']),
      venue: MatchSubject.tryParse(json['venue']),
      place: MatchSubject.tryParse(json['place']),
      createdAt: _date(json['createdAt'])?.toLocal(),
    );
  }

  final String id;
  final String clientId;
  final String foxerId;
  final MatchRequestKind kind;
  final MatchRequestState state;
  final DateTime startAt;
  final DateTime? endAt;
  final int guests;
  final String? note;
  final String? mayorId;
  final DateTime? mayorDeadline;
  final String? declineReason;
  final String? bookingId;
  final num? bookingTotal;
  final MatchPerson? client;
  final MatchPerson? foxer;
  final MatchPerson? mayor;
  final MatchSubject? template;
  final MatchSubject? venue;
  final MatchSubject? place;
  final DateTime? createdAt;

  /// Where the event happens, or what was asked for: the Place, the Venue,
  /// or the package. Null when the API sent none of them.
  MatchSubject? get subject => place ?? venue ?? template;

  MatchViewer viewerOf(String? userId) {
    if (userId == null || userId.isEmpty) return MatchViewer.none;
    if (clientId == userId) return MatchViewer.client;
    if (foxerId == userId) return MatchViewer.foxer;
    if (mayorId == userId) return MatchViewer.mayor;
    return MatchViewer.none;
  }

  @override
  List<Object?> get props => [
        id,
        clientId,
        foxerId,
        kind,
        state,
        startAt,
        endAt,
        guests,
        note,
        mayorId,
        mayorDeadline,
        declineReason,
        bookingId,
        bookingTotal,
        client,
        foxer,
        mayor,
        template,
        venue,
        place,
        createdAt,
      ];
}

/// One line of a quotation: a service, gear, or the venue the API adds.
class MatchQuoteLine extends Equatable {
  const MatchQuoteLine({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory MatchQuoteLine.fromJson(Map<String, dynamic> json) {
    final named =
        _map(json['service']) ?? _map(json['asset']) ?? _map(json['venue']);
    return MatchQuoteLine(
      name: _str(named?['name']) ?? '',
      quantity: _num(json['quantity']).toInt(),
      price: _num(json['agreedPrice']),
    );
  }

  final String name;
  final int quantity;

  /// The agreed price of the whole line, for all [quantity] of them.
  final num price;

  @override
  List<Object?> get props => [name, quantity, price];
}

/// The Event Foxer's price for a Venue or own-idea request. Its amounts are
/// a snapshot: what the Citizen accepts is what they pay.
class MatchQuote extends Equatable {
  const MatchQuote({
    required this.id,
    required this.status,
    required this.expiresAt,
    required this.itemsTotal,
    required this.platformFee,
    required this.processingFee,
    required this.total,
    required this.lines,
    this.note,
    this.declineReason,
  });

  factory MatchQuote.fromJson(Map<String, dynamic> json) => MatchQuote(
        id: _str(json['id']) ?? '',
        status: MatchQuoteStatus.fromApi(json['status']),
        expiresAt: _date(json['expiresAt'])?.toLocal() ?? DateTime.now(),
        itemsTotal: _num(json['itemsTotal']),
        platformFee: _num(json['platformFeeAmount']),
        processingFee: _num(json['processingFeeAmount']),
        total: _num(json['totalAmount']),
        note: _str(json['note']),
        declineReason: _str(json['declineReason']),
        lines: [
          if (json['lines'] case final List<dynamic> rows)
            for (final row in rows)
              if (_map(row) case final line?) MatchQuoteLine.fromJson(line),
        ],
      );

  final String id;
  final MatchQuoteStatus status;
  final DateTime expiresAt;
  final num itemsTotal;
  final num platformFee;
  final num processingFee;
  final num total;
  final String? note;
  final String? declineReason;
  final List<MatchQuoteLine> lines;

  @override
  List<Object?> get props => [
        id,
        status,
        expiresAt,
        itemsTotal,
        platformFee,
        processingFee,
        total,
        note,
        declineReason,
        lines,
      ];
}

/// One step in a request's history, oldest first.
class MatchHistoryEntry extends Equatable {
  const MatchHistoryEntry({required this.state, required this.at, this.note});

  factory MatchHistoryEntry.fromJson(Map<String, dynamic> json) =>
      MatchHistoryEntry(
        state: MatchRequestState.fromApi(json['toState']),
        at: _date(json['createdAt'])?.toLocal() ?? DateTime.now(),
        note: _str(json['note']),
      );

  final MatchRequestState state;
  final DateTime at;
  final String? note;

  @override
  List<Object?> get props => [state, at, note];
}

/// One request with its history and quotations (none for the Mayor).
class MatchRequestDetail extends Equatable {
  const MatchRequestDetail({
    required this.request,
    this.history = const [],
    this.quotes = const [],
  });

  factory MatchRequestDetail.fromJson(Map<String, dynamic> json) =>
      MatchRequestDetail(
        request: MatchRequest.fromJson(json),
        history: [
          if (json['history'] case final List<dynamic> rows)
            for (final row in rows)
              if (_map(row) case final h?) MatchHistoryEntry.fromJson(h),
        ],
        quotes: [
          if (json['quotes'] case final List<dynamic> rows)
            for (final row in rows)
              if (_map(row) case final q?) MatchQuote.fromJson(q),
        ],
      );

  final MatchRequest request;
  final List<MatchHistoryEntry> history;

  /// Newest first.
  final List<MatchQuote> quotes;

  /// The quotation waiting for the Citizen's answer, if any.
  MatchQuote? get openQuote {
    for (final q in quotes) {
      if (q.status == MatchQuoteStatus.sent) return q;
    }
    return null;
  }

  /// The quotation the Citizen accepted, if any.
  MatchQuote? get acceptedQuote {
    for (final q in quotes) {
      if (q.status == MatchQuoteStatus.accepted) return q;
    }
    return null;
  }

  @override
  List<Object?> get props => [request, history, quotes];
}

/// The steps a viewer may take now. The API checks every step again; this
/// only decides which buttons to show, so nobody is offered one it refuses.
class MatchActions extends Equatable {
  const MatchActions({
    this.mayorRespond = false,
    this.foxerRespond = false,
    this.sendQuote = false,
    this.answerQuote = false,
    this.pay = false,
    this.cancel = false,
  });

  factory MatchActions.of(MatchRequestDetail detail, String? userId) {
    final r = detail.request;
    final viewer = r.viewerOf(userId);
    final s = r.state;
    return MatchActions(
      mayorRespond:
          viewer == MatchViewer.mayor && s == MatchRequestState.awaitingMayor,
      foxerRespond:
          viewer == MatchViewer.foxer && s == MatchRequestState.awaitingFoxer,
      sendQuote:
          viewer == MatchViewer.foxer && s == MatchRequestState.awaitingQuote,
      answerQuote: viewer == MatchViewer.client &&
          s == MatchRequestState.quoted &&
          detail.openQuote != null,
      pay: viewer == MatchViewer.client && s == MatchRequestState.accepted,
      // Once payment has started the booking is cancelled instead.
      cancel:
          viewer == MatchViewer.client && !s.isFinished && r.bookingId == null,
    );
  }

  final bool mayorRespond;
  final bool foxerRespond;
  final bool sendQuote;
  final bool answerQuote;
  final bool pay;
  final bool cancel;

  bool get any =>
      mayorRespond || foxerRespond || sendQuote || answerQuote || pay || cancel;

  @override
  List<Object?> get props =>
      [mayorRespond, foxerRespond, sendQuote, answerQuote, pay, cancel];
}

/// A Place as its creator sees it (`GET /v1/places/mine`).
class MyPlace extends Equatable {
  const MyPlace({
    required this.id,
    required this.name,
    this.city,
    this.addressLine,
  });

  static MyPlace? tryParse(Object? json) {
    final m = _map(json);
    final id = _str(m?['id']);
    if (m == null || id == null || m['archived'] == true) return null;
    return MyPlace(
      id: id,
      name: _str(m['name']) ?? '',
      city: _str(m['city']),
      addressLine: _str(m['addressLine']),
    );
  }

  final String id;
  final String name;
  final String? city;

  /// The street address. Only the person who made the Place gets it.
  final String? addressLine;

  @override
  List<Object?> get props => [id, name, city, addressLine];
}

/// One of the Event Foxer's own services or gear, as a quotation line names.
class QuotableListing extends Equatable {
  const QuotableListing({
    required this.kind,
    required this.id,
    required this.name,
    required this.price,
  });

  /// `service` or `asset`, as a quotation line's `kind`.
  final String kind;
  final String id;
  final String name;

  /// The listing's own price, offered as the line's starting price.
  final num price;

  @override
  List<Object?> get props => [kind, id, name, price];
}

/// A line the Event Foxer puts on a quotation.
class QuoteLineInput extends Equatable {
  const QuoteLineInput({
    required this.listing,
    required this.quantity,
    required this.price,
  });

  final QuotableListing listing;
  final int quantity;
  final num price;

  Map<String, dynamic> toJson() => {
        'kind': listing.kind,
        'listingId': listing.id,
        'quantity': quantity,
        'price': price,
      };

  @override
  List<Object?> get props => [listing, quantity, price];
}

/// What the Citizen pays (`POST /:id/pay`). No [clientSecret] when nothing
/// is due: the booking exists without a payment.
class MatchPayment extends Equatable {
  const MatchPayment({
    required this.bookingId,
    required this.total,
    this.clientSecret,
  });

  final String bookingId;
  final num total;
  final String? clientSecret;

  @override
  List<Object?> get props => [bookingId, total, clientSecret];
}

/// The body of a new request: exactly one location, whole days where the
/// Citizen is. Null when it can't be sent: an own idea without a Place, or a
/// package or Venue without its id.
///
/// The API takes only a start in the future, so a request for today starts
/// at the next full hour rather than at midnight, which has passed.
Map<String, dynamic>? buildMatchRequestBody({
  required String foxerId,
  required MatchRequestKind kind,
  required DateTime day,
  required int guests,
  String? templateId,
  String? venueId,
  String? placeId,
  String note = '',
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  final dayStart = DateTime(day.year, day.month, day.day);
  final nextHour = DateTime(clock.year, clock.month, clock.day, clock.hour + 1);
  final start = dayStart.isAfter(clock) ? dayStart : nextHour;
  final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
  final location = switch (kind) {
    MatchRequestKind.package when templateId != null => {
        'templateId': templateId,
      },
    MatchRequestKind.venue when venueId != null => {'venueId': venueId},
    MatchRequestKind.ownIdea when placeId != null => {'placeId': placeId},
    _ => null,
  };
  if (location == null) return null;
  final trimmed = note.trim();
  return {
    'foxerId': foxerId,
    'kind': kind.api,
    ...location,
    'startAt': start.toUtc().toIso8601String(),
    'endAt': end.toUtc().toIso8601String(),
    'guestCount': guests,
    if (trimmed.isNotEmpty) 'note': trimmed,
  };
}
