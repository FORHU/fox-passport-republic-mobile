import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// What the share sheet's buttons do, other than sending in a chat (the
/// sheet sends those itself).
enum ShareAction {
  repost,
  save,
  planLike,
  copyLink,
  textMessage,
  email,
  notInterested,
  report,
}

/// What happened in the share sheet: the button chosen, and how many chats
/// the post was sent to.
class ShareResult {
  const ShareResult({this.action, this.sent = 0});

  final ShareAction? action;
  final int sent;
}

/// The Share sheet (HANDOFF Phase 3, `FlowShare`): send in Messages, then
/// what can be done on FoxPassport, then outside it, then Not interested and
/// Report.
Future<ShareResult> showShareSheet(
  BuildContext context, {
  required Post post,
  required bool canRepost,
  required bool canCopyLink,
  required bool isOwner,
}) async {
  final result = await showFoxSheet<ShareResult>(
    context: context,
    title: context.l10n.shareTitle,
    builder: (_) => _ShareSheet(
      post: post,
      canRepost: canRepost,
      canCopyLink: canCopyLink,
      isOwner: isOwner,
    ),
  );
  return result ?? const ShareResult();
}

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({
    required this.post,
    required this.canRepost,
    required this.canCopyLink,
    required this.isOwner,
  });

  final Post post;
  final bool canRepost;
  final bool canCopyLink;
  final bool isOwner;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _message = TextEditingController();
  final _selected = <String>{};
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    final sent = await sendToChats(
      context,
      ref,
      _selected,
      _message.text.trim(),
      sharedPostId: widget.post.id,
    );
    if (!mounted) return;
    if (sent > 0) {
      Navigator.pop(context, ShareResult(sent: sent));
    } else {
      setState(() => _sending = false);
    }
  }

  void _pick(ShareAction action) =>
      Navigator.pop(context, ShareResult(action: action));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final post = widget.post;
    return SheetBody(
      children: [
        EyebrowLabel(l10n.shareSendInMessages),
        const SizedBox(height: 8),
        ChatPicker(
          selected: _selected,
          enabled: !_sending,
          onToggle: (id) => setState(() {
            if (!_selected.remove(id)) _selected.add(id);
          }),
        ),
        if (_selected.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PostPreview(post: post),
          const SizedBox(height: 8),
          _MessageField(controller: _message),
          const SizedBox(height: 8),
          FoxButton(
            label: l10n.shareSendTo(_selected.length),
            onPressed: _sending ? null : _send,
          ),
        ],
        const SizedBox(height: 20),
        EyebrowLabel(l10n.shareOnFoxPassport),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (widget.canRepost)
              ShareTile(
                icon: Icons.repeat_rounded,
                label: l10n.republicRepost,
                onTap: () => _pick(ShareAction.repost),
              ),
            ShareTile(
              icon: post.isSavedByMe
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              label: post.isSavedByMe
                  ? l10n.republicMenuUnsave
                  : l10n.republicMenuSave,
              onTap: () => _pick(ShareAction.save),
            ),
            if (post.listing != null)
              ShareTile(
                icon: Icons.event_available_outlined,
                label: l10n.sharePlanLike,
                onTap: () => _pick(ShareAction.planLike),
              ),
          ],
        ),
        if (widget.canCopyLink) ...[
          const SizedBox(height: 20),
          EyebrowLabel(l10n.shareOutside),
          const SizedBox(height: 8),
          ShareOutsideRow(onPick: _pick),
        ],
        if (!widget.isOwner) ...[
          const SizedBox(height: 12),
          Divider(color: context.fox.line, height: 24),
          SheetRow(
            icon: Icons.visibility_off_outlined,
            label: l10n.shareNotInterested,
            onTap: () => _pick(ShareAction.notInterested),
          ),
          SheetRow(
            icon: Icons.flag_outlined,
            label: l10n.republicMenuReport,
            danger: true,
            onTap: () => _pick(ShareAction.report),
          ),
        ],
      ],
    );
  }
}

/// Copy link, Text message and Email: the ways out of FoxPassport the app can
/// open without a share plugin.
// shortcut: no "More apps" (the system share sheet) until share_plus is added.
class ShareOutsideRow extends StatelessWidget {
  const ShareOutsideRow({required this.onPick, super.key});

  final ValueChanged<ShareAction> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ShareTile(
          icon: Icons.link_rounded,
          label: l10n.republicMenuCopyLink,
          onTap: () => onPick(ShareAction.copyLink),
        ),
        ShareTile(
          icon: Icons.sms_outlined,
          label: l10n.shareTextMessage,
          onTap: () => onPick(ShareAction.textMessage),
        ),
        ShareTile(
          icon: Icons.mail_outline_rounded,
          label: l10n.shareEmail,
          onTap: () => onPick(ShareAction.email),
        ),
      ],
    );
  }
}

