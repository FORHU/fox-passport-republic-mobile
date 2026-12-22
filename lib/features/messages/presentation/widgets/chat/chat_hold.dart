import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_bubbles.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';

/// What was chosen while holding a message.
sealed class MessageAction {
  const MessageAction();
}

class ReactAction extends MessageAction {
  const ReactAction(this.emoji);

  final String emoji;
}

class ReplyAction extends MessageAction {
  const ReplyAction();
}

class EditAction extends MessageAction {
  const EditAction();
}

class DeleteAction extends MessageAction {
  const DeleteAction();
}

/// The chat's emoji set, with spoken names.
List<FoxReaction> chatReactions(BuildContext context) {
  final l10n = context.l10n;
  return [
    FoxReaction('👍', l10n.chatReactLike),
    FoxReaction('❤️', l10n.chatReactLove),
    FoxReaction('😂', l10n.chatReactHaha),
    FoxReaction('🎉', l10n.chatReactCelebrate),
    FoxReaction('🙏', l10n.chatReactThanks),
  ];
}

/// Holding a message (HANDOFF `FlowChatActions`): the screen dims, the bubble
/// lifts, the reaction picker sits above it and Reply, Edit and Delete below.
/// Edit and Delete only on your own messages, Edit only on text. A
/// voice-only chat has no Reply or Edit, since both are typing.
Future<MessageAction?> showMessageHold(
  BuildContext context, {
  required ChatMessage message,
  required bool mine,
  bool voiceOnly = false,
}) {
  final fox = context.fox;
  final l10n = context.l10n;
  final reactions = chatReactions(context);
  final current = message.reactions.isEmpty
      ? null
      : reactions.indexWhere((r) => r.emoji == message.reactions.first.emoji);
  return showGeneralDialog<MessageAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: fox.scrimFocus,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (dialogContext, _, __) {
      void pick(MessageAction action) =>
          Navigator.of(dialogContext).pop(action);
      // A dialog has no Material of its own: without one the lifted bubble's
      // text falls back to Flutter's yellow double underline.
      return Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                ReactionPicker(
                  reactions: reactions,
                  highlighted: current == null || current < 0 ? null : current,
                  onPick: (r) => pick(ReactAction(r.emoji)),
                ),
                const SizedBox(height: 10),
                Transform.scale(
                  scale: 1.03,
                  child: ChatBubble(
                    message: message,
                    isMine: mine,
                    showTime: false,
                  ),
                ),
                if (mine || !voiceOnly) ...[
                  const SizedBox(height: 6),
                  FoxPopoverMenu(
                    width: 220,
                    items: [
                      if (!voiceOnly)
                        FoxMenuItem(
                          icon: Icons.reply_rounded,
                          label: l10n.messageReply,
                          onTap: () => pick(const ReplyAction()),
                        ),
                      if (!voiceOnly && mine && message.content.isNotEmpty)
                        FoxMenuItem(
                          icon: Icons.edit_outlined,
                          label: l10n.messageEdit,
                          onTap: () => pick(const EditAction()),
                        ),
                      if (mine)
                        FoxMenuItem(
                          icon: Icons.delete_outline_rounded,
                          label: l10n.messageDelete,
                          destructive: true,
                          onTap: () => pick(const DeleteAction()),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
