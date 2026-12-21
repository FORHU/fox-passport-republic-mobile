import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/reschedule_preview.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// The host moves a booked event: picks a new start, sees which Suppliers
/// are free then, and proposes it. The event keeps its length and price; the
/// citizen accepts or declines. True once proposed.
Future<bool> showRescheduleSheet(
  BuildContext context, {
  required String eventId,
  DateTime? currentStart,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _RescheduleSheet(eventId: eventId, currentStart: currentStart),
    ) ??
    false;

class _RescheduleSheet extends ConsumerStatefulWidget {
  const _RescheduleSheet({required this.eventId, this.currentStart});

  final String eventId;
  final DateTime? currentStart;

  @override
  ConsumerState<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends ConsumerState<_RescheduleSheet> {
  final _note = TextEditingController();
  DateTime? _start;
  ReschedulePreview? _preview;
  bool _checking = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final base = widget.currentStart ?? now;
    final day = await showDatePicker(
      context: context,
      initialDate: _start ?? (base.isAfter(now) ? base : now),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start ?? base),
    );
    if (time == null || !mounted) return;
    final start =
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    setState(() {
      _start = start;
      _preview = null;
      _error = null;
      _checking = true;
    });
    final failed = context.l10n.rescheduleCheckFailed;
    try {
      final preview = await ref
          .read(spacesRepositoryProvider)
          .previewReschedule(widget.eventId, start);
      if (mounted && _start == start) setState(() => _preview = preview);
    } on AppException catch (e) {
      if (mounted && _start == start) setState(() => _error = e.message);
    } on Object {
      if (mounted && _start == start) setState(() => _error = failed);
    } finally {
      if (mounted && _start == start) setState(() => _checking = false);
    }
  }

  Future<void> _send() async {
    final start = _start;
    if (start == null) return;
    final failed = context.l10n.rescheduleSendFailed;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(spacesRepositoryProvider)
          .proposeReschedule(widget.eventId, start, note: _note.text);
      if (mounted) Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Object {
      if (mounted) setState(() => _error = failed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final preview = _preview;
    final canSend = preview != null && preview.available && !_sending;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          key: const Key('reschedule-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.rescheduleTitle,
              style: AppTypography.display(size: 20, color: fox.ink),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.rescheduleBody,
              style: AppTypography.body(color: fox.muted, size: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('reschedule-pick'),
              onPressed: _sending ? null : _pick,
              icon: const Icon(Icons.edit_calendar_outlined),
              label: Text(
                _start == null
                    ? l10n.reschedulePick
                    : DateFormat.yMMMEd(locale).add_jm().format(_start!),
              ),
            ),
            if (_checking) ...[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
            if (preview != null) ...[
              const SizedBox(height: 12),
              for (final line in preview.lines)
                Row(
                  children: [
                    Icon(
                      line.free
                          ? Icons.check_circle_outline
                          : Icons.event_busy_outlined,
                      size: 18,
                      color: line.free ? fox.success : fox.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(line.name)),
                    Text(
                      line.free
                          ? (line.reconfirm
                              ? l10n.rescheduleFreeReconfirm
                              : l10n.rescheduleFree)
                          : l10n.rescheduleBusy,
                      style: AppTypography.body(color: fox.muted, size: 13),
                    ),
                  ],
                ),
              if (preview.skipped.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.rescheduleSkipped(preview.skipped.join(', ')),
                    style: AppTypography.body(color: fox.muted, size: 13),
                  ),
                ),
              if (!preview.available)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.rescheduleNotFree,
                    key: const Key('reschedule-not-free'),
                    style: AppTypography.body(color: fox.danger, size: 13),
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('reschedule-note'),
                controller: _note,
                maxLines: 2,
                decoration: InputDecoration(hintText: l10n.rescheduleNote),
              ),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: AppTypography.body(color: fox.danger, size: 13),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('reschedule-send'),
              onPressed: canSend ? _send : null,
              child: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.rescheduleSend),
            ),
          ],
        ),
      ),
    );
  }
}
