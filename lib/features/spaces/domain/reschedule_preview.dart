/// What moving a booked event to a new start would mean: whether every
/// Supplier is free then, and which ones must confirm the new date.
class ReschedulePreview {
  const ReschedulePreview({
    required this.available,
    required this.lines,
    required this.skipped,
  });

  factory ReschedulePreview.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> rows(String key) => [
          for (final r in json[key] as List? ?? const [])
            if (r is Map) r.cast<String, dynamic>(),
        ];
    return ReschedulePreview(
      available: json['available'] == true,
      lines: [
        for (final r in rows('lines'))
          RescheduleLine(
            name: '${r['itemName'] ?? ''}',
            free: r['available'] == true,
            reconfirm: r['reconfirm'] == true,
          ),
      ],
      skipped: [for (final r in rows('skipped')) '${r['itemName'] ?? ''}'],
    );
  }

  /// Every Supplier that stays is free at the new time.
  final bool available;
  final List<RescheduleLine> lines;

  /// Suppliers already out of the event (declined or blocked); they don't
  /// move with it.
  final List<String> skipped;
}

class RescheduleLine {
  const RescheduleLine({
    required this.name,
    required this.free,
    required this.reconfirm,
  });

  final String name;
  final bool free;

  /// Not one of the host's partners, so they must confirm the new date.
  final bool reconfirm;
}
