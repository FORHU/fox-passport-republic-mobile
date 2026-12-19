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
    this.disputeReason,
    this.providerCancelReason,
  });

  factory ItemBookingRecord.fromJson(
    String kind,
    Map<String, dynamic> json,
  ) {
    final listing = (json[kind == 'asset' ? 'asset' : 'service'] as Map?)
            ?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final user = (json['user'] as Map?)?.cast<String, dynamic>();
    DateTime? date(Object? v) => DateTime.tryParse('$v')?.toLocal();
    String? text(Object? v) {
      final t = v is String ? v.trim() : '';
      return t.isEmpty ? null : t;
    }

    final start = date(json[kind == 'asset' ? 'startDate' : 'scheduledDate']);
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
      disputeReason: text(json['disputeReason']),
      providerCancelReason: text(json['providerCancelReason']),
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
  final String? disputeReason;
  final String? providerCancelReason;

  bool get isGear => kind == 'asset';

  /// Still running: it can be reported or cancelled by its Supplier.
  bool get isOpen =>
      !const {'completed', 'cancelled', 'disputed'}.contains(status);

  /// Paid and under way, so the citizen can say it arrived.
  bool get canConfirmArrival => status == 'confirmed' || status == 'active';
}
