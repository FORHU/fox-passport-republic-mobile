/// A gear or service booking as the API returns it, seen by the citizen who
/// booked it or the Supplier whose listing it is.
class ItemBookingRecord {
  const ItemBookingRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.start,
    required this.end,
    required this.status,
    required this.total,
    required this.currency,
    required this.userId,
    required this.ownerId,
    this.citizenName,
    this.photoUrl,
    this.ownerName,
    this.delivery = false,
    this.place,
    this.note,
    this.disputeReason,
    this.providerCancelReason,
    this.cancellationTerms = const ItemCancellationTerms(
      name: null,
      rules: [],
      hasSnapshot: false,
    ),
    this.refund,
    this.reviewed = false,
    this.sessions = const [],
  });

  factory ItemBookingRecord.fromJson(String kind, Map<String, dynamic> json) {
    final listing = (json[kind == 'asset' ? 'asset' : 'service'] as Map?)
            ?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final user = (json['user'] as Map?)?.cast<String, dynamic>();
    final snapshot = json['cancellationPolicySnapshot'];
    final hasSnapshot = snapshot is Map;
    final policy =
        (hasSnapshot ? snapshot : listing['cancellationPolicy']) as Map?;
    final policyMap = policy?.cast<String, dynamic>();
    final rules = policyMap?['rules'];
    final refunds = json['refunds'];
    DateTime? date(Object? v) => DateTime.tryParse('$v')?.toLocal();
    String? text(Object? v) {
      final t = v is String ? v.trim() : '';
      return t.isEmpty ? null : t;
    }

    final start = date(json[kind == 'asset' ? 'startDate' : 'scheduledDate']);
    final images = listing['images'];
    final firstImage =
        images is List && images.isNotEmpty ? images.first : null;
    final owner = (listing['owner'] as Map?)?.cast<String, dynamic>();
    // Gear is picked up in the listing's city or delivered to the citizen;
    // a service happens where the citizen said.
    final delivery = kind == 'asset' && json['fulfillmentType'] == 'delivery';
    final place = kind == 'asset'
        ? (delivery ? text(json['deliveryAddress']) : text(listing['city']))
        : text(json['location']);
    return ItemBookingRecord(
      id: '${json['id']}',
      kind: kind,
      title: text(listing['name']) ?? '',
      start: start ?? DateTime.now(),
      end: date(json['endDate']) ?? start ?? DateTime.now(),
      status: '${json['status'] ?? ''}',
      total: num.tryParse('${json['totalAmount']}') ?? 0,
      currency: text(listing['currency']) ?? 'PHP',
      userId: '${json['userId'] ?? user?['id'] ?? ''}',
      ownerId: '${listing['ownerId'] ?? ''}',
      citizenName: text(user?['name']),
      photoUrl: text(firstImage is Map ? firstImage['url'] : firstImage),
      ownerName: text(owner?['name']),
      delivery: delivery,
      place: place,
      note: text(json['notes']),
      disputeReason: text(json['disputeReason']),
      providerCancelReason: text(json['providerCancelReason']),
      cancellationTerms: ItemCancellationTerms(
        name: text(policyMap?['name']),
        rules: [
          if (rules is List)
            for (final rule in rules)
              if (rule is Map)
                ItemCancellationRule.fromJson(rule.cast<String, dynamic>()),
        ],
        hasSnapshot: hasSnapshot,
      ),
      refund:
          refunds is List ? ItemBookingRefund.ofCancellation(refunds) : null,
      reviewed: json['review'] is Map,
      sessions: [
        if (json['sessions'] case final List<Object?> list)
          for (final s in list)
            if (s is Map)
              if ((date(s['startAt']), date(s['endAt']))
                  case (final DateTime start, final DateTime end))
                BookedSession(start: start, end: end),
      ],
    );
  }

  final String id;

  /// `asset` (gear) or `service`.
  final String kind;
  final String title;
  final DateTime start;
  final DateTime end;

  /// `pending`, `confirmed`, `active`, `completed`, `cancelled` or `disputed`.
  final String status;
  final num total;
  final String currency;
  final String userId;
  final String ownerId;
  final String? citizenName;

  /// The listing's first photo, when it has one.
  final String? photoUrl;

  /// The Provider's name, as their profile shows it.
  final String? ownerName;

  /// Gear brought to the citizen, rather than picked up.
  final bool delivery;

  /// Where it happens: the delivery address, the city gear is picked up in,
  /// or where a service takes place. Null when the API has none.
  final String? place;

  /// What the citizen told the Provider when booking.
  final String? note;
  final String? disputeReason;
  final String? providerCancelReason;
  final ItemCancellationTerms cancellationTerms;

  /// What cancelling gave back. Only a single booking's read carries it, not
  /// the lists.
  final ItemBookingRefund? refund;

  bool get isGear => kind == 'asset';

  /// Still running: it can be reported or cancelled by its Supplier.
  bool get isOpen =>
      !const {'completed', 'cancelled', 'disputed'}.contains(status);

  /// Still open and not over yet, so the citizen can cancel it. Once its
  /// last day has passed the API refuses (api#894): Report a problem is the
  /// way then.
  bool canCitizenCancel({DateTime? now}) =>
      isOpen && end.isAfter(now ?? DateTime.now());

  /// Paid and not yet said to have arrived, so the citizen can say it did.
  /// Saying so makes it `active`, and the API takes it only once
  /// (`ARRIVABLE_STATUSES`): an active booking no longer offers it.
  bool get canConfirmArrival => status == 'confirmed';

  /// Paid, and either still to come or said to have arrived.
  bool get _paidAndOpen => status == 'confirmed' || status == 'active';

  /// The citizen has reviewed it (api#886).
  final bool reviewed;

  /// A service's separate sessions, in time order (api#857). Empty for gear
  /// and for a booking made before sessions existed: [start] to [end] is it.
  final List<BookedSession> sessions;

  /// Booked as more than one separate session.
  bool get hasSessions => sessions.length > 1;

  /// Over and not reviewed yet: the citizen said it arrived, or its last day
  /// has passed on a paid booking, as the API checks (api#886).
  bool canReview({DateTime? now}) =>
      !reviewed &&
      (status == 'completed' ||
          (_paidAndOpen && !end.isAfter(now ?? DateTime.now())));
}

