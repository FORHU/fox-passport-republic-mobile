import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/media_viewer.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// A day in the chat ("TODAY", "YESTERDAY", "12 DEC"), as a `chip` pill.
class ChatDatePill extends StatelessWidget {
  const ChatDatePill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: fox.chip,
            borderRadius: AppRadius.brPill,
          ),
          child: Text(
            label.toUpperCase(),
            style: AppTypography.eyebrow(color: fox.muted),
          ),
        ),
      ),
    );
  }
}

/// One message (HANDOFF `FlowChat`): theirs a `surface` bubble on the left,
/// yours a `primaryStrong` bubble on the right, with the time under it and
/// reaction chips over its bottom edge.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    required this.isMine,
    this.onLongPress,
    this.showTime = true,
    this.senderName,
    super.key,
  });

  final ChatMessage message;
  final bool isMine;
  final VoidCallback? onLongPress;

  /// Who sent it, shown over its photos when they open full screen.
  final String? senderName;

  /// Off for the lifted copy while a message is held.
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Text(
            message.content,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 12, color: fox.muted),
          ),
        ),
      );
    }
    final ink = isMine ? fox.onPrimary : fox.ink;
    final time = DateFormat.jm(Localizations.localeOf(context).toString())
        .format(message.createdAt.toLocal());
    final hasReactions = message.reactions.isNotEmpty;
    final photos = message.attachmentUrls
        .where((url) => url != message.voice?.url)
        .toList(growable: false);
    final hasBody = message.replyToContent != null ||
        message.sharedPost != null ||
        message.content.isNotEmpty ||
        message.voice != null ||
        photos.isEmpty;
    final body = Container(
      constraints: const BoxConstraints(maxWidth: 290),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? fox.primaryStrong : fox.surface,
        border: isMine ? null : Border.all(color: fox.line),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMine ? 18 : 6),
          bottomRight: Radius.circular(isMine ? 6 : 18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.replyToContent != null)
            _Quote(text: message.replyToContent!, mine: isMine),
          if (message.sharedPost != null)
            SharedPostCard(post: message.sharedPost!, mine: isMine),
          if (message.content.isNotEmpty)
            Text(message.content, style: AppTypography.body(color: ink)),
          if (message.voice case final voice?)
            VoicePill(
              key: ValueKey(voice.url),
              note: voice,
              tone: isMine ? VoicePillTone.mine : VoicePillTone.theirs,
            ),
        ],
      ),
    );
    // Photos sit outside the bubble, in their own shape, with any text in a
    // bubble under them.
    final bubble = Column(
      crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (photos.isNotEmpty)
          ChatAttachments(urls: photos, sender: senderName),
        if (photos.isNotEmpty && hasBody) const SizedBox(height: 4),
        if (hasBody) body,
      ],
    );
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onLongPress: onLongPress,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: hasReactions ? 14 : 0),
                    child: bubble,
                  ),
                  if (hasReactions)
                    Positioned(
                      bottom: 0,
                      right: isMine ? null : 8,
                      left: isMine ? 8 : null,
                      child: _Reactions(reactions: message.reactions),
                    ),
                ],
              ),
            ),
            if (showTime)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Text(
                  message.isEdited
                      ? '$time · ${l10n.messageEditedSuffix}'
                      : time,
                  style: AppTypography.caption(color: fox.faint, size: 11),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Someone else's message in a group, laid out as Discord does: on the first
/// of a run, a 40 dp face level with their name, the message under the name;
/// later ones in the run line up under the name. Tapping face or name opens
/// their profile.
class GroupSenderRow extends StatelessWidget {
  const GroupSenderRow({
    required this.name,
    required this.child,
    this.imageUrl,
    this.time,
    this.first = true,
    this.onOpen,
    super.key,
  });

  final String name;
  final String? imageUrl;

  /// When the run started, shown beside the name; the messages under it
  /// carry no time of their own.
  final DateTime? time;

  /// The first of a run: the face and name show; later ones leave the room.
  final bool first;
  final VoidCallback? onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final named = first && name.isNotEmpty;
    final at = time;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: first
              ? GestureDetector(
                  onTap: onOpen,
                  child: FoxAvatar(
                    name: name.isEmpty ? null : name,
                    imageUrl: imageUrl,
                    size: 40,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (named)
                GestureDetector(
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardTitle(color: fox.ink),
                          ),
                        ),
                        if (at != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            DateFormat.jm(
                              Localizations.localeOf(context).toString(),
                            ).format(at.toLocal()),
                            style: AppTypography.caption(
                              color: fox.faint,
                              size: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              child,
            ],
          ),
        ),
      ],
    );
    // A new run stands apart from the one before it.
    return first
        ? Padding(padding: const EdgeInsets.only(top: 12), child: row)
        : row;
  }
}

