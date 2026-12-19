import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/reviews/presentation/widgets/write_review_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/add_items_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/cancel_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/edit_request_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/replacement_proposal_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/event_chat/event_chat_card.dart';
import 'package:flutter_template/shared/event_chat/event_chat_repository.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_provider.dart';
import 'package:flutter_template/shared/screen/screen_brightness_boost.dart';
import 'package:flutter_template/shared/tickets/directions_link.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
  /// guests; the section stays away when there is none.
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
      // A venue booking still unpaid can wait on Suppliers it added too.
      (ticket.templateId != null || ticket.status == 'pending') &&
      (ticket.status == 'pending' || ticket.status == 'confirmed') &&
      ticket.startAt.isAfter(DateTime.now());

  /// An unpaid booking that has not started can still take gear and
  /// services (the web's "Add from marketplace").
  bool get _canAddItems =>
      !ticket.isSample &&
      ticket.status == 'pending' &&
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
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final date = ticket.dateLabel(locale);
    final doors = DateFormat.jm(locale).format(ticket.startAt);
    final upcoming = ticket.endAt.isAfter(DateTime.now());
    final showCode =
        ticket.ticketCode != null && (_showQr || ticket.status != 'cancelled');
    final manage = _canReview ||
        _isReviewed ||
        _canRebook ||
        _canRequestChange ||
        _canCancel;
    final chatId =
        _hasChat ? ref.watch(eventChatProvider(ticket.id)).asData?.value : null;

    // The board numbers its sections 01 to 05; a section with nothing in it
    // for this booking is left out and the numbers close up.
    var number = 0;
    String next() => (++number).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            StatusChip(
              label: statusLabel(l10n, ticket.status),
              colors: statusColors(fox, ticket.status),
            ),
            StatusChip(
              label: l10n.guestsCount(ticket.guestCount),
              colors: fox.statusDraft,
            ),
            if (ticket.isSample)
              StatusChip(label: l10n.sampleTag, colors: fox.statusDraft),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          ticket.eventName,
          style: AppTypography.display(size: 24, color: fox.ink),
        ),
        const SizedBox(height: 4),
        Text(
          '$date · $doors',
          style: AppTypography.body(color: fox.muted),
        ),
        const SizedBox(height: 16),
        if (_showQr || _showPendingQr || showCode)
          _Section(
            number: next(),
            title: l10n.bookingsYourPass,
            child: Column(
              children: [
                if (_showQr)
                  _Qr(ticket: ticket)
                else if (_showPendingQr)
                  const _PendingQr(),
                // Without a QR the code stays as a reference, except on a
                // cancelled booking, where it is no longer good for anything.
                if (showCode) ...[
                  if (_showQr || _showPendingQr) const SizedBox(height: 10),
                  Text(
                    ticket.ticketCode!,
                    style: AppTypography.label(color: fox.muted),
                  ),
                ],
                if (_showQr) ...[
                  const SizedBox(height: 10),
                  const _PersonalQrNote(),
                  const SizedBox(height: 6),
                  Text(
                    l10n.bookingsShowAtDoor(ticket.guestCount),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(size: 13, color: fox.muted),
                  ),
                ],
              ],
            ),
          ),
        if (_mayHaveProposal)
          ReplacementProposalCard(
            bookingId: ticket.id,
            hostId: ticket.hostId,
          ),
        if (_canAddItems)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              key: const Key('ticket-add-items'),
              onPressed: () => showAddItemsSheet(context, ticket.id),
              icon: const Icon(Icons.add),
              label: Text(l10n.addItemsTitle),
            ),
          ),
        if (upcoming && (_canDirections || _showPendingQr))
          _Section(
            number: next(),
            title: l10n.bookingsGettingThere,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ticket.city != null && ticket.city!.isNotEmpty) ...[
                  Text(
                    ticket.city!,
                    style: AppTypography.body(color: fox.ink),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_canDirections)
                  FoxButton(
                    label: l10n.ticketDirections,
                    icon: Icons.location_on_outlined,
                    onPressed: () =>
                        unawaited(openTicketDirections(context, ticket)),
                    expand: true,
                  )
                else
                  Text(
                    l10n.ticketDirectionsAfterConfirm,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
        if (_hasGuestList)
          _Section(
            number: next(),
            title: l10n.bookingsYourGroup,
            child: FoxButton(
              label: l10n.guestsTitle,
              icon: Icons.person_add_alt_1_outlined,
              variant: FoxButtonVariant.secondary,
              expand: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BookingGuestsPage(bookingId: ticket.id),
                ),
              ),
            ),
          ),
        if (chatId != null)
          _Section(
            number: next(),
            title: l10n.eventChatTitle,
            child: EventChatEntry(chatId: chatId),
          ),
        if (_canPerks)
          _Section(
            number: next(),
            title: l10n.bookingsPerks,
            child: FoxButton(
              label: l10n.perkForThisEvent,
              icon: Icons.redeem_outlined,
              variant: FoxButtonVariant.secondary,
              expand: true,
              onPressed: () => unawaited(
                context.push(RouteNames.packagePerks(ticket.templateId!)),
              ),
            ),
          ),
        if (manage)
          _Section(
            number: next(),
            title: l10n.bookingsManage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isReviewed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: fox.successText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.ticketReviewed,
                          style: AppTypography.display(
                            size: 14,
                            color: fox.successText,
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
                    onPressed: () =>
                        unawaited(showEditRequestSheet(context, ticket)),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: Text(l10n.ticketRequestChange),
                  ),
                if (_canCancel) ...[
                  const SizedBox(height: 8),
                  FoxButton(
                    label: l10n.ticketCancel,
                    variant: FoxButtonVariant.dangerOutline,
                    expand: true,
                    onPressed: () => showCancelSheet(context, ticket),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  /// "Confirmed", "Waiting for the venue", ... for a booking's status.
  static String statusLabel(AppLocalizations l10n, String status) =>
      switch (status) {
        'confirmed' => l10n.ticketStatusConfirmed,
        'pending' => l10n.ticketStatusPending,
        'completed' => l10n.ticketStatusCompleted,
        'cancelled' => l10n.ticketStatusCancelled,
        _ => status,
      };

  /// The chip colours for a booking's status.
  static FoxPair statusColors(FoxColors fox, String status) => switch (status) {
        'confirmed' => fox.statusLive,
        'pending' => fox.statusPending,
        'completed' => fox.statusAttended,
        _ => fox.statusCancelled,
      };
}

/// Opens the in-app route preview when the booking has coordinates;
/// otherwise the phone's maps app searches for the event and its town.
Future<void> openTicketDirections(BuildContext context, Ticket ticket) async {
  if (ticket.hasPin) {
    await context.push(RouteNames.directions, extra: ticket);
    return;
  }
  final opened = await openExternalDirections(ticket);
  if (!opened && context.mounted) {
    showTopToast(context, context.l10n.comingSoonMap);
  }
}

/// One numbered section of a booking (HANDOFF `FlowBookingDetail`): a
/// `surface` card, radius 22, a Space Mono "01" in `primaryStrong` and a title.
class _Section extends StatelessWidget {
  const _Section({
    required this.number,
    required this.title,
    required this.child,
  });

  final String number;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brSection,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                number,
                style: AppTypography.label(color: fox.primaryStrong),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.display(color: fox.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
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

/// The citizen's own personal QR: the code the door scans at every event
/// (api#605), shown here so nobody has to find My QR at the entrance. A
/// booking's old ticket code is shown only while the personal one can't be
/// had.
class _Qr extends ConsumerWidget {
  const _Qr({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personal = ticket.isSample ? null : ref.watch(myPersonalQrProvider);
    // While it loads, the plain QR icon stands in.
    final data = personal?.value ?? ticket.ticketCode;

    return Container(
      key: const ValueKey('ticket-qr'),
      width: 148,
      height: 148,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ticket.isSample || data == null
          ? const Icon(
              Icons.qr_code_2_rounded,
              size: 72,
              color: AppColors.onLightSurface,
            )
          // A dim screen is hard to scan at the door.
          : BrightWhileVisible(
              child: QrImageView(
                key: ValueKey(data),
                data: data,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.lightSurface,
              ),
            ),
    );
  }
}

/// Says the QR is the person's own, from their profile, not a code made for
/// this booking: the same one checks them in everywhere.
class _PersonalQrNote extends StatelessWidget {
  const _PersonalQrNote();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Container(
      key: const ValueKey('ticket-personal-qr-note'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: fox.sunken,
        borderRadius: AppRadius.brSm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.badge_outlined, size: 18, color: fox.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ticketPersonalQrTitle,
                  style: AppTypography.body(
                    size: 13,
                    color: fox.ink,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.ticketPersonalQrNote,
                  style: AppTypography.body(size: 12, color: fox.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
