import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Stripe's own card field (number, expiry, CVC), placed on the screen in
/// our colours instead of in Stripe's payment sheet.
///
/// The card details never reach the app: Stripe draws the field natively and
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
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.brSm,
          borderSide: BorderSide(color: color, width: width),
        );

    return CardField(
      key: const ValueKey('stripe-card-field'),
      disabled: !enabled,
      cursorColor: fox.primary,
      style: AppTypography.body(size: 16, color: fox.ink),
      numberHintText: l10n.bookCardNumber,
      expirationHintText: l10n.bookExpiry,
      cvcHintText: l10n.bookCvc,
      decoration: InputDecoration(
        filled: true,
        fillColor: fox.surface,
        hintStyle: AppTypography.body(color: fox.muted),
        errorStyle: TextStyle(color: fox.danger),
        prefixIcon: Icon(Icons.credit_card_rounded, size: 18, color: fox.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: border(fox.inputBorder),
        enabledBorder: border(fox.inputBorder),
        focusedBorder: border(fox.primary, 1.5),
        disabledBorder: border(fox.line),
      ),
      onCardChanged: (card) => onComplete(card?.complete ?? false),
    );
  }
}
