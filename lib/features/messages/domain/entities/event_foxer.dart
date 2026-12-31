/// One of an event's Foxers, who can be in its Foxers-only side chats.
class EventFoxer {
  const EventFoxer({
    required this.id,
    required this.name,
    this.imgId,
    this.kinds = const [],
  });

  static List<EventFoxer> listFrom(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final p in raw)
        if (p is Map && p['id'] is String)
          EventFoxer(
            id: p['id'] as String,
            name: p['name'] as String? ?? '',
            imgId: p['imgId'] as String?,
            kinds: [
              for (final k in p['kinds'] as List? ?? const [])
                if (k is String) k,
            ],
          ),
    ];
  }

  final String id;
  final String name;
  final String? imgId;

  /// What they are on the event: organizer, team, venue, service or asset.
  final List<String> kinds;

  bool get isOrganizer => kinds.contains('organizer');
}