/// One stretch of time a service booking reserves (api#857).
class BookedSession {
  const BookedSession({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

/// What the API recorded about money going back.
class ItemBookingRefund {
  const ItemBookingRefund({required this.status, required this.amount});

  /// Adds up a cancellation's refund rows: one per payment it came from, so a
  /// booking whose change was paid for on its own has two. What a change gave
  /// back earlier isn't part of it. A failed part is told first, then one still
  /// on its way. Null when nothing was recorded.
  static ItemBookingRefund? ofCancellation(List<dynamic> rows) {
    final parts = [
      for (final row in rows)
        if (row is Map && row['editRequestId'] == null)
          (
            status: '${row['status']}',
            amount: num.tryParse('${row['amount']}') ?? 0,
          ),
    ];
    if (parts.isEmpty) return null;
    num sum(Iterable<({String status, num amount})> of) =>
        of.fold(0, (total, part) => total + part.amount);
    final failed = parts.where((p) => p.status == 'failed');
    if (failed.isNotEmpty) {
      return ItemBookingRefund(status: 'failed', amount: sum(failed));
    }
    final settled = parts.every((p) => p.status == 'succeeded');
    return ItemBookingRefund(
      status: settled ? 'succeeded' : 'pending',
      amount: sum(parts),
    );
  }

  /// `pending`, `succeeded` or `failed`.
  final String status;
  final num amount;
}

/// The agreed cancellation terms, or the live listing policy for older rows.
class ItemCancellationTerms {
  const ItemCancellationTerms({
    required this.name,
    required this.rules,
    required this.hasSnapshot,
  });

  final String? name;
  final List<ItemCancellationRule> rules;

  /// An empty snapshot means the customer explicitly agreed to no policy.
  /// False means the API uses the current listing policy for a legacy booking.
  final bool hasSnapshot;

  bool get hasNoPolicy => rules.isEmpty;
}

class ItemCancellationRule {
  const ItemCancellationRule({
    required this.hoursBeforeEvent,
    required this.refundPercent,
  });

  factory ItemCancellationRule.fromJson(Map<String, dynamic> json) =>
      ItemCancellationRule(
        hoursBeforeEvent: num.tryParse('${json['hoursBeforeEvent']}') ?? 0,
        refundPercent: num.tryParse('${json['refundPercent']}') ?? 0,
      );

  final num hoursBeforeEvent;
  final num refundPercent;
}
