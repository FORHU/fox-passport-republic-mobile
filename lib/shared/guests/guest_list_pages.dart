import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';
import 'package:flutter_template/shared/guests/add_guest_sheet.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/guests/invitation_claims.dart';
import 'package:flutter_template/shared/guests/public_people_section.dart';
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

  /// Guests whose invitation is being sent again.
  final _resending = <String>{};

  bool _locking = false;

  /// Closes the list, or opens it again, once the person confirms.
  Future<void> _setLocked({required bool locked}) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(locked ? l10n.guestsCloseTitle : l10n.guestsReopenTitle),
        content: Text(locked ? l10n.guestsCloseBody : l10n.guestsReopenBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.messageCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(locked ? l10n.guestsClose : l10n.guestsReopen),
          ),
        ],
      ),
    );
    if (sure != true || !mounted || _locking) return;
    setState(() => _locking = true);
    final failed = await ref
        .read(bookingGuestsProvider(widget.bookingId).notifier)
        .setLocked(locked: locked);
    if (!mounted) return;
    setState(() => _locking = false);
    if (failed != null) {
      showTopToast(context, failed.isEmpty ? l10n.guestsLockFailed : failed);
    }
  }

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

  /// Sends a guest their invitation again (mobile#569).
  Future<void> _resend(Guest guest) async {
    final id = guest.id;
    if (id == null || !_resending.add(id)) return;
    setState(() {});
    final failed = await ref
        .read(bookingGuestsProvider(widget.bookingId).notifier)
        .resend(guest);
    if (!mounted) return;
    setState(() => _resending.remove(id));
    final l10n = context.l10n;
    showTopToast(
      context,
      failed == null
          ? l10n.guestsSentAgain(guest.firstName)
          : failed.isEmpty
              ? l10n.guestsSendAgainFailed
              : failed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = bookingGuestsProvider(widget.bookingId);
    final async = ref.watch(provider);
    final list = async.value;
    final unsaved = ref.watch(
      unsavedGuestsProvider.select((all) => all.containsKey(widget.bookingId)),
    );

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
          : !list.isMine
              ? _HostGuestList(list: list)
              : _OwnGuestList(
                  bookingId: widget.bookingId,
                  list: list,
                  builder: (invited, joined) => _GuestList(
                    guests: invited,
                    // People who joined take places too (api#566).
                    capacity: list.capacity - joined.length,
                    canEdit: list.canEdit,
                    canRemove: list.canRemove,
                    canResend: list.open,
                    note: !list.locked && !list.ended
                        ? null
                        : list.canLock
                            ? l10n.guestsLockedByYou
                            : l10n.guestsLocked,
                    lock: !list.canLock || (!list.locked && list.guests.isEmpty)
                        ? null
                        : _LockButton(
                            locked: list.locked,
                            busy: _locking,
                            unsaved: unsaved,
                            onTap: () =>
                                unawaited(_setLocked(locked: !list.locked)),
                          ),
                    busy: {..._removing},
                    resending: {..._resending},
                    onResend: (i) => unawaited(_resend(invited[i])),
                    notice: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InvitationClaimsSection(bookingId: widget.bookingId),
                        DoorTeamSection(team: list.doorTeam),
                        PublicPeopleSection(
                          bookingId: widget.bookingId,
                          joined: joined,
                        ),
                        UnsavedGuestsNotice(bookingId: widget.bookingId),
                      ],
                    ),
                    onAdd: ref.read(provider.notifier).add,
                    onRemove: (i) => unawaited(_remove(invited[i])),
                  ),
                ),
    );
  }
}

/// Splits the citizen's own list into the people they added and the people
/// who joined from the public list (mobile#570).
class _OwnGuestList extends StatelessWidget {
  const _OwnGuestList({
    required this.bookingId,
    required this.list,
    required this.builder,
  });

  final String bookingId;
  final BookingGuests list;
  final Widget Function(List<Guest> invited, List<Guest> joined) builder;

