/// What a change to a booking costs, as the API quotes it (api#851). What was
/// already booked keeps its price: only what is added is charged, and only
/// what is taken off is refunded.
class BookingChangePrice {
  const BookingChangePrice({
    required this.currency,
    required this.added,
    required this.addedFee,
    required this.refund,
    required this.refundPercent,
    required this.takesOff,
    required this.delta,
    required this.newTotal,
  });

  /// Null when [json] isn't a quote (a request made before they were stored).
  static BookingChangePrice? fromJson(Object? json) {
    if (json is! Map) return null;
    final added = json['added'];
    final removed = json['removed'];
    if (added is! Map || removed is! Map) return null;
    num money(Object? v) => num.tryParse('$v') ?? 0;
    final lines = json['lines'];
    return BookingChangePrice(
      currency: '${json['currency'] ?? 'PHP'}',
      added: money(added['itemsAmount']),
      addedFee: money(added['platformFeeAmount']),
      refund: money(removed['totalAmount']),
      refundPercent: money(removed['refundPercent']),
      takesOff: lines is List &&
          lines.any((l) => l is Map && l['kind'] == 'reduction'),
      delta: money(json['priceDelta']),
      newTotal: money(json['newTotal']),
    );
  }

  final String currency;

  /// Bought now, before the service fee on it.
  final num added;
  final num addedFee;

  /// Given back, after the cancellation policy.
  final num refund;
  final num refundPercent;

  /// Something is taken off, even if the policy gives nothing back for it.
  final bool takesOff;

  /// Paid when positive, refunded when negative.
  final num delta;
  final num newTotal;
}

/// The last day a booking ending at [end] covers: one that ends at midnight
/// ends with the day before it.
DateTime lastDayBefore(DateTime end) =>
    end.hour == 0 && end.minute == 0 && end.second == 0
        ? DateTime(end.year, end.month, end.day - 1)
        : end;

/// A request to change a booking (its guests, quantity or dates), and where
/// the venue has got to with it.
class EditRequest {
  const EditRequest({
    required this.id,
    required this.status,
    required this.currentTotal,
    required this.proposedTotal,
    this.proposedGuests,
    this.proposedQuantity,
    this.proposedStart,
    this.proposedEnd,
    this.reason,
    this.declineReason,
    this.canWithdraw = false,
    this.canApprove = false,
    this.deltaClientSecret,
    this.applied = false,
    this.expiresAt,
    this.price,
  });

  factory EditRequest.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) => DateTime.tryParse('${json[key]}')?.toLocal();
    num money(String key) => num.tryParse('${json[key]}') ?? 0;
    String? text(String key) {
      final v = (json[key] as String?)?.trim();
      return v == null || v.isEmpty ? null : v;
    }

    return EditRequest(
      id: '${json['id']}',
      status: '${json['status']}',
      currentTotal: money('currentTotalAmount'),
      proposedTotal: money('proposedTotalAmount'),
      proposedGuests: (json['proposedGuestCount'] as num?)?.toInt(),
      proposedQuantity: (json['proposedQuantity'] as num?)?.toInt(),
      proposedStart: date('proposedStartDate'),
      proposedEnd: date('proposedEndDate'),
      reason: text('reason'),
      declineReason: text('declineReason'),
      canWithdraw: json['canWithdraw'] == true,
      canApprove: json['canApprove'] == true,
      deltaClientSecret: text('deltaClientSecret'),
      applied: json['appliedAt'] != null,
      expiresAt: date('expiresAt'),
      price: BookingChangePrice.fromJson(json['priceQuote']),
    );
  }

  final String id;

  /// `pending`, `approved`, `declined`, `withdrawn` or `expired`.
  final String status;
  final num currentTotal;
  final num proposedTotal;
  final int? proposedGuests;

  /// Units of gear.
  final int? proposedQuantity;
  final DateTime? proposedStart;
  final DateTime? proposedEnd;
  final String? reason;
  final String? declineReason;
  final bool canWithdraw;

  /// The signed-in person is the host who answers it.
  final bool canApprove;

  /// For the citizen, while the difference is still to pay: the payment
  /// Stripe takes it with.
  final String? deltaClientSecret;

  /// The change has taken effect on the booking.
  final bool applied;

  /// It can still change the booking, or has: its new total means something.
  bool get isOpenOrApproved => isPending || status == 'approved';

  /// When it ends if it isn't answered, or its difference paid, by then.
  final DateTime? expiresAt;

  /// The price it was asked for at; null from an API without quotes.
  final BookingChangePrice? price;

  bool get isPending => status == 'pending';

  /// Approved, but the price went up and the difference is still unpaid.
  bool get awaitsPayment =>
      status == 'approved' && !applied && proposedTotal > currentTotal;
}

/// What a venue's owner sees of the booking a change is asked on.
class ChangedBooking {
  const ChangedBooking({
    required this.eventName,
    this.start,
    this.end,
    this.guests,
    this.citizenName,
  });

  factory ChangedBooking.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) => DateTime.tryParse('${json[key]}')?.toLocal();
    String? nameOf(Object? who) => switch (who) {
          {'name': final String name} when name.trim().isNotEmpty =>
            name.trim(),
          _ => null,
        };
    return ChangedBooking(
      eventName: nameOf(json['event']) ?? '',
      start: date('startAt'),
      end: date('endAt'),
      guests: (json['guestCount'] as num?)?.toInt(),
      citizenName: nameOf(json['user']),
    );
  }

  final String eventName;
  final DateTime? start;
  final DateTime? end;
  final int? guests;
  final String? citizenName;
}