/// Sends [text] (and [sharedPostId], if any) to each chat in [ids]. Says why
/// when it fails, and returns how many chats it went to.
Future<int> sendToChats(
  BuildContext context,
  WidgetRef ref,
  Set<String> ids,
  String text, {
  String? sharedPostId,
}) async {
  final l10n = context.l10n;
  final repo = ref.read(messagesRepositoryProvider);
  final chats = ref.read(conversationsProvider).asData?.value ?? [];
  var sent = 0;
  var noteLeftOut = false;
  try {
    for (final id in ids) {
      // Between two citizens a post goes alone: nothing typed (api#657).
      final voice =
          sharedPostId != null && chats.any((c) => c.id == id && c.voiceOnly);
      if (voice && text.isNotEmpty) noteLeftOut = true;
      await repo.sendMessage(id, voice ? '' : text, sharedPostId: sharedPostId);
      sent++;
    }
    ref.invalidate(conversationsProvider);
    if (noteLeftOut && context.mounted) {
      showTopToast(context, l10n.republicSendNoteLeftOut);
    }
  } on Object catch (e) {
    if (context.mounted) {
      showTopToast(
        context,
        e is AppException ? e.message : l10n.republicSendPostFailed,
      );
    }
  }
  return sent;
}

/// A search field and a row of the chats you can send to (accepted chats,
/// not venue or event inboxes or event group chats); tap one to pick it,
/// again to drop it.
class ChatPicker extends ConsumerStatefulWidget {
  const ChatPicker({
    required this.selected,
    required this.onToggle,
    this.enabled = true,
    super.key,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final bool enabled;

  @override
  ConsumerState<ChatPicker> createState() => _ChatPickerState();
}

class _ChatPickerState extends ConsumerState<ChatPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final chats = ref.watch(conversationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          style: AppTypography.body(color: fox.ink),
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: Icon(Icons.search_rounded, color: fox.muted),
            hintText: l10n.republicSendSearch,
            hintStyle: AppTypography.body(color: fox.muted),
            filled: true,
            fillColor: fox.chip,
            border: OutlineInputBorder(
              borderRadius: AppRadius.brPill,
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: chats.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: fox.primaryStrong),
            ),
            error: (_, __) => Center(
              child: TextButton(
                onPressed: () => ref.invalidate(conversationsProvider),
                child: Text(l10n.retry),
              ),
            ),
            data: (all) {
              final list = [
                for (final c in all)
                  // An event's group chat takes voice messages only.
                  if (!c.isInbox &&
                      c.bookingId == null &&
                      c.status == 'accepted' &&
                      c.title.toLowerCase().contains(_query))
                    c,
              ];
              if (list.isEmpty) {
                return Center(
                  child: Text(
                    l10n.republicSendNoChats,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(size: 13, color: fox.muted),
                  ),
                );
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _ChatChoice(
                  chat: list[i],
                  selected: widget.selected.contains(list[i].id),
                  onTap:
                      widget.enabled ? () => widget.onToggle(list[i].id) : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChatChoice extends StatelessWidget {
  const _ChatChoice({
    required this.chat,
    required this.selected,
    required this.onTap,
  });

  final Conversation chat;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 64,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  FoxAvatar(
                    name: chat.isGroup && chat.avatarUrl == null
                        ? null
                        : chat.title,
                    imageUrl: chat.avatarUrl,
                    size: 52,
                    ring: selected,
                  ),
                  if (selected)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: fox.primaryStrong,
                          shape: BoxShape.circle,
                          border: Border.all(color: fox.surface, width: 2),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: fox.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                chat.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 11.5, color: fox.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round icon with its label under it.
class ShareTile extends StatelessWidget {
  const ShareTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: fox.chip,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: fox.ink),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 11.5, color: fox.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// A plain row in a sheet: an icon and a label, red for a danger action.
class SheetRow extends StatelessWidget {
  const SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final color = danger ? fox.danger : fox.ink;
    // Its own Material, so the splash shows over the sheet's colour.
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: color),
        title: Text(label, style: AppTypography.body(color: color)),
        onTap: onTap,
      ),
    );
  }
}

class _PostPreview extends StatelessWidget {
  const _PostPreview({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: AppRadius.brTile,
        border: Border.all(color: fox.line),
      ),
      child: Row(
        children: [
          FoxAvatar(
            name: post.author.name,
            imageUrl: post.author.imageUrl,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.author.name,
                  style: AppTypography.display(size: 13, color: fox.ink),
                ),
                if (post.content.isNotEmpty)
                  Text(
                    post.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12.5, color: fox.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageField extends StatelessWidget {
  const _MessageField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return TextField(
      controller: controller,
      maxLength: 500,
      buildCounter: (
        _, {
        required currentLength,
        required isFocused,
        maxLength,
      }) =>
          null,
      style: AppTypography.body(color: fox.ink),
      decoration: InputDecoration(
        hintText: context.l10n.republicSendCaptionHint,
        hintStyle: AppTypography.body(color: fox.muted),
        filled: true,
        fillColor: fox.ground,
        border: OutlineInputBorder(
          borderRadius: AppRadius.brTile,
          borderSide: BorderSide(color: fox.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brTile,
          borderSide: BorderSide(color: fox.line),
        ),
      ),
    );
  }
}

/// A sheet's content that scrolls when it is taller than the screen, and
/// moves up over the keyboard.
class SheetBody extends StatelessWidget {
  const SheetBody({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}
