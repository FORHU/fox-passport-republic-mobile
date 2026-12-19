import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "I agree to the Terms of Service and the cancellation policy", ticked
/// before Pay is allowed.
class PayTermsCheckbox extends StatefulWidget {
  const PayTermsCheckbox({
    required this.value,
    required this.onChanged,
    required this.onTerms,
    required this.onCancellation,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTerms;
  final VoidCallback onCancellation;

  @override
  State<PayTermsCheckbox> createState() => _PayTermsCheckboxState();
}

class _PayTermsCheckboxState extends State<PayTermsCheckbox> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => widget.onTerms();
  late final TapGestureRecognizer _cancellation = TapGestureRecognizer()
    ..onTap = () => widget.onCancellation();

  @override
  void dispose() {
    _terms.dispose();
    _cancellation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final base = AppTypography.body(size: 13, color: fox.muted);
    final link = base.copyWith(
      color: fox.ink,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: fox.primarySoftBorder,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 48 px touch target around the box.
        SizedBox(
          width: 48,
          height: 48,
          child: Checkbox(
            key: const ValueKey('pay-terms'),
            value: widget.value,
            onChanged: (v) => widget.onChanged(v ?? false),
            activeColor: fox.primaryStrong,
            checkColor: fox.onPrimary,
            side: BorderSide(color: fox.lineStrong, width: 1.5),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text.rich(
              TextSpan(
                style: base,
                children: [
                  TextSpan(text: '${l10n.payAgreePrefix} '),
                  TextSpan(
                    text: l10n.payAgreeTerms,
                    style: link,
                    recognizer: _terms,
                  ),
                  TextSpan(text: ' ${l10n.payAgreeAnd} '),
                  TextSpan(
                    text: l10n.payAgreeCancellation,
                    style: link,
                    recognizer: _cancellation,
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Asks once more before the card is charged. True when the person said pay.
Future<bool> showPayConfirmSheet(
  BuildContext context, {
  required String amount,
  required String venue,
  required String when,
}) async {
  final l10n = context.l10n;
  final ok = await showFoxSheet<bool>(
    context: context,
    title: l10n.payConfirmTitle,
    builder: (context) {
      final fox = context.fox;
      return Column(
        key: const ValueKey('pay-confirm-sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fox.sunken,
              borderRadius: AppRadius.brSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venue,
                  style: AppTypography.body(
                    size: 15,
                    color: fox.ink,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
                if (when.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(when, style: AppTypography.body(color: fox.muted)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.bookTotal,
                        style: AppTypography.body(color: fox.muted),
                      ),
                    ),
                    Text(
                      amount,
                      style: AppTypography.display(size: 22, color: fox.ink),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.payConfirmBody(amount),
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
          const SizedBox(height: 18),
          FoxButton(
            key: const ValueKey('pay-confirm'),
            label: l10n.bookPayAmount(amount),
            onPressed: () => Navigator.of(context).pop(true),
            height: 52,
            expand: true,
          ),
          const SizedBox(height: 10),
          FoxButton(
            key: const ValueKey('pay-confirm-cancel'),
            label: l10n.payConfirmNotYet,
            onPressed: () => Navigator.of(context).pop(false),
            variant: FoxButtonVariant.secondary,
            height: 52,
            expand: true,
          ),
        ],
      );
    },
  );
  return ok ?? false;
}

/// Says the payment went through, before the booking's own page.
Future<void> showPaymentSuccessDialog(
  BuildContext context, {
  required String amount,
  required String venue,
}) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    barrierColor: context.fox.scrim,
    builder: (context) {
      final fox = context.fox;
      return Dialog(
        key: const ValueKey('pay-success'),
        backgroundColor: fox.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: fox.successSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, size: 36, color: fox.success),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.paySuccessTitle,
                textAlign: TextAlign.center,
                style: AppTypography.sheetTitle(color: fox.ink),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.paySuccessBody(amount, venue),
                textAlign: TextAlign.center,
                style: AppTypography.body(color: fox.muted),
              ),
              const SizedBox(height: 20),
              FoxButton(
                key: const ValueKey('pay-success-done'),
                label: l10n.paySuccessDone,
                onPressed: () => Navigator.of(context).pop(),
                height: 52,
                expand: true,
              ),
            ],
          ),
        ),
      );
    },
  );
}
