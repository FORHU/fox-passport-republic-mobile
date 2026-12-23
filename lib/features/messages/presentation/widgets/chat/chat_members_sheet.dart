import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Who is in an event's group chat (api#888): its Foxers first, with their
/// part in it, then the citizens going. A Foxer sees "Take out of chat" on
/// each citizen; [onRemove] resolves to whether they are out. Tapping
/// someone closes the sheet and calls [onOpen], for their profile.
Future<void> showChatMembersSheet(
  BuildContext context, {
  required Conversation conversation,
  required Future<bool> Function(ChatMember member) onRemove,
  required ValueChanged<ChatMember> onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.fox.surface,
    barrierColor: context.fox.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ChatMembersSheet(
      conversation: conversation,
      onRemove: onRemove,
      onOpen: onOpen,
    ),
  );
}

class ChatMembersSheet extends StatefulWidget {
  const ChatMembersSheet({
    required this.conversation,
    required this.onRemove,
    required this.onOpen,
    super.key,
  });

  final Conversation conversation;
  final Future<bool> Function(ChatMember member) onRemove;
  final ValueChanged<ChatMember> onOpen;

  @override
  State<ChatMembersSheet> createState() => _ChatMembersSheetState();
}

class _ChatMembersSheetState extends State<ChatMembersSheet> {
  late final List<ChatMember> _members = [...widget.conversation.members]
    ..sort((a, b) => a.role.index.compareTo(b.role.index));
  final Set<String> _busy = {};

  Future<void> _remove(ChatMember member) async {
    setState(() => _busy.add(member.id));
    final out = await widget.onRemove(member);
    if (!mounted) return;
    setState(() {
      _busy.remove(member.id);
      if (out) _members.removeWhere((m) => m.id == member.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final admin = widget.conversation.isChatAdmin;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.eventChatMembers,
                      style: AppTypography.display(size: 20, color: fox.ink),
                    ),
                  ),
                  FoxIconButton(
                    icon: Icons.close_rounded,
                    tooltip: l10n.bookClose,
                    onPressed: () => Navigator.of(context).pop(),
                    size: 40,
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final m in _members)
                    ListTile(
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onOpen(m);
                      },
                      leading: FoxAvatar(name: m.name, imageUrl: m.imgId),
                      title: Text(
                        m.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(size: 15, color: fox.ink),
                      ),
                      subtitle: switch (m.role) {
                        ChatRole.owner => _role(l10n.eventChatRoleOwner),
                        ChatRole.admin => _role(l10n.eventChatRoleAdmin),
                        ChatRole.member => null,
                      },
                      trailing: admin && m.role == ChatRole.member
                          ? IconButton(
                              tooltip: l10n.eventChatRemove,
                              icon: Icon(
                                Icons.person_remove_outlined,
                                color: fox.danger,
                              ),
                              onPressed: _busy.contains(m.id)
                                  ? null
                                  : () => _remove(m),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _role(String label) => Text(
        label,
        style: AppTypography.body(
          size: 12,
          color: context.fox.socialText,
          weight: FontWeight.w600,
        ),
      );
}
