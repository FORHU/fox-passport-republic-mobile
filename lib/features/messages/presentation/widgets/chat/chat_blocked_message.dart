import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// In a group chat, in place of a message from someone I blocked: I can't
/// leave an event's chat, so their messages fold away, each one a tap to
/// show.
class ChatBlockedMessage extends StatelessWidget {
  const ChatBlockedMessage({required this.onShow, super.key});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(Icons.block_rounded, size: 16, color: fox.faint),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.chatBlockedMessage,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ),
          TextButton(
            onPressed: onShow,
            child: Text(l10n.chatBlockedMessageShow),
          ),
        ],
      ),
    );
  }
}
