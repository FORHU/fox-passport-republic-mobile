import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/widgets/foxer_chat_sheets.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// An event's Foxers-only side chats that I'm in, and the button that starts
/// one. Only the event's Foxers reach it, from the event's group chat.
class FoxerChatsPage extends ConsumerWidget {
  const FoxerChatsPage({required this.eventId, super.key});

  final String eventId;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final id = await showNewFoxerChatSheet(context, eventId: eventId);
    if (id == null || !context.mounted) return;
    ref
      ..invalidate(foxerChatsProvider(eventId))
      ..invalidate(conversationsProvider);
    await context.push(RouteNames.chat(id));
    ref.invalidate(foxerChatsProvider(eventId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final chats = ref.watch(foxerChatsProvider(eventId));
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  FoxIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.foxerChatsTitle,
                          style: AppTypography.screenTitle(color: fox.ink),
                        ),
                        Text(
                          l10n.foxerChatsHint,
                          style: AppTypography.body(
                            size: 13,
                            color: fox.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: chats.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: fox.primaryStrong),
                ),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () =>
                        ref.invalidate(foxerChatsProvider(eventId)),
                    child: Text(l10n.retry),
                  ),
                ),
                data: (list) => list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            l10n.foxerChatsEmpty,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(color: fox.muted),
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: [for (final c in list) _ChatRow(chat: c)],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FoxButton(
                label: l10n.foxerChatNew,
                icon: Icons.add_rounded,
                expand: true,
                onPressed: () => _start(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.chat});

  final Conversation chat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final last = chat.lastMessage?.trim() ?? '';
    return ListTile(
      onTap: () => context.push(RouteNames.chat(chat.id), extra: chat),
      leading: FoxAvatar(name: chat.title, imageUrl: chat.avatarUrl),
      title: Text(
        chat.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.display(size: 15, color: fox.ink),
      ),
      subtitle: last.isEmpty
          ? null
          : Text(
              last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
      trailing: chat.isClosed
          ? Text(
              l10n.foxerChatClosedTag,
              style: AppTypography.body(
                size: 12,
                color: fox.muted,
                weight: FontWeight.w600,
              ),
            )
          : null,
    );
  }
}
