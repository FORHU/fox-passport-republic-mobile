import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A past booking: what and when, how it ended, and two things to do next
/// (rate it or open it, and book it again).
class HistoryCard extends ConsumerWidget {
  const HistoryCard({required this.ticket, required this.onOpen, super.key});

  final Ticket ticket;
  final VoidCallback onOpen;

  /// "Attended" for a booking that took place, else its status.
  static String badge(AppLocalizations l10n, Ticket ticket) =>
      (ticket.status == 'confirmed' || ticket.status == 'completed') &&
              ticket.endAt.isBefore(DateTime.now())
          ? l10n.historyAttended
          : TicketCard.statusLabel(l10n, ticket.status);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final attended = badge(l10n, ticket) == l10n.historyAttended;
    final canReview = TicketCard.canReview(ticket);
    return Material(
      key: Key('history-card-${ticket.id}'),
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brSection,
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      ticket.eventName,
                      style: AppTypography.display(size: 17, color: fox.ink),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: badge(l10n, ticket),
                    colors: attended
                        ? TicketCard.statusColors(fox, 'confirmed')
                        : TicketCard.statusColors(fox, ticket.status),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [
                  ticket.dateLabel(locale),
                  l10n.guestsCount(ticket.guestCount),
                ].join(' · '),
                style: AppTypography.body(size: 13, color: fox.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FoxButton(
                      key: Key('history-primary-${ticket.id}'),
                      label: canReview ? l10n.historyRate : l10n.historyView,
                      variant: FoxButtonVariant.secondary,
                      expand: true,
                      onPressed: canReview
                          ? () => TicketCard.review(context, ref, ticket)
                          : onOpen,
                    ),
                  ),
                  if (ticket.templateId != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FoxButton(
                        key: Key('history-again-${ticket.id}'),
                        label: l10n.ticketBookAgain,
                        variant: FoxButtonVariant.secondary,
                        expand: true,
                        onPressed: () => TicketCard.rebook(context, ticket),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
