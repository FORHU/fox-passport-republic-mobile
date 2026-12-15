import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// One booking (HANDOFF `FlowBookingDetail`): its pass, getting there, the
/// group, perks and what can still be changed, as numbered sections.
class BookingDetailPage extends StatelessWidget {
  const BookingDetailPage({required this.ticket, super.key});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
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
          ],
        ),
      ),
    );
  }
}
