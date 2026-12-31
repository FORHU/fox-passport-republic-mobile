import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_realtime.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The chat's top bar (HANDOFF `FlowChat`): back, avatar 40, name and tick,
/// a subtitle, and ⋯. `surface`, with a hairline below.
class ChatTopBar extends StatelessWidget {
  const ChatTopBar({
    required this.conversation,
    required this.onBack,
    required this.onMenu,
    this.onOpenProfile,
    super.key,
  });

  final Conversation conversation;
  final VoidCallback onBack;

  /// Tapping the avatar or name: the profile, or a group's people; null
  /// where there is nothing to open (a venue or event inbox).
  final VoidCallback? onOpenProfile;

  /// Gets the ⋯ button's context, so the menu can sit under it.
  final ValueChanged<BuildContext> onMenu;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(bottom: BorderSide(color: fox.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
          child: Row(
            children: [
              // Flat: the bar is a rectangle, so no round chips on it.
              IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: fox.ink),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: onOpenProfile,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Row(
                    children: [
                      FoxAvatar(
                        name: conversation.isGroup ? null : conversation.title,
                        imageUrl: conversation.avatarUrl,
                        size: 40,
                        square: conversation.isInbox,
                        online: conversation.otherUserOnline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    conversation.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        AppTypography.cardTitle(color: fox.ink),
                                  ),
                                ),
                                if (conversation.otherUserVerified) ...[
                                  const SizedBox(width: 4),
                                  const VerifiedTick(size: 14),
                                ],
                              ],
                            ),
                            if (!conversation.isGroup && !conversation.isInbox)
                              _Subtitle(conversation: conversation),
                            // A Foxers-only side chat names its event.
                            if (conversation.foxerEventName case final event?)
                              Text(
                                event,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body(
                                  size: 12,
                                  color: fox.muted,
                                ),
                              ),
                            if (conversation.isVoiceOnly &&
                                (conversation.isGroup || conversation.isInbox))
                              Text(
                                context.l10n.eventChatVoiceOnly,
                                style: AppTypography.body(
                                  size: 12,
                                  color: fox.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Builder(
                builder: (buttonContext) => IconButton(
                  icon: Icon(Icons.more_horiz_rounded, color: fox.ink),
                  tooltip: context.l10n.messageMore,
                  onPressed: () => onMenu(buttonContext),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "typing…" in `primaryText`, else the role and "Online".
class _Subtitle extends ConsumerWidget {
  const _Subtitle({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final role = foxerRoleLabel(l10n, conversation.otherUserRoles);
    final typing = ref.watch(typingProvider).contains(conversation.id);
    final privateVoice = conversation.isVoiceOnly;
    final text = typing
        ? l10n.messageTyping
        : [
            if (privateVoice)
              l10n.voicePrivateSubtitle
            else if (role != null)
              role,
            if (conversation.otherUserOnline) l10n.messageOnline,
          ].join(' · ');
    if (text.isEmpty) return const SizedBox.shrink();
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body(
        size: 12,
        color: typing || privateVoice
            ? fox.primaryText
            : conversation.otherUserOnline
                ? fox.successText
                : fox.muted,
      ),
    );
  }
}

/// "ABOUT THIS BOOKING", its title and a white View ticket pill, in an
/// `InkCard` under the top bar.
class ChatBookingBanner extends StatelessWidget {
  const ChatBookingBanner({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: InkCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowLabel(l10n.messageBookingAbout, color: fox.faint),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle(color: fox.onMedia),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: fox.surface,
                borderRadius: AppRadius.brPill,
              ),
              child: Text(
                l10n.messageViewTicket,
                style: AppTypography.button(color: fox.ink, size: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The message an event chat's Foxers pinned (api#888), above the thread.
class ChatPinnedBanner extends StatelessWidget {
  const ChatPinnedBanner({required this.text, super.key});

  /// What it says; a voice message's label when it has no text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        border: Border.all(color: fox.primarySoftBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.push_pin_rounded, size: 16, color: fox.primaryText),
          const SizedBox(width: 8),
          Text(
            context.l10n.eventChatPinned,
            style: AppTypography.body(
              size: 13,
              color: fox.primaryText,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 13, color: fox.ink),
            ),
          ),
        ],
      ),
    );
  }
}

enum ChatMenuChoice {
  mute,
  pin,
  block,
  report,
  members,
  adminsOnly,
  foxerChats,
  leave,
}

/// The ⋯ popover (HANDOFF `FlowChatMenu`), under the button.
Future<ChatMenuChoice?> showChatMenu(
  BuildContext buttonContext,
  Conversation conversation,
) {
  final l10n = buttonContext.l10n;
  final box = buttonContext.findRenderObject()! as RenderBox;
  final anchor = box.localToGlobal(box.size.bottomRight(Offset.zero));
  return showGeneralDialog<ChatMenuChoice>(
    context: buttonContext,
    barrierDismissible: true,
    barrierLabel:
        MaterialLocalizations.of(buttonContext).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, __) {
      final width = MediaQuery.sizeOf(dialogContext).width;
      return Stack(
        children: [
          Positioned(
            top: anchor.dy + 6,
            right: (width - anchor.dx).clamp(8, width),
            child: FoxPopoverMenu(
              width: 260,
              items: [
                FoxMenuItem(
                  icon: conversation.isMuted
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  label: conversation.isMuted
                      ? l10n.messageUnmute
                      : l10n.messageMute,
                  subtitle: l10n.chatMuteHint,
                  onTap: () =>
                      Navigator.of(dialogContext).pop(ChatMenuChoice.mute),
                ),
                FoxMenuItem(
                  icon: Icons.push_pin_outlined,
                  label: conversation.isPinned
                      ? l10n.messageUnpinChat
                      : l10n.messagePinChat,
                  subtitle: l10n.chatPinHint,
                  onTap: () =>
                      Navigator.of(dialogContext).pop(ChatMenuChoice.pin),
                ),
                // An event's group chat (api#888): who is in it, and for its
                // Foxers the switch that lets only them send.
                if (conversation.bookingId != null || conversation.isFoxerChat)
                  FoxMenuItem(
                    icon: Icons.groups_outlined,
                    label: l10n.eventChatMembers,
                    subtitle: l10n.eventChatMembersHint,
                    onTap: () =>
                        Navigator.of(dialogContext).pop(ChatMenuChoice.members),
                  ),
                // The event's Foxers-only side chats, for its Foxers.
                if (conversation.isChatAdmin && conversation.eventId != null)
                  FoxMenuItem(
                    icon: Icons.forum_outlined,
                    label: l10n.foxerChatsTitle,
                    subtitle: l10n.foxerChatsHint,
                    onTap: () => Navigator.of(dialogContext)
                        .pop(ChatMenuChoice.foxerChats),
                  ),
                if (conversation.isChatAdmin)
                  FoxMenuItem(
                    icon: conversation.adminsOnly
                        ? Icons.record_voice_over_outlined
                        : Icons.voice_over_off_outlined,
                    label: conversation.adminsOnly
                        ? l10n.eventChatAdminsOnlyTurnOff
                        : l10n.eventChatAdminsOnlyTurnOn,
                    subtitle: l10n.eventChatAdminsOnlyHint,
                    onTap: () => Navigator.of(dialogContext)
                        .pop(ChatMenuChoice.adminsOnly),
                  ),
                // A citizen in an old group reads it, and can leave it.
                if (conversation.isReadOnly)
                  FoxMenuItem(
                    icon: Icons.logout_rounded,
                    label: l10n.groupLeave,
                    destructive: true,
                    onTap: () =>
                        Navigator.of(dialogContext).pop(ChatMenuChoice.leave),
                  ),
                if (!conversation.isGroup &&
                    !conversation.isInbox &&
                    conversation.otherUserId != null) ...[
                  FoxMenuItem(
                    icon: Icons.block_rounded,
                    label: l10n.voiceBlockName(conversation.title),
                    destructive: true,
                    onTap: () =>
                        Navigator.of(dialogContext).pop(ChatMenuChoice.block),
                  ),
                  FoxMenuItem(
                    icon: Icons.flag_outlined,
                    label: l10n.voiceReport,
                    destructive: true,
                    onTap: () =>
                        Navigator.of(dialogContext).pop(ChatMenuChoice.report),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}
