import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// What a booking change costs, line by line, straight from the API's quote:
/// in the booking's own currency, which is what is charged or refunded.
class ChangePriceRows extends StatelessWidget {
  const ChangePriceRows({
    required this.price,
    this.approved = false,
    super.key,
  });

  final BookingChangePrice price;

  /// Agreed already: the difference is due now.
  final bool approved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(num v) => formatMoney(v, price.currency);
    final refund = price.refundPercent < 100
        ? l10n.changePriceRefundPart('${price.refundPercent}')
        : l10n.changePriceRefund;
    return Column(
      children: [
        if (price.added > 0) _Row(l10n.changePriceAdded, money(price.added)),
        if (price.addedFee > 0)
          _Row(l10n.changePriceFee, money(price.addedFee)),
        if (price.refund > 0)
          _Row(refund, '−${money(price.refund)}')
        else if (price.takesOff)
          _Row(l10n.changePriceRefund, l10n.changePriceNoRefund),
        _Row(
          price.delta > 0
              ? (approved ? l10n.changePriceDue : l10n.changePriceToPay)
              : price.delta < 0
                  ? l10n.changePriceToRefund
                  : l10n.changePriceDifference,
          price.delta == 0 ? l10n.changePriceNone : money(price.delta.abs()),
          strong: true,
        ),
        _Row(l10n.changePriceNewTotal, money(price.newTotal)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: AppTypography.body(color: fox.muted)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.body(
                color: fox.ink,
                weight: strong ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
