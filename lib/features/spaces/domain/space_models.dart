import 'package:equatable/equatable.dart';
import 'package:flutter_template/features/spaces/domain/package_standing.dart';
import 'package:flutter_template/shared/currency/currency.dart';

/// How a request for your venue stands, as the API's `TransactionStatus`.
enum RequestStatus {
  /// Waiting for the supplier to confirm: the one that needs a reply.
  awaitingYou,
  pending,
  approved,
  rejected,
  cancelled,
  other;

  static RequestStatus parse(Object? raw) => switch (raw) {
        'pending_provider_confirmation' => awaitingYou,
        'pending' => pending,
        'approved' => approved,
        'rejected' => rejected,
        'cancelled' => cancelled,
        _ => other,
      };
}

/// What a request is for. The API names the nested record the same way.
enum RequestKind { venue, asset, service }

/// Someone has put your venue into their event and wants you to confirm it
/// (a row of `GET /event-transactions/provider`).
class VenueRequest extends Equatable {
  const VenueRequest({
    required this.id,
    required this.venueName,
    required this.eventName,
    required this.status,
    this.kind = RequestKind.venue,
    this.clientName,
    this.startAt,
    this.price,
    this.replyBy,
    this.imageUrl,
    this.bookingStatus,
    this.declinedBySupplier = false,
    this.venueId,
  });

  /// Reads one entry of the response's `venues`; null when it has no id.
  static VenueRequest? tryParse(
    Object? row, {
    RequestKind kind = RequestKind.venue,
  }) {
    if (row is! Map || row['id'] == null) return null;
    final event = row['event'];
    final venue = row[kind.name];
    final client = event is Map ? event['client'] : null;
    final price = row['agreedPrice'];
    final booking = row['booking'];
    return VenueRequest(
      id: '${row['id']}',
      kind: kind,
      venueName: venue is Map ? '${venue['name'] ?? ''}' : '',
      eventName: event is Map ? '${event['name'] ?? ''}' : '',
      status: RequestStatus.parse(row['status']),
      clientName: client is Map ? client['name'] as String? : null,
      startAt: event is Map
          ? DateTime.tryParse('${event['startAt'] ?? ''}')?.toLocal()
          : null,
      price: price is num ? price : num.tryParse('$price'),
      replyBy:
          DateTime.tryParse('${row['confirmationDeadline'] ?? ''}')?.toLocal(),
      imageUrl: _firstImage(venue is Map ? venue['images'] : null),
      bookingStatus: booking is Map ? booking['status'] as String? : null,
      declinedBySupplier: row['rejectionReason'] == 'supplier_declined',
      venueId: kind == RequestKind.venue && row['venueId'] is String
          ? row['venueId'] as String
          : null,
    );
  }

  final String id;

  /// A venue, a piece of gear or a service.
  final RequestKind kind;

  /// The name of the venue, asset or service asked for.
  final String venueName;
  final String eventName;
  final RequestStatus status;
  final String? clientName;
  final DateTime? startAt;
  final num? price;

  /// When the confirmation is due.
  final DateTime? replyBy;
  final String? imageUrl;

  /// The booking's own status (`pending` until it is paid); null when the item
  /// is not attached to a booking yet.
  final String? bookingStatus;

  /// This Supplier left the event after taking it (not a turned-down request).
  final bool declinedBySupplier;

  /// The venue asked for, so declining can block the day on its calendar
  /// (mobile#511). Null for gear and services.
  final String? venueId;

  bool get needsReply => status == RequestStatus.awaitingYou;

  /// A booked item can be declined until its booking is paid: while it is
  /// still pending or approved and nobody has paid. After payment the way out
  /// is the cancellation policy.
  bool get canDecline =>
      (status == RequestStatus.pending || status == RequestStatus.approved) &&
      (bookingStatus == null || bookingStatus == 'pending');

  @override
  List<Object?> get props => [
        id,
        kind,
        venueName,
        eventName,
        status,
        clientName,
        startAt,
        price,
        replyBy,
        imageUrl,
        bookingStatus,
        declinedBySupplier,
        venueId,
      ];
}

/// Why a booked event needs a replacement Supplier.
/// Why a Supplier leaves a booked event.
enum DeclineCause {
  /// It has another booking at that time.
  busy,

