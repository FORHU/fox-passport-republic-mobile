import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/invited_events/invited_event.dart';
import 'package:flutter_template/shared/invited_events/invited_events_repository.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_box.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The events the person is a guest at, apart from the ones they booked
/// (mobile#738). Nothing while there are none or they are still loading.
class InvitedEventsSection extends ConsumerStatefulWidget {
  const InvitedEventsSection({required this.when, super.key});

  final InvitedWhen when;

  @override
  ConsumerState<InvitedEventsSection> createState() =>
      _InvitedEventsSectionState();
}

class _InvitedEventsSectionState extends ConsumerState<InvitedEventsSection> {
  bool _loadingMore = false;

  Future<void> _more() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    final failed = context.l10n.apiLoadFailed;
    try {
      await ref.read(invitedEventsProvider(widget.when).notifier).loadMore();
    } on Exception {
      if (mounted) showTopToast(context, failed);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _open(InvitedEvent event) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push(RouteNames.invitationByGuest(event.attendeeId!));
    // Answered there, or changed by the host meanwhile.
    container.invalidate(invitedEventsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final past = widget.when == InvitedWhen.past;
    final events = ref.watch(invitedEventsProvider(widget.when));
    final shown = events.value;
    if (shown == null && events.hasError && !past) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.invitedLoadFailed,
                style: AppTypography.body(size: 13, color: fox.muted),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(invitedEventsProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (shown == null || shown.items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: past ? 16 : 0, bottom: past ? 0 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EyebrowLabel(
              past ? l10n.invitedPastTitle : l10n.invitedTitle,
            ),
          ),
          for (final e in shown.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InvitedCard(
                event: e,
                past: past,
                onOpen: e.attendeeId == null || past
                    ? null
                    : () => unawaited(_open(e)),
              ),
            ),
          if (shown.hasMore)
            TextButton(
              onPressed: _loadingMore ? null : () => unawaited(_more()),
              child: Text(l10n.invitedShowMore),
            ),
        ],
      ),
    );
  }
}

class _InvitedCard extends StatelessWidget {
  const _InvitedCard({
    required this.event,
    required this.past,
    required this.onOpen,
  });

  final InvitedEvent event;
  final bool past;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final name = event.eventName ?? l10n.invitedUnnamed;
    final status = _status(l10n, fox);
    final note = switch (event.state) {
      InvitedState.awaitingHost => l10n.invitedAwaitingNote,
      InvitedState.hostDeclined => l10n.invitationApprovalDeclined,
      _ => null,
    };
    final where = [event.placeName, event.city].nonNulls.join(', ');
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brSection,
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            color: fox.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat.yMMMEd(
                            locale,
                          ).add_jm().format(event.startAt),
                          style: AppTypography.body(size: 13, color: fox.ink),
                        ),
                        if (where.isNotEmpty)
                          Text(
                            where,
                            style: AppTypography.body(
                              size: 13,
                              color: fox.muted,
                            ),
                          ),
                        if (event.hostFirstName case final host?)
                          Text(
                            l10n.invitationInvitedBy(host),
                            style: AppTypography.body(
                              size: 13,
                              color: fox.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onOpen != null)
                    Icon(Icons.chevron_right_rounded, color: fox.faint),
                ],
              ),
              if (status != null) ...[
                const SizedBox(height: 10),
                StatusChip(label: status.$1, colors: status.$2),
              ],
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(
                  note,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
              ],
              if (event.canAnswer &&
                  event.state == InvitedState.invited &&
                  onOpen != null) ...[
                const SizedBox(height: 12),
                FoxButton(label: l10n.invitedAnswer, onPressed: onOpen),
              ] else if (event.showsQrAt(DateTime.now())) ...[
                const SizedBox(height: 12),
                FoxButton(
                  label: l10n.invitedShowQr,
                  icon: Icons.qr_code_2_rounded,
                  onPressed: () => unawaited(showGuestQr(context)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  (String, FoxPair)? _status(AppLocalizations l10n, FoxColors fox) =>
      switch (event.state) {
        InvitedState.invited => past
            ? (l10n.invitedPastNoAnswer, fox.statusCancelled)
            : (l10n.invitedWaiting, fox.statusPending),
        InvitedState.going => past
            ? (l10n.invitedPastYes, fox.statusAttended)
            : (l10n.invitationYoureGoing, fox.statusLive),
        InvitedState.declined => (
            past ? l10n.invitedPastNo : l10n.invitedDeclined,
            fox.statusCancelled,
          ),
        InvitedState.checkedIn => (l10n.invitedCheckedIn, fox.statusAttended),
        InvitedState.awaitingHost => (
            l10n.invitedAwaitingHost,
            fox.statusPending,
          ),
        InvitedState.hostDeclined => (
            l10n.invitedHostDeclined,
            fox.statusCancelled,
          ),
        InvitedState.cancelled => (l10n.invitedCancelled, fox.statusCancelled),
        InvitedState.unknown => null,
      };
}

/// The guest's QR, held up at the door.
Future<void> showGuestQr(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.fox.ground,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: SizedBox(width: double.infinity, child: GuestQrPass()),
        ),
      ),
    );
