import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/radius.dart';

/// Stripe's own card form, placed on the screen in our colours instead of in
/// Stripe's payment sheet: the card number on its own line, the expiry
/// (MM / YY) and CVC side by side under it.
///
/// The card details never reach the app: Stripe draws the form natively and
/// keeps what is typed. [onComplete] says whether a whole, valid card is in.
class StripeCardInput extends StatelessWidget {
  const StripeCardInput({
    required this.onComplete,
    this.enabled = true,
    super.key,
  });

  final ValueChanged<bool> onComplete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;

    return CardFormField(
      key: const ValueKey('stripe-card-form'),
      disabled: !enabled,
      enablePostalCode: false,
      numberHintText: l10n.bookCardNumber,
      expirationHintText: l10n.bookExpiry,
      cvcHintText: l10n.bookCvc,
      style: CardFormStyle(
        backgroundColor: fox.surface,
        borderColor: fox.inputBorder,
        borderWidth: 1,
        borderRadius: AppRadius.sm.toInt(),
        cursorColor: fox.primary,
        textColor: fox.ink,
        placeholderColor: fox.muted,
        textErrorColor: fox.danger,
        fontSize: 16,
      ),
      onCardChanged: (card) => onComplete(card?.complete ?? false),
    );
  }
}