  /// Any other reason.
  other,
}

/// Why a venue (or a Provider) turns down a booking (mobile#511, canvas
/// "Decline reasons"); stored by the API and shown to the Event Foxer
/// (api#476, mobile#513).
enum BookingDeclineReason {
  alreadyBooked('already_booked'),

  /// Closed that day (venue); not available that day (gear or a service).
  closed('closed'),
  notSuitable('not_suitable'),
  other('other');

  const BookingDeclineReason(this.apiValue);

  /// How the API spells it.
  final String apiValue;

  /// Reads the API's value; null when missing or unknown.
  static BookingDeclineReason? parse(Object? value) {
    for (final r in values) {
      if (r.apiValue == value) return r;
    }
    return null;
  }

  /// What the API is sent as the cause when leaving a booked event.
  DeclineCause get cause =>
      this == alreadyBooked ? DeclineCause.busy : DeclineCause.other;

  /// Whether the day is blocked unless the person says otherwise.
  bool get blocksDayByDefault => this == alreadyBooked || this == closed;

  /// "Something else" needs a note, so the Event Foxer knows why.
  bool get needsNote => this == other;
}

/// The longest note the API stores.
const bookingDeclineNoteMax = 300;

/// What the person chose in the booking decline sheet.
class BookingDecline extends Equatable {
  const BookingDecline({
    required this.reason,
    this.blockDay = false,
    this.note,
  });

  final BookingDeclineReason reason;

  /// Also block the event's day on the venue's calendar.
  final bool blockDay;

  /// Their own words for the Event Foxer; null when none was typed.
  final String? note;

  /// The `reason` and `note` sent with the review.
  Map<String, Object> get body => {
        'reason': reason.apiValue,
        if (note?.trim() case final n? when n.isNotEmpty) 'note': n,
      };

  @override
  List<Object?> get props => [reason, blockDay, note];
}

enum AttentionReason {
  /// The Supplier declined the booked event.
  declined,

  /// The Mayor blocked a day the event falls on.
  dateBlocked,

  /// The gear or service was paused, archived or removed.
  unavailable;

  static AttentionReason parse(Object? raw) => switch (raw) {
        'declined' => declined,
        'date_blocked' => dateBlocked,
        _ => unavailable,
      };
}

/// One Supplier of a booked event that needs replacing, and why.
class AttentionIssue extends Equatable {
  const AttentionIssue({
    required this.kind,
    required this.supplierName,
    required this.itemName,
    required this.reason,
    this.busy = false,
  });

  final RequestKind kind;
  final String supplierName;
  final String itemName;
  final AttentionReason reason;

  /// A declining Supplier said it has another booking at that time.
  final bool busy;

  @override
  List<Object?> get props => [kind, supplierName, itemName, reason, busy];
}

/// A booked event of the person's that has lost a Supplier (a row of
/// `GET /event-transactions/needs-attention`).
class EventNeedingAttention extends Equatable {
  const EventNeedingAttention({
    required this.eventId,
    required this.eventName,
    required this.issues,
    this.startAt,
  });

  /// Reads one event of the response; null when it has no id or no issue.
  static EventNeedingAttention? tryParse(Object? row) {
    if (row is! Map || row['id'] == null && row['eventId'] == null) return null;
    final raw = row['issues'];
    final issues = [
      if (raw is List)
        for (final i in raw)
          if (i is Map)
            AttentionIssue(
              kind: RequestKind.values.firstWhere(
                (k) => k.name == i['kind'],
                orElse: () => RequestKind.venue,
              ),
              supplierName: '${i['supplierName'] ?? ''}',
              itemName: '${i['itemName'] ?? ''}',
              reason: AttentionReason.parse(i['reason']),
              busy: i['cause'] == 'busy',
            ),
    ];
    if (issues.isEmpty) return null;
    return EventNeedingAttention(
      eventId: '${row['eventId'] ?? row['id']}',
      eventName: '${row['eventName'] ?? ''}',
      startAt: DateTime.tryParse('${row['startAt']}')?.toLocal(),
      issues: issues,
    );
  }

