import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/pay_by_line.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/tickets/event_perks.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/ticket_distance.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The next booking, large: its photo with how soon it starts, what and
/// where, the pass, and three shortcuts (directions, guests, perks).
class NextUpCard extends ConsumerWidget {
  const NextUpCard({required this.ticket, required this.onOpen, super.key});

  final Ticket ticket;
  final VoidCallback onOpen;

  /// "Starts in 3 h 20 min", "Starts in 2 days", or "Happening now".
  static String startsIn(AppLocalizations l10n, Ticket ticket, DateTime now) {
    final left = ticket.startAt.difference(now);
    if (left.isNegative) return l10n.bookingsHappeningNow;
    if (left.inDays >= 1) {
      return l10n.bookingsStartsIn(l10n.bookingsDays(left.inDays));
    }
    return l10n.bookingsStartsIn(
      l10n.bookingsHoursMinutes(left.inHours, left.inMinutes.remainder(60)),
    );
  }

  /// "Tonight, 6:00 PM", "Tomorrow, 9:00 PM" or "Fri 12 Dec, 9:00 PM".
  static String when(
    AppLocalizations l10n,
    Ticket ticket,
    String locale, [
    DateTime? now,
  ]) {
    final time = DateFormat.jm(locale).format(ticket.startAt);
    final days = ticket.daysUntil(now);
    final day = switch (days) {
      0 =>
        ticket.startAt.hour >= 17 ? l10n.bookingsTonight : l10n.bookingsToday,
      1 => l10n.bookingsTomorrow,
      _ => ticket.dateLabel(locale),
    };
    return '$day, $time';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final where = ticket.venueName ?? ticket.city;
    // Directions only once the place is shared: a confirmed booking, and not
    // a saved copy that leaves a private Place out.
    final directions = ticket.isSample ||
        (ticket.status == 'confirmed' &&
            ticket.endAt.isAfter(DateTime.now()) &&
            !ticket.isPlaceWithheldOffline);
    final km = ticketDistanceKm(ref.watch(areaFilterProvider), ticket);
    final guests = ticket.isSample
        ? null
        : ref.watch(bookingGuestsProvider(ticket.id)).asData?.value;
    final coming = guests == null
        ? null
        : 1 +
            guests.guests.where((g) => g.answer == GuestAnswer.accepted).length;
    final templateId = ticket.templateId;
    final perks = templateId == null
        ? null
        : ref.watch(eventPerksProvider(templateId)).asData?.value;

    return Material(
      key: const Key('next-up-card'),
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brSection,
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (ticket.imageUrl != null)
                    PhotoBox(url: ticket.imageUrl, radius: 0)
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [fox.ink, fox.primaryStrong],
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: _StartsInChip(
                      label: startsIn(l10n, ticket, DateTime.now()),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          ticket.eventName,
                          style:
                              AppTypography.display(size: 20, color: fox.ink),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusChip(
                        label: [
                          TicketCard.statusLabel(l10n, ticket.status),
                          l10n.guestsCount(ticket.guestCount),
                        ].join(' · '),
                        colors: TicketCard.statusColors(fox, ticket.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      when(l10n, ticket, locale),
                      if (where != null && where.isNotEmpty) where,
                    ].join(' · '),
                    style: AppTypography.body(color: fox.muted),
                  ),
                  if (ticket.payByFrom(DateTime.now()) case final by?) ...[
                    const SizedBox(height: 8),
                    PayByLine(payBy: by),
                  ],
                  const SizedBox(height: 14),
                  FoxButton(
                    key: const Key('next-up-show-pass'),
                    label: l10n.bookingsShowPass,
                    icon: Icons.qr_code_2_rounded,
                    onPressed: onOpen,
                    expand: true,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Tile(
                          key: const Key('next-up-directions'),
                          icon: Icons.near_me_rounded,
                          title: l10n.ticketDirections,
                          subtitle: km != null
                              ? l10n.distanceKm(
                                  NumberFormat('0.0', locale).format(km),
                                )
                              : ticket.city,
                          onTap: directions
                              ? () => unawaited(
                                    openTicketDirections(context, ticket),
                                  )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Tile(
                          key: const Key('next-up-guests'),
                          icon: Icons.group_rounded,
                          title: l10n.nextUpGuests,
                          subtitle: coming == null
                              ? l10n.guestsCount(ticket.guestCount)
                              : l10n.nextUpComing(
                                  coming,
                                  math.max(coming, ticket.guestCount),
                                ),
                          onTap: ticket.isSample
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BookingGuestsPage(
                                        bookingId: ticket.id,
                                      ),
                                    ),
                                  ),
                        ),
                      ),
                      if (templateId != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _Tile(
                            key: const Key('next-up-perks'),
                            icon: Icons.redeem_rounded,
                            title: l10n.nextUpPerks,
                            subtitle: perks == null
                                ? null
                                : l10n.nextUpPerksCount(perks.length),
                            onTap: () => unawaited(
                              context.push(RouteNames.packagePerks(templateId)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: fox.line),
            InkWell(
              key: const Key('next-up-manage'),
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.bookingsManage,
                      style: AppTypography.display(size: 15, color: fox.ink),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, color: fox.ink),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartsInChip extends StatelessWidget {
  const _StartsInChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.mediaScrim,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: fox.onMedia,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.display(size: 13, color: fox.onMedia),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small shortcut: a soft round icon, a bold word and a muted line.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final subtitle = this.subtitle;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: fox.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: fox.primaryStrong),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(size: 13, color: fox.ink),
              ),
              Text(
                subtitle ?? ' ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(size: 12, color: fox.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
