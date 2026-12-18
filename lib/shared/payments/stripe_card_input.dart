import 'dart:async';

import 'package:flutter/foundation.dart';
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
class StripeCardInput extends StatefulWidget {
  const StripeCardInput({
    required this.onComplete,
    this.enabled = true,
    super.key,
  });

  final ValueChanged<bool> onComplete;
  final bool enabled;

  @override
  State<StripeCardInput> createState() => _StripeCardInputState();
}

class _StripeCardInputState extends State<StripeCardInput> {
  // The iOS form also has a country row under the card; Android's is taller.
  static const double _iosHeight = 240;
  static const double _androidHeight = 292;

  /// iOS builds its form natively at zero size and only sizes it when its
  /// box changes, so the box grows by a point once the view exists.
  double _nudge = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _timer = Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _nudge = 1);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final height = defaultTargetPlatform == TargetPlatform.iOS
        ? _iosHeight + _nudge
        : _androidHeight;

    // A tight height: the form's own box takes it in place of its default.
    return SizedBox(
      height: height,
      child: CardFormField(
        key: const ValueKey('stripe-card-form'),
        disabled: !widget.enabled,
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
        onCardChanged: (card) => widget.onComplete(card?.complete ?? false),
      ),
    );
  }
}