  final String eventId;
  final String eventName;
  final DateTime? startAt;
  final List<AttentionIssue> issues;

  @override
  List<Object?> get props => [eventId, eventName, startAt, issues];
}

/// One Supplier of a booked event: what it is, who provides it, where it
/// stands, and why it needs replacing if it does.
class BookedSupplier extends Equatable {
  const BookedSupplier({
    required this.kind,
    required this.supplierName,
    required this.itemName,
    required this.status,
    this.transactionId = '',
    this.problem,
    this.busy = false,
    this.declineReason,
    this.declineNote,
    this.pendingProposalId,
    this.replaceBy,
  });

  final RequestKind kind;

  /// The event's line for this Supplier; what a replacement replaces.
  final String transactionId;
  final String supplierName;
  final String itemName;
  final RequestStatus status;

  /// Set when this Supplier needs replacing.
  final AttentionReason? problem;

  /// It declined because it has another booking at that time.
  final bool busy;

  /// The Supplier's own reason and words when it declined; null when it gave
  /// none (or an older API).
  final BookingDeclineReason? declineReason;
  final String? declineNote;

  /// A replacement the host proposed, waiting for the citizen's answer.
  final String? pendingProposalId;

  /// Past this, the citizen may cancel for a full refund unless it is replaced.
  final DateTime? replaceBy;

  @override
  List<Object?> get props => [
        kind,
        transactionId,
        supplierName,
        itemName,
        status,
        problem,
        busy,
        declineReason,
        declineNote,
        pendingProposalId,
        replaceBy,
      ];
}

/// A listing that could take the place of a Supplier on a booked event (the
/// answer of `GET /event-transactions/:id/replacements`), cheapest first with
/// the venues the host works with ahead.
class ReplacementCandidate extends Equatable {
  const ReplacementCandidate({
    required this.itemId,
    required this.name,
    required this.supplierName,
    required this.price,
    this.partner = false,
  });

  /// Reads one row; null when it has no listing in it.
  static ReplacementCandidate? tryParse(Object? row) {
    if (row is! Map || row['itemId'] == null) return null;
    return ReplacementCandidate(
      itemId: '${row['itemId']}',
      name: '${row['name'] ?? ''}',
      supplierName: '${row['supplierName'] ?? ''}',
      price: num.tryParse('${row['price']}') ?? 0,
      partner: row['partner'] == true,
    );
  }

  final String itemId;
  final String name;
  final String supplierName;

  /// The Supplier's price for the line, before the host's commission and fees.
  final num price;

  /// A venue whose Mayor works with this host.
  final bool partner;

  @override
  List<Object?> get props => [itemId, name, supplierName, price, partner];
}

/// A booked event of the person's with every Supplier on it (the answer of
/// `GET /event-transactions/event/:id`).
class BookedEvent extends Equatable {
  const BookedEvent({
    required this.eventId,
    required this.eventName,
    required this.suppliers,
    this.declinableBookingId,
    this.editableBookingId,
    this.startAt,
    this.endAt,
  });

  /// Reads the answer; null when it has no event in it.
  static BookedEvent? tryParse(Object? data) {
    if (data is! Map || data['eventId'] == null) return null;
    final raw = data['suppliers'];
    return BookedEvent(
      eventId: '${data['eventId']}',
      eventName: '${data['eventName'] ?? ''}',
      startAt: DateTime.tryParse('${data['startAt']}')?.toLocal(),
      endAt: DateTime.tryParse('${data['endAt']}')?.toLocal(),
      declinableBookingId: data['declinableBookingId'] is String
          ? data['declinableBookingId'] as String
          : null,
      // An API from before paid edits sends only the unpaid booking.
      editableBookingId: data['editableBookingId'] is String
          ? data['editableBookingId'] as String
          : data['declinableBookingId'] is String
              ? data['declinableBookingId'] as String
              : null,
      suppliers: [
        if (raw is List)
          for (final s in raw)
            if (s is Map)
              BookedSupplier(
                kind: RequestKind.values.firstWhere(
                  (k) => k.name == s['kind'],
                  orElse: () => RequestKind.venue,
                ),
                supplierName: '${s['supplierName'] ?? ''}',
                itemName: '${s['itemName'] ?? ''}',
                status: RequestStatus.parse(s['status']),
                problem: s['reason'] == null
                    ? null
                    : AttentionReason.parse(s['reason']),
                busy: s['cause'] == 'busy',
                declineReason: BookingDeclineReason.parse(s['declineReason']),
                declineNote: s['declineNote'] is String &&
                        (s['declineNote'] as String).trim().isNotEmpty
                    ? (s['declineNote'] as String).trim()
                    : null,
                transactionId: '${s['transactionId'] ?? ''}',
                pendingProposalId: s['pendingProposalId'] is String
                    ? s['pendingProposalId'] as String
                    : null,
                replaceBy: DateTime.tryParse('${s['replaceBy']}')?.toLocal(),
              ),
      ],
    );
  }

