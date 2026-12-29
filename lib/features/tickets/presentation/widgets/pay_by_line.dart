import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// When an agreed private booking has to be paid by (api#815): the API
/// cancels it if it is still unpaid then, so the citizen is told first.
/// [note] adds that it is cancelled after; the short form is for lists.
class PayByLine extends StatelessWidget {
  const PayByLine({required this.payBy, this.note = false, super.key});

  final DateTime payBy;
  final bool note;

  /// The deadline as people read it: "Wed, Dec 30, 9:00 PM".
  static String when(BuildContext context, DateTime at) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.MMMEd(locale).add_jm().format(at);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final at = when(context, payBy);
    return Row(
      key: const Key('ticket-pay-by'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.schedule_rounded, size: 14, color: fox.danger),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            note ? l10n.ticketPayByNote(at) : l10n.ticketPayBy(at),
            style: AppTypography.body(size: 12, color: fox.danger),
          ),
        ),
      ],
    );
  }
}
