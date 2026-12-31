import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One gear or service booking in a list; opens its page.
class ItemBookingTile extends StatelessWidget {
  const ItemBookingTile({
    required this.booking,
    this.showCitizen = false,
    super.key,
  });

  final ItemBookingRecord booking;

  /// For the Supplier: who booked it.
  final bool showCitizen;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    // "Jan 16 · 2 sessions" for separate sessions (api#857).
    final when = booking.hasSessions
        ? '${DateFormat.MMMd().format(booking.sessions.first.start)} · '
            '${l10n.bookSessionCount(booking.sessions.length)}'
        : DateFormat.MMMd().format(booking.start);
    final who = showCitizen ? booking.citizenName : null;
    return ListTile(
      key: Key('item-booking-${booking.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        booking.isGear ? Icons.speaker_outlined : Icons.handyman_outlined,
        color: fox.muted,
      ),
      title: Text(
        booking.title.isEmpty
            ? (booking.isGear ? l10n.conflictGear : l10n.conflictService)
            : booking.title,
        style: AppTypography.body(color: fox.ink, size: 15),
      ),
      subtitle: Text(
        [when, if (who != null) who].join(' · '),
        style: AppTypography.body(color: fox.muted, size: 13),
      ),
      trailing: Text(formatMoney(booking.total, booking.currency)),
      onTap: () => context.push(
        RouteNames.itemBookingPassOf(booking.kind, booking.id),
      ),
    );
  }
}
