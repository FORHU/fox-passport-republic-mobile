import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// Mirrors Web's `payoutWaitText` with the date and delay reason supplied by
/// the API. The app formats the date for display; it never derives it.
String? payoutWaitText(
  AppLocalizations l10n, {
  required DateTime? eligibleAt,
  required String? delayReason,
  required bool onHold,
  required String locale,
}) {
  if (onHold) return l10n.payoutWaitOnHold;
  final from = eligibleAt == null
      ? null
      : DateFormat('MMM d, y, h:mm a', locale).format(eligibleAt);
  return switch (delayReason) {
    'booking_disputed' => l10n.payoutWaitBookingDisputed,
    'payment_disputed' => l10n.payoutWaitPaymentDisputed,
    'refund_pending' => l10n.payoutWaitRefundPending,
    'agreement_disputed' => l10n.payoutWaitAgreementDisputed,
    'booking_not_over' =>
      from == null ? null : l10n.payoutWaitBookingNotOver(from),
    'protection_period' =>
      from == null ? null : l10n.payoutWaitProtectionPeriod(from),
    'booking_not_completed' => l10n.payoutWaitBookingNotCompleted,
    _ => null,
  };
}

class PayoutWaitText extends StatelessWidget {
  const PayoutWaitText({
    required this.eligibleAt,
    required this.delayReason,
    required this.locale,
    this.onHold = false,
    super.key,
  });

  final DateTime? eligibleAt;
  final String? delayReason;
  final String locale;
  final bool onHold;

  @override
  Widget build(BuildContext context) {
    final text = payoutWaitText(
      AppLocalizations.of(context)!,
      eligibleAt: eligibleAt,
      delayReason: delayReason,
      onHold: onHold,
      locale: locale,
    );
    if (text == null) return const SizedBox.shrink();
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(text, style: AppTypography.body(size: 12, color: fox.muted)),
    );
  }
}
