/// Where a booked event stands when a Supplier dropped out (the answer of
/// `GET /event-transactions/booking/:id/replacement`): which items need
/// replacing, by when, and whether cancelling now refunds in full.
class ReplacementStatus {
  const ReplacementStatus({
    required this.items,
    this.replaceBy,
    this.fullRefund = false,
    this.awaitingConfirmation = 0,
    this.unpaid = false,
    this.totalAmount = 0,
  });

  factory ReplacementStatus.fromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    return ReplacementStatus(
      items: [
        if (raw is List)
          for (final i in raw)
            if (i is Map)
              ReplacementItem(
                itemName: '${i['itemName'] ?? ''}',
                pendingProposalId: i['pendingProposalId'] is String
                    ? i['pendingProposalId'] as String
                    : null,
              ),
      ],
      replaceBy: DateTime.tryParse('${json['replaceBy']}')?.toLocal(),
      fullRefund: json['fullRefund'] == true,
      awaitingConfirmation:
          (json['awaitingConfirmation'] as num?)?.toInt() ?? 0,
      unpaid: json['unpaid'] == true,
      totalAmount: num.tryParse('${json['totalAmount']}') ?? 0,
    );
  }

  static const none = ReplacementStatus(items: []);

  final List<ReplacementItem> items;

  /// The earliest deadline; past it the citizen may cancel for a full refund.
  final DateTime? replaceBy;
  final bool fullRefund;

  /// Suppliers still to answer (asked first, a replacement, an added item).
  final int awaitingConfirmation;

  /// Not paid yet, and what it comes to.
  final bool unpaid;
  final num totalAmount;

  bool get needsReplacement => items.isNotEmpty;

  /// Unpaid with no Supplier left to answer: the citizen can pay now.
  bool get payable => unpaid && awaitingConfirmation == 0 && totalAmount > 0;

  /// A replacement the host proposed, waiting for the citizen's answer.
  bool get hasProposal => items.any((i) => i.pendingProposalId != null);
}

class ReplacementItem {
  const ReplacementItem({required this.itemName, this.pendingProposalId});

  final String itemName;
  final String? pendingProposalId;
}

/// Where one Supplier on a booking stands, for the citizen's list.
enum SupplierStanding { agreed, waiting, cantMakeIt }

/// One Supplier line of a booking, by the name of what it supplies.
class SupplierLine {
  const SupplierLine({required this.name, required this.standing});

  final String name;
  final SupplierStanding standing;

  /// The Supplier lines of a booking as `GET /bookings/:id` returns it.
  ///
  /// [needsReplacing] are the item names the replacement status gives: only
  /// those read as "can't make it". Any other declined line was replaced
  /// already (ADR 0010 keeps it declined), so it is left out, as are lines
  /// switched off or cancelled. Why a Supplier declined is not read: it is
  /// between the Event Foxer and that Supplier (api#476).
  static List<SupplierLine> fromBooking(
    Map<String, dynamic> booking,
    Set<String> needsReplacing,
  ) {
    const keys = [
      ('venueTransactions', 'venue'),
      ('serviceTransactions', 'service'),
      ('assetTransactions', 'asset'),
    ];
    final lines = <SupplierLine>[];
    for (final (key, item) in keys) {
      final rows = booking[key];
      if (rows is! List) continue;
      for (final row in rows) {
        if (row is! Map || row['included'] == false) continue;
        final listing = row[item];
        final name = listing is Map ? '${listing['name'] ?? ''}'.trim() : '';
        if (name.isEmpty) continue;
        final status = '${row['status']}';
        final standing = needsReplacing.contains(name)
            ? SupplierStanding.cantMakeIt
            : switch (status) {
                'pending_provider_confirmation' => SupplierStanding.waiting,
                'pending' || 'approved' => SupplierStanding.agreed,
                _ => null,
              };
        if (standing != null) {
          lines.add(SupplierLine(name: name, standing: standing));
        }
      }
    }
    return lines;
  }
}
