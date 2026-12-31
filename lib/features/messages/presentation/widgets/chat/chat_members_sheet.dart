import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Who is in an event's group chat (api#888): its Foxers first, with their
/// part in it, then the citizens going. A Foxer sees "Take out of chat" on
/// each citizen; [onRemove] resolves to whether they are out. Tapping
/// someone closes the sheet and calls [onOpen], for their profile. Everyone
/// but me ([meId]) has Report and Block under a menu, which close the sheet
/// and call [onReport] or [onBlock].
///
/// In a Foxers-only side chat, whoever started it and the organizer take out
/// anyone but its starter, and [onAdd] adds more of the event's Foxers.
Future<void> showChatMembersSheet(
  BuildContext context, {
  required Conversation conversation,
  required Future<bool> Function(ChatMember member) onRemove,
  required ValueChanged<ChatMember> onOpen,
  VoidCallback? onAdd,
  String? meId,
  ValueChanged<ChatMember>? onReport,
  ValueChanged<ChatMember>? onBlock,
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
      onAdd: onAdd,
      meId: meId,
      onReport: onReport,
      onBlock: onBlock,
    ),
  );
}

class ChatMembersSheet extends StatefulWidget {
  const ChatMembersSheet({
    required this.conversation,
    required this.onRemove,
    required this.onOpen,
    this.onAdd,
    this.meId,
    this.onReport,
    this.onBlock,
    super.key,
  });

  final Conversation conversation;
  final Future<bool> Function(ChatMember member) onRemove;
  final ValueChanged<ChatMember> onOpen;
  final VoidCallback? onAdd;
  final String? meId;
  final ValueChanged<ChatMember>? onReport;
  final ValueChanged<ChatMember>? onBlock;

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
    final chat = widget.conversation;
    final side = chat.isFoxerChat;
    bool canRemove(ChatMember m) => side
        ? chat.canManageFoxerChat && m.role != ChatRole.owner
        : chat.isChatAdmin && m.role == ChatRole.member;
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
                  if (side && chat.canManageFoxerChat && widget.onAdd != null)
                    FoxIconButton(
                      icon: Icons.person_add_alt_1_outlined,
                      tooltip: l10n.foxerChatAdd,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onAdd!();
                      },
                      size: 40,
                    ),
                  const SizedBox(width: 8),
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
                        ChatRole.owner => _role(
                            side
                                ? l10n.foxerChatRoleOwner
                                : l10n.eventChatRoleOwner,
                          ),
                        ChatRole.admin => _role(
                            side
                                ? l10n.foxerChatRoleAdmin
                                : l10n.eventChatRoleAdmin,
                          ),
                        ChatRole.member => null,
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canRemove(m))
                            IconButton(
                              tooltip: l10n.eventChatRemove,
                              icon: Icon(
                                Icons.person_remove_outlined,
                                color: fox.danger,
                              ),
                              onPressed: _busy.contains(m.id)
                                  ? null
                                  : () => _remove(m),
                            ),
                          if (m.id != widget.meId &&
                              (widget.onReport != null ||
                                  widget.onBlock != null))
                            _MemberMenu(
                              member: m,
                              onReport: widget.onReport,
                              onBlock: widget.onBlock,
                            ),
                        ],
                      ),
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

enum _MemberChoice { report, block }

/// Report and Block for one member. Choosing either closes the sheet first.
class _MemberMenu extends StatelessWidget {
  const _MemberMenu({
    required this.member,
    required this.onReport,
    required this.onBlock,
  });

  final ChatMember member;
  final ValueChanged<ChatMember>? onReport;
  final ValueChanged<ChatMember>? onBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return PopupMenuButton<_MemberChoice>(
      tooltip: l10n.chatMemberMore(member.name),
      icon: Icon(Icons.more_horiz_rounded, color: fox.muted),
      color: fox.surface,
      onSelected: (choice) {
        Navigator.of(context).pop();
        switch (choice) {
          case _MemberChoice.report:
            onReport?.call(member);
          case _MemberChoice.block:
            onBlock?.call(member);
        }
      },
      itemBuilder: (_) => [
        if (onReport != null)
          PopupMenuItem(
            value: _MemberChoice.report,
            child: Text(
              l10n.voiceReport,
              style: AppTypography.body(color: fox.danger),
            ),
          ),
        if (onBlock != null)
          PopupMenuItem(
            value: _MemberChoice.block,
            child: Text(
              l10n.voiceBlockName(member.name),
              style: AppTypography.body(color: fox.danger),
            ),
          ),
      ],
    );
  }
}