  final String eventId;
  final String eventName;
  final DateTime? startAt;
  final DateTime? endAt;
  final List<BookedSupplier> suppliers;

  /// The unpaid booking the host may still decline; null once it is paid.
  final String? declinableBookingId;

  /// The booking a Supplier can still be replaced on: unpaid, or paid and to
  /// come (a paid one settles the difference).
  final String? editableBookingId;

  bool get needsReplacement => suppliers.any((s) => s.problem != null);

  @override
  List<Object?> get props => [
        eventId,
        eventName,
        startAt,
        endAt,
        suppliers,
        declinableBookingId,
        editableBookingId,
      ];
}

/// One of your listings: a venue or an event template.
class SpaceListing extends Equatable {
  const SpaceListing({
    required this.id,
    required this.name,
    required this.status,
    this.city,
    this.imageUrl,
    this.package,
  });

  /// Reads one row of a venues or event-templates list; null when it has no
  /// id. [cityKey] is where the place is: `city` on a venue, `targetCity` on
  /// an event template.
  static SpaceListing? tryParse(Object? row, {String cityKey = 'city'}) {
    if (row is! Map || row['id'] == null) return null;
    String? text(String key) {
      final v = row[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    return SpaceListing(
      id: '${row['id']}',
      name: text('name') ?? '',
      status: text('status') ?? '',
      city: text(cityKey),
      imageUrl: _firstImage(row['images']),
      // Only an event template has package lines.
      package: row.containsKey('templateVenues') ||
              row.containsKey('templateAssets') ||
              row.containsKey('templateServices')
          ? PackageStanding.fromTemplate(row)
          : null,
    );
  }

  final String id;
  final String name;

  /// The API's status word (`available`, `pending`, `published`, ...).
  final String status;
  final String? city;
  final String? imageUrl;

  /// An event's package: where it stands and its Suppliers' answers
  /// (mobile#509). Null for a venue.
  final PackageStanding? package;

  /// Which filter group the status belongs to: `live`, `pending`, `draft`,
  /// `rejected` or `archived`. Anything unknown counts as a draft.
  String get group => switch (status) {
        'available' || 'published' || 'reserved' => 'live',
        'pending' => 'pending',
        'rejected' => 'rejected',
        'archived' || 'paused' => 'archived',
        _ => 'draft',
      };

  /// Whether the name or town contains [query], ignoring case. A blank query
  /// matches everything.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        (city?.toLowerCase().contains(q) ?? false);
  }

  @override
  List<Object?> get props => [id, name, status, city, imageUrl, package];
}

/// What scanning a citizen's personal QR at the door came back with
/// (api#605).
sealed class DoorScanResult extends Equatable {
  const DoorScanResult();

  factory DoorScanResult.fromJson(Object? json) {
    final data = json is Map ? _map(json['data']) : null;
    if (data == null) throw const FormatException('Check-in reply is empty');
    final person = _map(data['person']) ?? const <String, Object?>{};
    final name = _text(person['name']) ?? '';
    final photo = _text(person['photo']);
    final event = _map(data['event']) ?? const <String, Object?>{};
    final eventName = _text(event['name']);
    switch (data['status']) {
      case 'checked_in':
        return DoorCheckedIn(
          name: name,
          photo: photo,
          eventName: eventName,
          bookingId: _text(data['bookingId']),
          isBooker: data['role'] == 'booker',
        );
      case 'declined':
        return DoorDeclined(
          name: name,
          photo: photo,
          eventId: _text(event['id']),
          eventName: eventName,
        );
      case 'choose':
        final choices = data['choices'];
        return DoorChoose(
          name: name,
          choices: [
            if (choices is List)
              for (final c in choices)
                if (c is Map && _text(c['eventId']) != null)
                  DoorEventChoice(
                    eventId: _text(c['eventId'])!,
                    eventName: _text(c['eventName']),
                  ),
          ],
        );
    }
    throw const FormatException('Check-in reply is not understood');
  }

