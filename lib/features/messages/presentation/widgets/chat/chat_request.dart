import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Who is asking, at the top of a message request (HANDOFF
/// `FlowChatRequest`): avatar 72, name and tick, role chip, View profile.
class ChatRequestIntro extends StatelessWidget {
  const ChatRequestIntro({
    required this.conversation,
    required this.onViewProfile,
    super.key,
  });

  final Conversation conversation;

  /// Null when there is no profile to open.
  final VoidCallback? onViewProfile;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final role = foxerRoleLabel(l10n, conversation.otherUserRoles);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        children: [
          FoxAvatar(
            name: conversation.title,
            imageUrl: conversation.avatarUrl,
            size: 72,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  conversation.title,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle(color: fox.ink, size: 18),
                ),
              ),
              if (conversation.otherUserVerified) ...[
                const SizedBox(width: 4),
                const VerifiedTick(),
              ],
            ],
          ),
          if (role != null) ...[
            const SizedBox(height: 6),
            RoleChip(label: role, colors: _roleColors(fox, conversation)),
          ],
          if (onViewProfile != null) ...[
            const SizedBox(height: 12),
            FoxButton(
              label: l10n.chatViewProfile,
              onPressed: onViewProfile,
              variant: FoxButtonVariant.secondary,
              height: 40,
            ),
          ],
        ],
      ),
    );
  }

  static FoxPair _roleColors(FoxColors fox, Conversation conversation) {
    final roles = conversation.otherUserRoles;
    if (roles.contains('venueFoxer')) return fox.roleVenue;
    if (roles.contains('eventFoxer')) return fox.roleEvent;
    return fox.roleProvider;
  }
}

/// In place of the composer on a request: the note, Decline and Accept.
class ChatRequestBar extends StatelessWidget {
  const ChatRequestBar({
    required this.name,
    required this.onDecline,
    required this.onAccept,
    super.key,
  });

  final String name;
  final VoidCallback onDecline;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.chatRequestNote(name),
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.messageRequestDecline,
                  onPressed: onDecline,
                  variant: FoxButtonVariant.dangerOutline,
                  expand: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FoxButton(
                  label: l10n.messageRequestAccept,
                  onPressed: onAccept,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Over the composer of a message request I sent: it waits for the other
/// person, and until they accept or reply, my first message is the only one.
class ChatRequestWaitingBar extends StatelessWidget {
  const ChatRequestWaitingBar({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: Row(
        children: [
          Icon(Icons.hourglass_top_rounded, size: 18, color: fox.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.chatRequestWaiting(name),
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ),
        ],
      ),
    );
  }
}
