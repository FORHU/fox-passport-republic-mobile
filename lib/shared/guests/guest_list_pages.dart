import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/add_guest_sheet.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/guests/unsaved_guests_notice.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The guest list while booking: kept on the phone and reported through
/// [onChanged], as there is no booking to save it to yet.
class GuestDraftPage extends StatefulWidget {
  const GuestDraftPage({
    required this.guests,
    required this.capacity,
    required this.onChanged,
    super.key,
  });

  final List<Guest> guests;
  final int capacity;
  final ValueChanged<List<Guest>> onChanged;

  @override
  State<GuestDraftPage> createState() => _GuestDraftPageState();
}

class _GuestDraftPageState extends State<GuestDraftPage> {
  late List<Guest> _guests = [...widget.guests];

  void _set(List<Guest> guests) {
    setState(() => _guests = guests);
    widget.onChanged(guests);
  }

  @override
  Widget build(BuildContext context) {
    return _GuestListScaffold(
      body: _GuestList(
        guests: _guests,
        capacity: widget.capacity,
        onAdd: (guest) async {
          _set([..._guests, guest]);
          return null;
        },
        onRemove: (index) => _set([..._guests]..removeAt(index)),
      ),
    );
  }
}

/// A booking's guest list, saved as it changes. Only the person who booked can
/// change it, and only until it is closed.
class BookingGuestsPage extends ConsumerStatefulWidget {
  const BookingGuestsPage({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<BookingGuestsPage> createState() => _BookingGuestsPageState();
}

class _BookingGuestsPageState extends ConsumerState<BookingGuestsPage> {
  /// Guests being removed, so a second tap doesn't ask twice.
  final _removing = <String>{};

  Future<void> _remove(Guest guest) async {
    final id = guest.id;
    if (id == null || !_removing.add(id)) return;
    setState(() {});
    final failed = await ref
        .read(bookingGuestsProvider(widget.bookingId).notifier)
        .remove(guest);
    if (!mounted) return;
    setState(() => _removing.remove(id));
    if (failed != null) {
      showTopToast(
        context,
        failed.isEmpty ? context.l10n.guestsRemoveFailed : failed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = bookingGuestsProvider(widget.bookingId);
    final async = ref.watch(provider);
    final list = async.value;

    return _GuestListScaffold(
      body: list == null
          ? async.hasError
              ? AppStateView(
                  kind: AppStateKind.error,
                  title: l10n.guestsLoadFailed,
                  message: switch (async.error) {
                    final AppException e => e.message,
                    _ => null,
                  },
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(provider),
                )
              : const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                )
          : _GuestList(
              guests: list.guests,
              capacity: list.capacity,
              canEdit: list.canEdit,
              note: list.isMine && list.locked ? l10n.guestsLocked : null,
              busy: {..._removing},
              notice: UnsavedGuestsNotice(bookingId: widget.bookingId),
              onAdd: ref.read(provider.notifier).add,
              onRemove: (i) => unawaited(_remove(list.guests[i])),
            ),
    );
  }
}

class _GuestListScaffold extends StatelessWidget {
  const _GuestListScaffold({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        centerTitle: true,
        title: Text(
          context.l10n.guestsTitle,
          style: AppTypography.display(size: 15),
        ),
      ),
      body: SafeArea(child: body),
    );
  }
}

class _GuestList extends StatelessWidget {
  const _GuestList({
    required this.guests,
    required this.capacity,
    required this.onAdd,
    required this.onRemove,
    this.canEdit = true,
    this.note,
    this.notice,
    this.busy = const {},
  });

  final List<Guest> guests;
  final int capacity;
  final Future<String?> Function(Guest guest) onAdd;
  final ValueChanged<int> onRemove;
  final bool canEdit;
  final String? note;
  final Widget? notice;

  /// The ids of guests being removed.
  final Set<String> busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final room = capacity - guests.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.guestsYours,
                style: AppTypography.display(size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.guestsOf(guests.length, capacity).toUpperCase(),
              style: AppTypography.label(),
            ),
          ],
        ),
        if (notice != null) notice!,
        if (note != null) ...[
          const SizedBox(height: 12),
          Text(note!, style: AppTypography.body(color: AppColors.warning)),
        ],
        if (canEdit) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: room <= 0
                  ? null
                  : () => unawaited(
                        showAddGuestSheet(
                          context,
                          roomFor: room,
                          taken: {
                            for (final g in guests)
                              if (g.email != null) g.email!,
                          },
                          onAdd: onAdd,
                        ),
                      ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.borderStrong),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
              ),
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: Text(
                l10n.guestsAdd,
                style: AppTypography.display(
                  size: 15,
                  color:
                      room <= 0 ? AppColors.textMuted : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (room <= 0) ...[
            const SizedBox(height: 8),
            Text(
              l10n.guestsFull(capacity),
              style: AppTypography.body(size: 12),
            ),
          ],
        ],
        const SizedBox(height: 16),
        if (guests.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              l10n.guestsEmpty,
              textAlign: TextAlign.center,
              style: AppTypography.body(),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.only(left: 16, right: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.brCard,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (final (i, guest) in guests.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  _GuestRow(
                    guest: guest,
                    busy: busy.contains(guest.id),
                    onRemove: canEdit ? () => onRemove(i) : null,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _GuestRow extends StatelessWidget {
  const _GuestRow({
    required this.guest,
    required this.busy,
    required this.onRemove,
  });

  final Guest guest;
  final bool busy;

  /// Null when this person can't change the list.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surfaceRaised,
                shape: BoxShape.circle,
              ),
              child: Text(
                guest.initials,
                style: AppTypography.display(size: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(guest.name, style: AppTypography.display(size: 15)),
                if (guest.email != null)
                  Text(guest.email!, style: AppTypography.body(size: 12)),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: context.l10n.guestsRemove(guest.name),
              onPressed: busy ? null : onRemove,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
