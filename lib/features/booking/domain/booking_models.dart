import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:intl/intl.dart';

export 'package:flutter_template/shared/payments/payments_repository.dart'
    show PaymentCancelled, PaymentsUnavailable;

/// What the user has chosen so far in the venue booking flow.
class BookingSelection extends Equatable {
  const BookingSelection({
    required this.venue,
    this.date,
    this.endDate,
    this.guests = 1,
    this.notes = '',
    this.voucherCode = '',
    this.package,
    this.excluded = const {},
    this.startHour = defaultStartHour,
  });

  /// A package booking starts at 6 PM unless another time is picked, as the
  /// web books it.
  static const defaultStartHour = 18;

  /// How long a package booking runs. Packages have no length of their own
  /// yet (api#816); the web books 6 hours too.
  static const packageHours = 6;

  /// The start times offered for a package: every hour from 10 AM to 9 PM.
  static const startHours = [10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21];

  /// The hour a package booking starts, 0 to 23. Venue bookings take the
  /// whole day and ignore it.
  final int startHour;

  /// The venue being booked, or the event when [package] is set.
  final CatalogItem venue;

  /// Set when an event package is being booked rather than a venue.
  final EventPackage? package;

  /// Optional items of [package] the citizen left out.
  final Set<String> excluded;

  /// The first day booked, as a calendar date with no time of day.
  final DateTime? date;

  /// The last day booked when it runs over more than one day; null for one
  /// day. Always after [date].
  final DateTime? endDate;
  final int guests;
  final String notes;
  final String voucherCode;

  /// Guests beyond what the venue holds. They need the owner's approval.
  int get overCapacity {
    // An event has its own attendee limit and takes no over-capacity requests.
    if (package != null) return 0;
    final capacity = venue.capacity;
    if (capacity == null) return 0;
    return guests > capacity ? guests - capacity : 0;
  }

  bool get isOverCapacity => overCapacity > 0;

  /// The last day booked: [endDate], or [date] for a single day.
  DateTime? get lastDate => endDate ?? date;

  /// How many days the booking covers, both ends included.
  int get days {
    final first = date;
    final last = lastDate;
    if (first == null || last == null) return 1;
    final a = DateTime.utc(first.year, first.month, first.day);
    final b = DateTime.utc(last.year, last.month, last.day);
    return b.difference(a).inDays + 1;
  }

  /// From the first day's start to the last day's end, in the user's local
  /// time, as the web app sends it.
  DateTime? get startAt =>
      date == null ? null : DateTime(date!.year, date!.month, date!.day);

  DateTime? get endAt {
    final last = lastDate;
    return last == null
        ? null
        : DateTime(last.year, last.month, last.day, 23, 59, 59);
  }

  /// The days picked, for display: "Fri 20 Nov", or "Fri 20 – Sun 22 Nov".
  String? dateLabel(String locale, {bool withYear = false}) {
    final first = date;
    if (first == null) return null;
    final full = DateFormat(withYear ? 'EEE d MMM y' : 'EEE d MMM', locale);
    final last = endDate;
    if (last == null) return full.format(first);
    final sameMonth = first.year == last.year && first.month == last.month;
    final head = sameMonth
        ? DateFormat('EEE d', locale).format(first)
        : DateFormat('EEE d MMM', locale).format(first);
    return '$head – ${full.format(last)}';
  }

  /// [date] and [endDate] are always set together through [withDates], so
  /// a new first day never keeps an old last day.
  BookingSelection withDates(DateTime date, DateTime? endDate) =>
      BookingSelection(
        venue: venue,
        date: date,
        endDate: endDate,
        guests: guests,
        notes: notes,
        voucherCode: voucherCode,
        package: package,
        excluded: excluded,
        startHour: startHour,
      );

  /// The same selection starting at another hour.
  BookingSelection withStartHour(int hour) => BookingSelection(
        venue: venue,
        date: date,
        endDate: endDate,
        guests: guests,
        notes: notes,
        voucherCode: voucherCode,
        package: package,
        excluded: excluded,
        startHour: hour,
      );

