import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/reviews/presentation/widgets/write_review_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/cancel_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/edit_request_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/replacement_proposal_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/event_chat/event_chat_card.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/screen/screen_brightness_boost.dart';
import 'package:flutter_template/shared/tickets/directions_link.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/ticket_panel.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// One booking: status, event, when, a QR code to scan at the door, and the
/// two things you do with a ticket (wallet, directions).
class TicketCard extends ConsumerWidget {
  const TicketCard({required this.ticket, super.key});

  final Ticket ticket;

  /// Only a live booking that has not started can be cancelled.
  bool get _canCancel =>
      !ticket.isSample &&
      (ticket.status == 'pending' || ticket.status == 'confirmed') &&
      ticket.startAt.isAfter(DateTime.now());

  /// A live booking that has not started keeps a guest list. Its page lets
  /// only the person who booked change it.
  bool get _hasGuestList => _canCancel;

  /// A live booking that has not finished can have a group chat with its
  /// guests; the card stays away when there is none.
  bool get _hasChat =>
      !ticket.isSample &&
      (ticket.status == 'pending' || ticket.status == 'confirmed') &&
      ticket.endAt.isAfter(DateTime.now());

  /// A live venue booking (not an event package) can ask for another date or
  /// head count. The API decides whether this particular booking allows it.
  bool get _canRequestChange => _canCancel && ticket.templateId == null;

  /// The door scans a confirmed booking that has not finished. A pending one
  /// is not valid yet, and a cancelled or past one must not look like it is.
  bool get _showQr =>
      ticket.isSample ||
      (ticket.status == 'confirmed' && ticket.endAt.isAfter(DateTime.now()));

  /// A live, upcoming event-package booking can lose a Supplier: the host's
  /// proposed replacement, or the deadline for one, is shown on it. A paid
  /// booking can too (a blocked day or a listing taken down).
  bool get _mayHaveProposal =>
      !ticket.isSample &&
      ticket.templateId != null &&
      (ticket.status == 'pending' || ticket.status == 'confirmed') &&
      ticket.startAt.isAfter(DateTime.now());

  /// A live booking still waiting to be confirmed has no QR yet; this says
  /// when it will, so the ticket does not look like it is missing one.
  bool get _showPendingQr =>
      !ticket.isSample &&
      ticket.status == 'pending' &&
      ticket.endAt.isAfter(DateTime.now());

  /// Directions are for a booking that is confirmed and still to come. Before
  /// that the exact place is not shared, so a pending booking says so instead.
  bool get _canDirections =>
      ticket.isSample ||
      (ticket.status == 'confirmed' && ticket.endAt.isAfter(DateTime.now()));

  /// A confirmed, upcoming booking of an event package can spend Tokens on the
  /// perks its host offers.
  bool get _canPerks =>
      !ticket.isSample &&
      ticket.templateId != null &&
      ticket.status == 'confirmed' &&
      ticket.endAt.isAfter(DateTime.now());

  /// A finished or cancelled booking that came from an event package can be
  /// booked again; a live one cannot (it is already booked).
  bool get _canRebook =>
      !ticket.isSample &&
      ticket.templateId != null &&
      !(ticket.endAt.isAfter(DateTime.now()) &&
          (ticket.status == 'pending' || ticket.status == 'confirmed'));

  /// Opens the same event package, where a new date and guests are chosen.
  void _rebook(BuildContext context) => unawaited(
        context.push(
          RouteNames.eventDetail,
          extra: CatalogItem(
            id: ticket.templateId!,
            kind: CatalogKind.events,
            title: ticket.eventName,
            city: ticket.city,
          ),
        ),
      );

  /// A booking that took place and has not been reviewed yet.
  bool get _canReview =>
      !ticket.isSample &&
      !ticket.hasReview &&
      (ticket.status == 'confirmed' || ticket.status == 'completed') &&
      ticket.endAt.isBefore(DateTime.now());

  /// A booking that took place and that the person already reviewed.
  bool get _isReviewed =>
      !ticket.isSample &&
      ticket.hasReview &&
      (ticket.status == 'confirmed' || ticket.status == 'completed') &&
      ticket.endAt.isBefore(DateTime.now());

