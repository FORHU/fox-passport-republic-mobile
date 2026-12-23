import 'package:flutter/material.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/payments/card_chooser.dart';
import 'package:flutter_template/shared/payments/payment_gateway.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// Takes a card in our own sheet, with Stripe's card field, for every
/// payment that has no card field on its screen (gear, services, voice
/// top-ups, matches, a booking change's difference).
///
/// [confirm] charges the card chosen: a saved one, or one typed in (and kept
/// when asked, api#879). Throws [PaymentCancelled] when the sheet is closed
/// without paying.
Future<void> showCardPaySheet(
  BuildContext context, {
  required num amount,
  required String currency,
  required Future<void> Function(CardChoice card) confirm,
}) async {
  final paid = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.fox.surface,
    builder: (_) =>
        _CardPaySheet(amount: amount, currency: currency, confirm: confirm),
  );
  if (paid != true) throw const PaymentCancelled();
}

class _CardPaySheet extends StatefulWidget {
  const _CardPaySheet({
    required this.amount,
    required this.currency,
    required this.confirm,
  });

  final num amount;
  final String currency;
  final Future<void> Function(CardChoice card) confirm;

  @override
  State<_CardPaySheet> createState() => _CardPaySheetState();
}

class _CardPaySheetState extends State<_CardPaySheet> {
  CardChoice? _card;
  bool _paying = false;
  String? _error;

  Future<void> _pay() async {
    final card = _card;
    if (card == null) return;
    final fallback = context.l10n.cardSheetFailed;
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      await widget.confirm(card);
      if (mounted) Navigator.of(context).pop(true);
    } on PaymentCancelled {
      if (mounted) setState(() => _paying = false);
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _paying = false;
          _error = e.message;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _paying = false;
          _error = fallback;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final amount = widget.currency.isEmpty
        ? null
        : NumberFormat.simpleCurrency(name: widget.currency.toUpperCase())
            .format(widget.amount);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        key: const Key('card-pay-sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.cardSheetTitle,
            style: AppTypography.display(size: 20, color: fox.ink),
          ),
          const SizedBox(height: 16),
          CardChooser(
            enabled: !_paying,
            onChanged: (card) => setState(() => _card = card),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            Text(
              error,
              key: const Key('card-pay-error'),
              style: AppTypography.body(color: fox.danger, size: 13),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('card-pay-button'),
            onPressed: _card != null && !_paying ? _pay : null,
            child: _paying
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    amount == null
                        ? l10n.cardSheetPay
                        : l10n.cardSheetPayAmount(amount),
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 14, color: fox.muted),
              const SizedBox(width: 4),
              Text(
                l10n.bookSecuredByStripe,
                style: AppTypography.body(color: fox.muted, size: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