  BookingSelection copyWith({
    DateTime? date,
    int? guests,
    String? notes,
    String? voucherCode,
  }) =>
      BookingSelection(
        venue: venue,
        date: date ?? this.date,
        endDate: date == null ? endDate : null,
        guests: guests ?? this.guests,
        notes: notes ?? this.notes,
        voucherCode: voucherCode ?? this.voucherCode,
        package: package,
        excluded: excluded,
        startHour: startHour,
      );

  @override
  List<Object?> get props => [
        venue,
        date,
        endDate,
        guests,
        notes,
        voucherCode,
        package,
        excluded,
        startHour,
      ];
}

/// The price of a booking as the API works it out. The app never computes the
/// service fee itself; [VenuePricing.estimate] exists only for sample venues.
class VenuePricing extends Equatable {
  const VenuePricing({
    required this.itemsTotal,
    required this.platformFeeAmount,
    required this.totalAmount,
    this.discountAmount = 0,
    this.needsApproval = false,
    this.extraGuests = 0,
    this.days = 1,
    this.isSample = false,
    this.breakdown,
    this.isQuote = false,
  });

  /// `GET …/price-preview`'s answer. An API from before quotes (api#850) sends
  /// no `periods`, and can't check a total on booking either.
  factory VenuePricing.fromJson(Map<String, dynamic> json, {int days = 1}) {
    return VenuePricing(
      itemsTotal: _amount(json['itemsTotal']),
      discountAmount: _amount(json['discountAmount']),
      platformFeeAmount: _amount(json['platformFeeAmount']),
      totalAmount: _amount(json['totalAmount']),
      needsApproval: json['needsApproval'] == true,
      extraGuests: _amount(json['extraGuests']).toInt(),
      days: days,
      isQuote: json['periods'] != null,
    );
  }

  /// The API's quote for a package over [days]. [breakdown] is the same stay
  /// worked out from the package page; its item lines are kept only while they
  /// still add up to what the API charges for them.
  factory VenuePricing.package(
    Map<String, dynamic> json, {
    required int days,
    QuoteBreakdown? breakdown,
  }) {
    final items =
        breakdown?.items.fold<num>(0, (sum, item) => sum + item.price) ?? 0;
    final agrees = (items - _amount(json['itemsTotal'])).abs() < 0.01;
    return VenuePricing(
      itemsTotal: _amount(json['subtotalAmount']),
      platformFeeAmount: _amount(json['platformFeeAmount']),
      totalAmount: _amount(json['totalAmount']),
      days: days,
      breakdown: breakdown == null || !agrees
          ? null
          : QuoteBreakdown(
              items: breakdown.items,
              commission: _amount(json['hostMarkupAmount']),
              commissionPct: breakdown.commissionPct,
              platformFee: _amount(json['platformFeeAmount']),
              processingFee: _amount(json['processingFeeAmount']),
              processingFeePct: breakdown.processingFeePct,
            ),
      isQuote: true,
    );
  }

  /// A stand-in for sample venues, flagged so the screen says so.
  factory VenuePricing.estimate({
    required num rate,
    required int guests,
    required int? capacity,
    int days = 1,
  }) {
    final items = rate * days;
    final fee = (items * 0.05).roundToDouble();
    return VenuePricing(
      itemsTotal: items,
      platformFeeAmount: fee,
      totalAmount: items + fee,
      needsApproval: capacity != null && guests > capacity,
      extraGuests: capacity == null ? 0 : (guests - capacity).clamp(0, guests),
      days: days,
      isSample: true,
    );
  }

  final num itemsTotal;
  final num discountAmount;
  final num platformFeeAmount;
  final num totalAmount;
  final bool needsApproval;
  final int extraGuests;
  final int days;
  final bool isSample;

  /// A package's price in parts, for every day booked: each item, the
  /// commission and the fees. Null for a venue, or when the API sent no
  /// breakdown.
  final QuoteBreakdown? breakdown;

  /// The API worked this out and will check it: booking sends [totalAmount]
  /// back, and is refused when the price has changed since (api#850).
  final bool isQuote;