  Future<void> _review(BuildContext context, WidgetRef ref) async {
    final posted = await showWriteReviewSheet(
      context,
      bookingId: ticket.id,
      title: ticket.eventName,
    );
    if (posted) ref.invalidate(pastTicketsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = ticket.dateLabel(locale);
    final doors = DateFormat.jm(locale).format(ticket.startAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketPanel(
          borderColor: AppColors.border,
          top: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _status(l10n, ticket.status).toUpperCase(),
                        style: AppTypography.label(
                          color: _statusColor(ticket.status),
                        ),
                      ),
                    ),
                    if (ticket.isSample) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.sampleTag.toUpperCase(),
                          textAlign: TextAlign.end,
                          style: AppTypography.label(),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  ticket.eventName,
                  style: AppTypography.display(size: 22),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _Fact(l10n.ticketDate, date)),
                    Expanded(child: _Fact(l10n.ticketDoors, doors)),
                    Expanded(
                      child: _Fact(
                        l10n.ticketGuests,
                        '${ticket.guestCount}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          bottom: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              children: [
                if (_showQr)
                  _Qr(ticket: ticket)
                else if (_showPendingQr)
                  const _PendingQr(),
                // Without a QR the code stays as a reference, except on a
                // cancelled booking, where it is no longer good for anything.
                if (ticket.ticketCode != null &&
                    (_showQr || ticket.status != 'cancelled')) ...[
                  if (_showQr || _showPendingQr) const SizedBox(height: 10),
                  Text(
                    ticket.ticketCode!,
                    style: AppTypography.label(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_mayHaveProposal) ReplacementProposalCard(bookingId: ticket.id),
        if (_hasChat) EventChatCard(bookingId: ticket.id),
        const SizedBox(height: 12),
        if (_canDirections)
          _Action(
            icon: Icons.location_on_outlined,
            label: l10n.ticketDirections,
            onTap: () => _directions(context),
          ),
        if (_canPerks) ...[
          const SizedBox(height: 8),
          _Action(
            icon: Icons.redeem_outlined,
            label: l10n.perkForThisEvent,
            onTap: () => unawaited(
              context.push(RouteNames.packagePerks(ticket.templateId!)),
            ),
          ),
        ],
        if (_hasGuestList) ...[
          if (_canDirections || _canPerks) const SizedBox(height: 8),
          _Action(
            icon: Icons.person_add_alt_1_outlined,
            label: l10n.guestsTitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookingGuestsPage(bookingId: ticket.id),
              ),
            ),
          ),
          if (_showPendingQr) const SizedBox(height: 8),
        ],
        if (_showPendingQr) ...[
          Text(
            l10n.ticketDirectionsAfterConfirm,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 12, color: AppColors.textMuted),
          ),
        ],
        if (_canReview || _isReviewed || _canRebook || _canRequestChange)
          const SizedBox(height: 12),
        if (_isReviewed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.ticketReviewed,
                  style: AppTypography.display(
                    size: 14,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        if (_canReview)
          TextButton.icon(
            onPressed: () => unawaited(_review(context, ref)),
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.star_outline_rounded),
            label: Text(l10n.reviewWrite),
          ),
        if (_canRebook)
          TextButton.icon(
            onPressed: () => _rebook(context),
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.ticketBookAgain),
          ),
        if (_canRequestChange)
          TextButton(
            onPressed: () => unawaited(showEditRequestSheet(context, ticket)),
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            child: Text(l10n.ticketRequestChange),
          ),
        if (_canCancel) ...[
          const SizedBox(height: 12),
          _CancelAction(
            label: l10n.ticketCancel,
            onTap: () => showCancelSheet(context, ticket),
          ),
        ],
      ],
    );
  }

  Future<void> _directions(BuildContext context) async {
    // The phone's own maps app does the navigation. If it will not open the
    // platform link, Google Maps in the browser is the fallback.
    final uri = directionsUri(
      ticket,
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (!opened) {
      try {
        opened = await launchUrl(
          googleDirectionsUri(ticket),
          mode: LaunchMode.externalApplication,
        );
      } on Object {
        opened = false;
      }
    }
    if (!opened && context.mounted) {
      showTopToast(context, context.l10n.comingSoonMap);
    }
  }

  static String _status(AppLocalizations l10n, String status) =>
      switch (status) {
        'confirmed' => l10n.ticketStatusConfirmed,
        'pending' => l10n.ticketStatusPending,
        'completed' => l10n.ticketStatusCompleted,
        'cancelled' => l10n.ticketStatusCancelled,
        _ => status,
      };

  static Color _statusColor(String status) => switch (status) {
        'confirmed' => AppColors.accent,
        'pending' => AppColors.warning,
        'cancelled' => AppColors.error,
        _ => AppColors.textSecondary,
      };
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypography.label()),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.display(size: 15),
        ),
      ],
    );
  }
}

/// Where the QR will be once the booking is confirmed.
class _PendingQr extends StatelessWidget {
  const _PendingQr();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 148,
          height: 148,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.qr_code_2_rounded,
            size: 72,
            color: AppColors.textFaint,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.l10n.ticketQrPending,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 13),
        ),
      ],
    );
  }
}

class _Qr extends StatelessWidget {
  const _Qr({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ticket.isSample || ticket.ticketCode == null
          ? const Icon(
              Icons.qr_code_2_rounded,
              size: 72,
              color: AppColors.onLightSurface,
            )
          // A dim screen is hard to scan at the door.
          : BrightWhileVisible(
              child: QrImageView(
                data: ticket.ticketCode!,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.lightSurface,
              ),
            ),
    );
  }
}

/// "Cancel booking": the same 48 px outlined button as the actions above it,
/// in the error colour, so it reads as a button and not as loose text.
class _CancelAction extends StatelessWidget {
  const _CancelAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.brMd,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.error.withValues(alpha: 0.6)),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.display(size: 14, color: AppColors.error),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.brMd,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