  static Map<String, Object?>? _map(Object? v) =>
      v is Map ? v.cast<String, Object?>() : null;

  static String? _text(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;
}

/// The person is in.
class DoorCheckedIn extends DoorScanResult {
  const DoorCheckedIn({
    required this.name,
    this.photo,
    this.eventName,
    this.bookingId,
    this.isBooker = false,
  });

  final String name;
  final String? photo;
  final String? eventName;
  final String? bookingId;

  /// The one who booked, as opposed to a guest on the booking.
  final bool isBooker;

  @override
  List<Object?> get props => [name, photo, eventName, bookingId, isBooker];
}

/// A guest who said no to the invitation. Nobody is checked in until they say
/// yes at the entrance; the scan is then sent again with their answer.
class DoorDeclined extends DoorScanResult {
  const DoorDeclined({
    required this.name,
    this.photo,
    this.eventId,
    this.eventName,
  });

  final String name;
  final String? photo;
  final String? eventId;
  final String? eventName;

  @override
  List<Object?> get props => [name, photo, eventId, eventName];
}

/// The person has a place on more than one event now: pick which one.
class DoorChoose extends DoorScanResult {
  const DoorChoose({required this.name, required this.choices});

  final String name;
  final List<DoorEventChoice> choices;

  @override
  List<Object?> get props => [name, choices];
}

class DoorEventChoice extends Equatable {
  const DoorEventChoice({required this.eventId, this.eventName});

  final String eventId;
  final String? eventName;

  @override
  List<Object?> get props => [eventId, eventName];
}

/// What a supplier has been paid and is still owed, from `GET /payouts/me`.
class PayoutTotals extends Equatable {
  const PayoutTotals({this.pending = 0, this.paid = 0});

  final num pending;
  final num paid;

  @override
  List<Object?> get props => [pending, paid];
}

/// One payout, with what it was for.
class PayoutRow extends Equatable {
  const PayoutRow({
    required this.id,
    required this.amount,
    required this.status,
    required this.source,
    this.createdAt,
    this.paidAt,
    this.eligibleAt,
    this.delayReason,
    this.onHold = false,
    this.sent,
  });

  /// Null for a row with no id.
  static PayoutRow? tryParse(Object? row) {
    if (row is! Map || row['id'] == null) return null;
    // A decimal column comes back as a string.
    num n(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;
    final sent = n(row['settledAmount']);
    final sentIn = row['settledCurrency'];
    final currency = row['currency'];
    return PayoutRow(
      id: '${row['id']}',
      amount: n(row['payoutAmount']) - n(row['reversedAmount']),
      status: '${row['status'] ?? ''}',
      source: '${row['sourceType'] ?? ''}',
      createdAt: DateTime.tryParse('${row['createdAt']}')?.toLocal(),
      paidAt: DateTime.tryParse('${row['paidAt']}')?.toLocal(),
      eligibleAt: DateTime.tryParse('${row['eligibleAt']}')?.toLocal(),
      delayReason:
          row['delayReason'] is String ? row['delayReason'] as String : null,
      onHold: row['onHold'] == true,
      sent: row['status'] == 'paid' && sentIn is String && sent > 0
          ? (
              amount: sent,
              currency: sentIn,
              rate: n(row['payoutAmount']) / sent,
              from: currency is String ? currency : kBaseCurrency,
            )
          : null,
    );
  }

  final String id;

  /// What the person keeps: less what refunds took back after it was sent
  /// (api#928), as the totals count it.
  final num amount;

  /// `pending`, `paid` or `failed`.
  final String status;

  /// What it was for, as the API names it (`event_venue_transaction`, ...).
  final String source;
  final DateTime? createdAt;
  final DateTime? paidAt;
  final DateTime? eligibleAt;
  final String? delayReason;
  final bool onHold;

  /// What it was really sent as, when that is another currency. The rate says
  /// how much of the payout's own currency (`from`) one unit of it was.
  /// Null when nothing was converted.
  final ({num amount, String currency, num rate, String from})? sent;

  @override
  List<Object?> get props => [
        id,
        amount,
        status,
        source,
        createdAt,
        paidAt,
        eligibleAt,
        delayReason,
        onHold,
        sent,
      ];
}

/// Gear and service bookings that can become payouts once the API says they
/// are eligible. This model never derives an eligibility date or delay.
class UpcomingPayout extends Equatable {
  const UpcomingPayout({
    required this.kind,
    required this.bookingId,
    required this.name,
    required this.amount,
    required this.currency,
    required this.endsAt,
    this.eligibleAt,
    this.delayReason,
  });

