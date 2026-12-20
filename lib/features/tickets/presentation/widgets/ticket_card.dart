import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/reviews/presentation/widgets/write_review_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/add_items_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/cancel_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/edit_request_sheet.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/replacement_proposal_card.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/supplier_withdrawal_price_review_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/event_chat/event_chat_card.dart';
import 'package:flutter_template/shared/event_chat/event_chat_repository.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_provider.dart';
import 'package:flutter_template/shared/screen/screen_brightness_boost.dart';
import 'package:flutter_template/shared/tickets/directions_link.dart';
import 'package:flutter_template/shared/tickets/event_perks.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/ticket_distance.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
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
  void _rebook(BuildContext context) => rebook(context, ticket);

  /// Opens the event package [ticket] was booked from, to book it again.
  /// Only for a ticket with a `templateId`.
  static void rebook(BuildContext context, Ticket ticket) => unawaited(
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
  bool get _canReview => canReview(ticket);

  static bool canReview(Ticket ticket) =>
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

  Future<void> _review(BuildContext context, WidgetRef ref) =>
      review(context, ref, ticket);

  /// Asks for a review of [ticket]; the History list reloads once it is in.
  static Future<void> review(
    BuildContext context,
    WidgetRef ref,
    Ticket ticket,
  ) async {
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
        (upcoming &&
            !ticket.isSample &&
            ticket.hostId != null &&
            ticket.hostId != ref.watch(currentUserIdProvider)) ||
        _isReviewed ||
        _canRebook ||
        _canRequestChange ||
        _canCancel;
    final chatId =
        _hasChat ? ref.watch(eventChatProvider(ticket.id)).asData?.value : null;
    final km = ticketDistanceKm(ref.watch(areaFilterProvider), ticket);
    final guests = _hasGuestList && !ticket.isSample
        ? ref.watch(bookingGuestsProvider(ticket.id)).asData?.value
        : null;
    final coming = guests == null
        ? null
        : 1 +
            guests.guests.where((g) => g.answer == GuestAnswer.accepted).length;
    final perks = _canPerks && !ticket.isSample
        ? ref.watch(eventPerksProvider(ticket.templateId!)).asData?.value
        : null;
    // The host, to ask about an upcoming booking; never yourself.
    final hostId = ticket.hostId;
    final host = upcoming &&
            !ticket.isSample &&
            hostId != null &&
            hostId != ref.watch(currentUserIdProvider)
        ? hostId
        : null;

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
            trailing:
                showCode ? l10n.passBookingCode(ticket.ticketCode!) : null,
            child: _showQr
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _Qr(ticket: ticket, size: 120),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.passAdmits(ticket.guestCount),
                                  style: AppTypography.display(
                                    size: 17,
                                    color: fox.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ticket.guestCount > 1
                                      ? l10n.passShowHintGroup
                                      : l10n.passShowHint,
                                  style: AppTypography.body(
                                    size: 13,
                                    color: fox.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _PersonalQrNote(),
                      const SizedBox(height: 12),
                      FoxButton(
                        key: const Key('ticket-open-pass'),
                        label: l10n.passOpen,
                        icon: Icons.open_in_full_rounded,
                        expand: true,
                        onPressed: () => unawaited(_openPass(context)),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      if (_showPendingQr) const _PendingQr(),
                      // Without a QR the code stays as a reference, except on
                      // a cancelled booking, where it is no longer good for
                      // anything.
                      if (showCode) ...[
                        if (_showPendingQr) const SizedBox(height: 10),
                        Text(
                          ticket.ticketCode!,
                          style: AppTypography.label(color: fox.muted),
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
        if (_mayHaveProposal)
          SupplierWithdrawalPriceReviewCard(bookingId: ticket.id),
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
            trailing: km == null
                ? null
                : l10n.distanceKm(NumberFormat('0.0', locale).format(km)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_canDirections && ticket.hasPin) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      key: const Key('ticket-map'),
                      height: 130,
                      child: FoxMap(
                        centerLat: ticket.lat!,
                        centerLng: ticket.lng!,
                        zoom: 14,
                        interactive: false,
                        markers: [
                          FoxMapMarker(
                            lat: ticket.lat!,
                            lng: ticket.lng!,
                            anchor: Alignment.bottomCenter,
                            child: Icon(
                              Icons.location_on_rounded,
                              size: 34,
                              color: fox.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (ticket.venueName case final name?)
                  Text(
                    name,
                    style: AppTypography.display(size: 15, color: fox.ink),
                  ),
                if (ticket.venueAddress ?? ticket.city case final where?
                    when where.isNotEmpty)
                  Text(
                    where,
                    style: AppTypography.body(size: 13, color: fox.muted),
                  ),
                if (ticket.placeNotes case final notes?) ...[
                  const SizedBox(height: 8),
                  Text(
                    notes,
                    style: AppTypography.body(size: 13, color: fox.ink),
                  ),
                ],
                const SizedBox(height: 12),
                if (_canDirections && ticket.isPlaceWithheldOffline)
                  Text(
                    l10n.ticketPlaceOffline,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  )
                else if (_canDirections)
                  FoxButton(
                    label: l10n.getDirections,
                    icon: Icons.near_me_rounded,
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
            trailing: coming == null
                ? null
                : l10n.nextUpComing(
                    coming,
                    coming > ticket.guestCount ? coming : ticket.guestCount,
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Person(
                  name: l10n.groupYou,
                  note: l10n.groupBookedByYou,
                  answer: GuestAnswer.accepted,
                ),
                for (final g in guests?.guests ?? const <Guest>[])
                  _Person(
                    name: [g.firstName, g.lastName]
                        .where((p) => p.trim().isNotEmpty)
                        .join(' '),
                    answer: g.answer,
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FoxButton(
                        key: const Key('ticket-invite'),
                        label: l10n.groupInvite,
                        icon: Icons.group_add_outlined,
                        variant: FoxButtonVariant.secondary,
                        expand: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                BookingGuestsPage(bookingId: ticket.id),
                          ),
                        ),
                      ),
                    ),
                    if (chatId != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: FoxButton(
                          key: const Key('ticket-group-chat'),
                          label: l10n.groupChat,
                          icon: Icons.chat_bubble_rounded,
                          variant: FoxButtonVariant.secondary,
                          expand: true,
                          onPressed: () =>
                              unawaited(context.push(RouteNames.chat(chatId))),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        // The group chat sits in Your group; without a guest list it keeps a
        // section of its own.
        if (chatId != null && !_hasGuestList)
          _Section(
            number: next(),
            title: l10n.eventChatTitle,
            child: EventChatEntry(chatId: chatId),
          ),
        if (_canPerks)
          _Section(
            number: next(),
            title: l10n.bookingsPerks,
            trailing: perks == null || perks.isEmpty
                ? null
                : l10n.perksCount(perks.length),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in (perks ?? const <EventPerk>[]).take(3))
                  _PerkRow(perk: p),
                if (perks != null && perks.isNotEmpty)
                  const SizedBox(height: 8),
                FoxButton(
                  label: l10n.perkForThisEvent,
                  icon: Icons.redeem_outlined,
                  variant: FoxButtonVariant.secondary,
                  expand: true,
                  onPressed: () => unawaited(
                    context.push(RouteNames.packagePerks(ticket.templateId!)),
                  ),
                ),
              ],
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
                  _ManageRow(
                    icon: Icons.check_circle_rounded,
                    title: l10n.ticketReviewed,
                  ),
                if (_canReview)
                  _ManageRow(
                    key: const Key('manage-review'),
                    icon: Icons.star_outline_rounded,
                    title: l10n.reviewWrite,
                    onTap: () => unawaited(_review(context, ref)),
                  ),
                if (_canRebook)
                  _ManageRow(
                    key: const Key('manage-rebook'),
                    icon: Icons.replay_rounded,
                    title: l10n.ticketBookAgain,
                    onTap: () => _rebook(context),
                  ),
                if (_canRequestChange)
                  _ManageRow(
                    key: const Key('manage-change'),
                    icon: Icons.group_rounded,
                    title: l10n.ticketRequestChange,
                    onTap: () =>
                        unawaited(showEditRequestSheet(context, ticket)),
                  ),
                if (host != null)
                  _ManageRow(
                    key: const Key('manage-host'),
                    icon: Icons.chat_bubble_rounded,
                    title: l10n.manageContactHost,
                    onTap: () => unawaited(openHostChat(context, ref, host)),
                  ),
                if (_canCancel)
                  _ManageRow(
                    key: const Key('manage-cancel'),
                    icon: Icons.cancel_rounded,
                    title: l10n.ticketCancel,
                    danger: true,
                    onTap: () => showCancelSheet(context, ticket),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// The pass full screen, large enough to scan at the door.
  Future<void> _openPass(BuildContext context) => showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          key: const Key('ticket-pass-dialog'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ticket.eventName,
                  textAlign: TextAlign.center,
                  style: AppTypography.display(size: 18),
                ),
                const SizedBox(height: 16),
                _Qr(ticket: ticket, size: 240),
                const SizedBox(height: 12),
                Text(
                  context.l10n.bookingsShowAtDoor(ticket.guestCount),
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 13),
                ),
              ],
            ),
          ),
        ),
      );

  /// Opens (or finds) the one-to-one chat with [hostId].
  static Future<void> openHostChat(
    BuildContext context,
    WidgetRef ref,
    String hostId,
  ) async {
    final l10n = context.l10n;
    try {
      final id =
          await ref.read(directChatRepositoryProvider).startWithUser(hostId);
      if (context.mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException && e.message.isNotEmpty
              ? e.message
              : l10n.messageStartFailed,
        );
      }
    }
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
    this.trailing,
  });

  final String number;
  final String title;
  final Widget child;

  /// A muted note at the right of the title, e.g. "Booking FOX-2412".
  final String? trailing;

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
              if (trailing case final note?)
                Text(
                  note,
                  style: AppTypography.body(size: 13, color: fox.muted),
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
  const _Qr({required this.ticket, this.size = 148});

  final Ticket ticket;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personal = ticket.isSample ? null : ref.watch(myPersonalQrProvider);
    // While it loads, the plain QR icon stands in.
    final data = personal?.value ?? ticket.ticketCode;

    return Container(
      key: const ValueKey('ticket-qr'),
      width: size,
      height: size,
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

/// One person in Your group: an initial, their name, a note, and whether
/// they are coming.
class _Person extends StatelessWidget {
  const _Person({required this.name, required this.answer, this.note});

  final String name;
  final String? note;
  final GuestAnswer answer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final note = this.note;
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: fox.goldSoft,
            child: Text(
              initial,
              style: AppTypography.display(size: 15, color: fox.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 14, color: fox.ink),
                ),
                if (note != null)
                  Text(
                    note,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
          StatusChip(
            label: switch (answer) {
              GuestAnswer.accepted => l10n.groupComing,
              GuestAnswer.pending => l10n.groupInvited,
              GuestAnswer.declined => l10n.groupNotComing,
            },
            colors: switch (answer) {
              GuestAnswer.accepted => fox.statusLive,
              GuestAnswer.pending => fox.statusPending,
              GuestAnswer.declined => fox.statusCancelled,
            },
          ),
        ],
      ),
    );
  }
}

/// One perk for this event: what it is, a line about it, and its price.
class _PerkRow extends StatelessWidget {
  const _PerkRow({required this.perk});

  final EventPerk perk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final detail = [
      if (perk.description case final d? when d.isNotEmpty) d,
      l10n.perkTokens(perk.tokenCost),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: fox.primarySoft,
              shape: BoxShape.circle,
            ),
            child:
                Icon(Icons.redeem_rounded, size: 18, color: fox.primaryStrong),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  perk.title,
                  style: AppTypography.display(size: 14, color: fox.ink),
                ),
                Text(
                  detail,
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

/// One thing to do with the booking, as a row with an icon and a chevron.
class _ManageRow extends StatelessWidget {
  const _ManageRow({
    required this.icon,
    required this.title,
    this.onTap,
    this.danger = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final color = danger ? fox.danger : fox.ink;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: fox.line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTypography.display(size: 14, color: color),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: fox.muted),
          ],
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
