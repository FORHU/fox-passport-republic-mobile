import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/booking_problem_card.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// One booking (HANDOFF `FlowBookingDetail`): its pass, getting there, the
/// group, perks and what can still be changed, as numbered sections.
class BookingDetailPage extends ConsumerWidget {
  const BookingDetailPage({required this.ticket, super.key});

  /// As it was when the page opened.
  final Ticket ticket;

  /// At a private Place the ticket as it stands now: the right to see the
  /// address can end while this is open (api#840). Gone from the list, the
  /// ticket stays without where it was.
  Ticket _current(WidgetRef ref) {
    if (!ticket.isPrivatePlace) return ticket;
    final now = ref.watch(upcomingTicketsProvider).asData?.value;
    if (now == null) return ticket;
    return now.where((t) => t.id == ticket.id).firstOrNull ??
        ticket.withoutPlace();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final ticket = _current(ref);
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, FoxBottomNav.overlap),
          children: [
            Row(
              children: [
                FoxIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 8),
                Text(
                  context.l10n.bookingsYourBooking,
                  style: AppTypography.display(size: 18, color: fox.ink),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TicketCard(ticket: ticket),
            const SizedBox(height: 16),
            BookingProblemCard(ticket: ticket),
          ],
        ),
      ),
    );
  }
}