  static UpcomingPayout? tryParse(Object? row) {
    if (row is! Map || row['bookingId'] == null) return null;
    final kind = row['kind'];
    if (kind != 'asset' && kind != 'service') return null;
    num n(Object? value) => value is num ? value : num.tryParse('$value') ?? 0;
    final name = row['name'];
    final currency = row['currency'];
    return UpcomingPayout(
      kind: kind as String,
      bookingId: '${row['bookingId']}',
      name: name is String ? name : '',
      amount: n(row['amount']),
      currency: currency is String ? currency : kBaseCurrency,
      endsAt: DateTime.tryParse('${row['endsAt']}')?.toLocal(),
      eligibleAt: DateTime.tryParse('${row['eligibleAt']}')?.toLocal(),
      delayReason:
          row['delayReason'] is String ? row['delayReason'] as String : null,
    );
  }

  final String kind;
  final String bookingId;
  final String name;
  final num amount;
  final String currency;
  final DateTime? endsAt;
  final DateTime? eligibleAt;
  final String? delayReason;

  @override
  List<Object?> get props => [
        kind,
        bookingId,
        name,
        amount,
        currency,
        endsAt,
        eligibleAt,
        delayReason,
      ];
}

class PayoutSummary extends Equatable {
  const PayoutSummary({
    this.totals = const PayoutTotals(),
    this.rows = const [],
  });

  /// Reads `{ data: [...], totals: { pending, paid } }`.
  factory PayoutSummary.fromJson(Object? body) {
    if (body is! Map) return const PayoutSummary();
    final totals = body['totals'];
    num n(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;
    final data = body['data'];
    return PayoutSummary(
      totals: totals is Map
          ? PayoutTotals(pending: n(totals['pending']), paid: n(totals['paid']))
          : const PayoutTotals(),
      rows: [
        if (data is List)
          for (final row in data)
            if (PayoutRow.tryParse(row) case final r?) r,
      ],
    );
  }

  final PayoutTotals totals;
  final List<PayoutRow> rows;

  @override
  List<Object?> get props => [totals, rows];
}

/// How far the person's payout account (Stripe) is set up.
class StripeStatus extends Equatable {
  const StripeStatus({
    this.hasAccount = false,
    this.onboardingComplete = false,
    this.payoutsEnabled = false,
  });

  /// Reads `{ data: { hasStripeAccount, ... } }`.
  factory StripeStatus.fromJson(Object? body) {
    final data =
        body is Map && body['data'] is Map ? body['data'] as Map : body;
    if (data is! Map) return const StripeStatus();
    return StripeStatus(
      hasAccount: data['hasStripeAccount'] == true,
      onboardingComplete: data['stripeOnboardingComplete'] == true,
      payoutsEnabled: data['stripePayoutsEnabled'] == true,
    );
  }

  final bool hasAccount;
  final bool onboardingComplete;

  /// They can be paid out.
  final bool payoutsEnabled;

  @override
  List<Object?> get props => [hasAccount, onboardingComplete, payoutsEnabled];
}

String? _firstImage(Object? images) {
  if (images is! List || images.isEmpty) return null;
  final first = images.first;
  final url = first is Map ? first['url'] : first;
  return url is String && url.isNotEmpty ? url : null;
}
