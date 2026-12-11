import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Above the record button of a paid private chat (api#658): what is left or
/// who pays, and what can be done about it.
class VoicePayBar extends StatelessWidget {
  const VoicePayBar({
    required this.voice,
    required this.otherName,
    required this.onAction,
    required this.onShop,
    super.key,
  });

  final VoiceState voice;
  final String otherName;

  /// Null while a change is being made.
  final void Function(VoicePayerAction action)? onAction;
  final VoidCallback onShop;

  String _status(BuildContext context) {
    final l10n = context.l10n;
    if (voice.payerIsMe) {
      return voice.stopped
          ? l10n.voiceStoppedByYou
          : l10n.voiceLeft(voice.remaining ?? 0);
    }
    return switch (voice.block) {
      VoiceBlock.waitingForPayer => l10n.voiceWaitForPayer(otherName),
      VoiceBlock.payerStopped => l10n.voicePayerStopped(otherName),
      VoiceBlock.empty => l10n.voicePayerEmpty(otherName),
      null => l10n.voicePayerPaying(otherName),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final act = onAction;

    Widget button(
      String label,
      VoidCallback? onPressed, {
      bool strong = false,
    }) =>
        FoxButton(
          label: label,
          height: 40,
          variant:
              strong ? FoxButtonVariant.primary : FoxButtonVariant.secondary,
          onPressed: onPressed,
        );

    // Taking over needs messages of your own, so offer them first.
    final needsOwn = !voice.payerIsMe &&
        !voice.canTakeOver &&
        (voice.stopped || voice.block == VoiceBlock.empty);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: AppRadius.brLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _status(context),
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13),
          ),
          if (voice.payerIsMe || voice.canTakeOver || needsOwn) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (voice.payerIsMe) ...[
                  button(
                    voice.stopped
                        ? l10n.voiceResumePaying
                        : l10n.voiceStopPaying,
                    act == null
                        ? null
                        : () => act(
                              voice.stopped
                                  ? VoicePayerAction.resume
                                  : VoicePayerAction.stop,
                            ),
                  ),
                  button(
                    l10n.voiceGetMore,
                    onShop,
                    strong: (voice.remaining ?? 0) == 0,
                  ),
                ],
                if (voice.canTakeOver)
                  button(
                    l10n.voicePayInstead,
                    act == null ? null : () => act(VoicePayerAction.take),
                    strong: true,
                  ),
                if (needsOwn)
                  button(l10n.voiceGetMessages, onShop, strong: true),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