  @override
  Widget build(BuildContext context) => builder(
        [
          for (final g in list.guests)
            if (!g.joined) g,
        ],
        [
          for (final g in list.guests)
            if (g.joined) g,
        ],
      );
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
    this.onResend,
    this.resending = const {},
    this.canEdit = true,
    this.canRemove = true,
    this.canResend = true,
    this.note,
    this.notice,
    this.lock,
    this.busy = const {},
  });

  final List<Guest> guests;
  final int capacity;
  final Future<String?> Function(Guest guest) onAdd;
  final ValueChanged<int> onRemove;

  /// Sends the invitation of the guest at this index again; null when the
  /// booker can't.
  final ValueChanged<int>? onResend;

  /// The ids of guests whose invitation is going out again.
  final Set<String> resending;
  final bool canEdit;

  /// Shows the remove button, when the list can be edited at all.
  final bool canRemove;

  /// A new invitation is only sent while the event is to come.
  final bool canResend;
  final String? note;
  final Widget? notice;

  /// Closes the list, or opens it again.
  final Widget? lock;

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
                    onRemove: canEdit && canRemove ? () => onRemove(i) : null,
                    onResend:
                        onResend != null && canResend && guest.awaitsAnswer
                            ? () => onResend!(i)
                            : null,
                    resending: resending.contains(guest.id),
                    showStatus: onResend != null,
                  ),
                ],
              ],
            ),
          ),
        if (lock != null) ...[const SizedBox(height: 24), lock!],
      ],
    );
  }
}

/// Closes the list, or opens it again. Off while some guests aren't saved:
/// they would be left out.
class _LockButton extends StatelessWidget {
  const _LockButton({
    required this.locked,
    required this.busy,
    required this.unsaved,
    required this.onTap,
  });

  final bool locked;
  final bool busy;
  final bool unsaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final waits = unsaved && !locked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: OutlinedButton.icon(
            onPressed: busy || waits ? null : onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderStrong),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
            ),
            icon: Icon(
              locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              size: 18,
            ),
            label: Text(
              locked ? l10n.guestsReopen : l10n.guestsClose,
              style: AppTypography.display(
                size: 15,
                color:
                    busy || waits ? AppColors.textMuted : AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          waits
              ? l10n.guestsSaveFirst
              : locked
                  ? l10n.guestsReopenHint
                  : l10n.guestsCloseHint,
          style: AppTypography.body(size: 12),
        ),
      ],
    );
  }
}

/// The list as the event's host sees it: who is coming once it is closed, and
/// never anyone's email.
class _HostGuestList extends StatelessWidget {
  const _HostGuestList({required this.list});

  final BookingGuests list;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.guestsHostTitle,
                style: AppTypography.display(size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.guestsOf(list.count, list.capacity).toUpperCase(),
              style: AppTypography.label(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!list.locked || list.guests.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              list.locked ? l10n.guestsEmpty : l10n.guestsHostOpen,
              textAlign: TextAlign.center,
              style: AppTypography.body(),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.brCard,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (final (i, guest) in list.guests.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  _GuestRow(
                    guest: guest,
                    busy: false,
                    onRemove: null,
                    forHost: true,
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
    this.onResend,
    this.resending = false,
    this.showStatus = false,
    this.forHost = false,
  });

  final Guest guest;
  final bool busy;

  /// Null when this person can't change the list.
  final VoidCallback? onRemove;

  /// Sends their invitation again; null unless they were invited and haven't
  /// answered (mobile#569).
  final VoidCallback? onResend;
  final bool resending;

  /// The booker's list says where each invited guest's answer stands.
  final bool showStatus;

  /// For the event's host: their answer, and no email.
  final bool forHost;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final line = !forHost
        ? guest.email
        : guest.checkedIn
            ? l10n.guestsCheckedIn
            : switch (guest.answer) {
                GuestAnswer.accepted => l10n.guestsComing,
                GuestAnswer.declined => l10n.guestsNotComing,
                GuestAnswer.pending => null,
              };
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
                if (line != null)
                  Text(line, style: AppTypography.body(size: 12)),
                if (showStatus && guest.invitedAt != null)
                  Text(
                    switch (guest.answer) {
                      GuestAnswer.accepted => guest.hasAccount
                          ? l10n.guestsComing
                          : l10n.guestsSaidYes,
                      GuestAnswer.declined => l10n.guestsNotComing,
                      GuestAnswer.pending => l10n.guestsWaiting,
                    },
                    style: AppTypography.body(
                      size: 12,
                      color: guest.answer == GuestAnswer.accepted &&
                              guest.hasAccount
                          ? AppColors.success
                          : AppColors.textMuted,
                    ),
                  ),
                if (onResend != null)
                  Semantics(
                    label: l10n.guestsSendAgainLabel(guest.name),
                    button: true,
                    child: TextButton(
                      onPressed: resending ? null : onResend,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        alignment: Alignment.centerLeft,
                      ),
                      child: Text(
                        l10n.guestsSendAgain,
                        style: AppTypography.display(
                          size: 13,
                          color: resending
                              ? AppColors.textMuted
                              : AppColors.accent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: l10n.guestsRemove(guest.name),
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
