import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A heads-up that the person already has something on the chosen days. It
/// never stops the booking.
class ScheduleConflictNote extends StatelessWidget {
  const ScheduleConflictNote(this.conflicts, {super.key});

  final List<ScheduleConflict> conflicts;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    String kind(String type) => switch (type) {
          'venue' => l10n.conflictVenue,
          'asset' => l10n.conflictGear,
          'service' => l10n.conflictService,
          _ => l10n.conflictEvent,
        };
    final names = [
      for (final c in conflicts.take(3))
        '${c.title.isEmpty ? kind(c.type) : c.title} (${kind(c.type)})',
    ].join(', ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.goldSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fox.goldLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_busy_outlined, size: 18, color: fox.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.conflictNote(
                conflicts.length,
                names,
                conflicts.length > 3 ? l10n.conflictAndMore : '',
              ),
              style: AppTypography.body(color: fox.ink, size: 13),
            ),
          ),
        ],
      ),
    );
  }
}