  static num _amount(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;

  @override
  List<Object?> get props => [
        itemsTotal,
        discountAmount,
        platformFeeAmount,
        totalAmount,
        needsApproval,
        extraGuests,
        days,
        isSample,
        breakdown,
        isQuote,
      ];
}

/// Where a Supplier in a package stands on a booking.
enum SupplierAnswer { agreed, waiting, declined }

/// One Supplier's line on a package booking, from the booking's
/// `venueTransactions`, `serviceTransactions` and `assetTransactions`.
class SupplierReply extends Equatable {
  const SupplierReply({
    required this.name,
    required this.kind,
    required this.answer,
    this.deadline,
  });

  /// Every Supplier line of a booking row; cancelled lines are left out.
  static List<SupplierReply> listFrom(Map<dynamic, dynamic> booking) {
    const sources = [
      ('venueTransactions', 'venue', PackageItemKind.venue),
      ('serviceTransactions', 'service', PackageItemKind.service),
      ('assetTransactions', 'asset', PackageItemKind.gear),
    ];
    return [
      for (final (key, nested, kind) in sources)
        if (booking[key] case final List<dynamic> rows)
          for (final row in rows)
            if (row is Map)
              if (_answer(row['status']) case final answer?)
                SupplierReply(
                  name: (row[nested] is Map
                          ? (row[nested] as Map)['name']?.toString()
                          : null) ??
                      '',
                  kind: kind,
                  answer: answer,
                  deadline: answer == SupplierAnswer.waiting
                      ? DateTime.tryParse('${row['confirmationDeadline']}')
                          ?.toLocal()
                      : null,
                ),
    ];
  }

  /// `pending_provider_confirmation` waits for the Supplier (ADR 0010);
  /// `rejected` is a decline. Lines already in the package (`pending`) and
  /// confirmed ones (`approved`) have agreed. A cancelled line is not shown.
  static SupplierAnswer? _answer(Object? status) => switch ('$status') {
        'pending_provider_confirmation' => SupplierAnswer.waiting,
        'rejected' => SupplierAnswer.declined,
        'cancelled' => null,
        _ => SupplierAnswer.agreed,
      };

  final String name;
  final PackageItemKind kind;
  final SupplierAnswer answer;

  /// When a waiting Supplier must answer by.
  final DateTime? deadline;

  @override
  List<Object?> get props => [name, kind, answer, deadline];
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// A booking reference short enough to read out: a UUID becomes `#` and its
/// first eight characters in capitals; anything else is kept as it is.
String shortReference(String reference) {
  final value = reference.trim();
  if (!_uuid.hasMatch(value)) return value;
  return '#${value.substring(0, 8).toUpperCase()}';
}

/// A booking the API (or the sample path) created.
class BookingReceipt extends Equatable {
  const BookingReceipt({
    required this.id,
    required this.reference,
    required this.totalAmount,
    required this.currency,
    required this.needsApproval,
    this.isSample = false,
    this.awaitingSuppliers = 0,
    this.suppliers = const [],
  });

  final String id;

  /// The ticket code, or the booking's id when it has none.
  final String reference;

  /// [reference] as people read it (mobile#496): a ticket code as it is
  /// (`BKG-1A2B3C4D5E`), but a bare booking id, which an item booking falls
  /// back to, shortened to its first eight characters (`#B1132CA0`), as the
  /// web's admin does. Display only: the full id stays the record.
  String get shownReference => shortReference(reference);
  final num totalAmount;
  final String currency;

  /// True when the owner has to approve before payment.
  final bool needsApproval;
  final bool isSample;

  /// Package Suppliers asked first (API ADR 0010): the booking can be paid
  /// once every one of them has confirmed.
  final int awaitingSuppliers;

  /// Each Supplier and their answer, when the booking's detail loaded.
  final List<SupplierReply> suppliers;

  @override
  List<Object?> get props => [
        id,
        reference,
        totalAmount,
        currency,
        needsApproval,
        isSample,
        awaitingSuppliers,
        suppliers,
      ];
}