/// The message being replied to, inside the bubble.
class _Quote extends StatelessWidget {
  const _Quote({required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: mine ? fox.onPrimary.withValues(alpha: 0.16) : fox.ground,
        borderRadius: AppRadius.brXs,
        border: Border(
          left: BorderSide(
            color: mine ? fox.onPrimary : fox.primaryStrong,
            width: 3,
          ),
        ),
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body(
          size: 12,
          color: mine ? fox.onPrimary : fox.muted,
        ),
      ),
    );
  }
}

class _Reactions extends StatelessWidget {
  const _Reactions({required this.reactions});

  final List<MessageReaction> reactions;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Wrap(
      spacing: 4,
      children: [
        for (final reaction in reactions)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: fox.surface,
              borderRadius: AppRadius.brPill,
              border: Border.all(color: fox.line),
            ),
            child: Text(
              '${reaction.emoji} ${reaction.count}',
              style: AppTypography.body(size: 12, color: fox.ink),
            ),
          ),
      ],
    );
  }
}

/// "typing…" as a bubble with three dots.
class ChatTypingBubble extends StatelessWidget {
  const ChatTypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: context.l10n.messageTyping,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: fox.surface,
            border: Border.all(color: fox.line),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(6),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 7,
                  height: 7,
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: fox.faint,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The photos in a message, opening full screen under the [sender]'s name.
/// One photo keeps its own shape (240 wide, 120 to 360 tall); several make a
/// 2-column grid of square cells.
class ChatAttachments extends StatelessWidget {
  const ChatAttachments({required this.urls, this.sender, super.key});

  final List<String> urls;
  final String? sender;

  void _open(BuildContext context, int index) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) =>
              MediaViewer(urls: urls, initialIndex: index, title: sender),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return GestureDetector(
        onTap: () => _open(context, 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120, maxHeight: 360),
          // A faint edge keeps a pale photo from melting into the chat.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.photoOutlineDark
                    : AppColors.photoOutline,
              ),
            ),
            child: NetworkImageBox(
              url: urls.single,
              width: 240,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 110.0 * 2 + 3,
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: [
          for (var i = 0; i < urls.length; i++)
            GestureDetector(
              onTap: () => _open(context, i),
              child: NetworkImageBox(
                url: urls[i],
                width: 110,
                height: 110,
                borderRadius: AppRadius.brXs,
              ),
            ),
        ],
      ),
    );
  }
}

/// A Republic post sent in a chat: author, image strip and two lines of text.
class SharedPostCard extends StatelessWidget {
  const SharedPostCard({required this.post, this.mine = false, super.key});

  final SharedPost post;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    // A tap opens the post itself (mobile#482); a long press still reaches
    // the message bubble's own actions.
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('shared-post-${post.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(RouteNames.republicPost(post.id)),
        child: Container(
          width: 230,
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: AppRadius.brTile,
            border: Border.all(
              color: mine ? fox.primaryStrong : fox.line,
              width: mine ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (post.imageUrl != null)
                NetworkImageBox(url: post.imageUrl!, width: 230, height: 96),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w700,
                        color: fox.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.content.isEmpty
                          ? l10n.republicSharedPost
                          : post.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
