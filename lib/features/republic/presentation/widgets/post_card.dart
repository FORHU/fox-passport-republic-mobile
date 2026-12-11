import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/post_extras.dart';
import 'package:flutter_template/features/republic/domain/reaction.dart';
import 'package:flutter_template/features/republic/presentation/widgets/feed_video.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_embeds.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_view_watcher.dart';
import 'package:flutter_template/features/republic/presentation/widgets/reaction_picker.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/formatting/compact_count.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/shared/widgets/post_media.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// "5m", "3h", "2d", or the date once it is older than a week.
String postAge(
  AppLocalizations l10n,
  DateTime? at,
  String locale, {
  DateTime? now,
}) {
  if (at == null) return '';
  final diff = (now ?? DateTime.now()).difference(at);
  if (diff.inMinutes < 1) return l10n.republicJustNow;
  if (diff.inMinutes < 60) return l10n.republicMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.republicHoursAgo(diff.inHours);
  if (diff.inDays < 7) return l10n.republicDaysAgo(diff.inDays);
  return DateFormat.MMMd(locale).format(at);
}

/// A person's avatar: their photo, or their initial.
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({required this.author, this.size = 40, super.key});

  final PostAuthor author;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = author.name.isEmpty ? '?' : author.name;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: author.imageUrl == null
            ? ColoredBox(
                color: context.fox.chip,
                child: Center(
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: AppTypography.display(
                      size: size * 0.4,
                      color: context.fox.ink,
                    ),
                  ),
                ),
              )
            : NetworkImageBox(
                url: author.imageUrl!,
                width: size,
                height: size,
              ),
      ),
    );
  }
}

/// One post, full width like a feed: who and when, the words, the first photo
/// edge to edge, the counts, then Like and Comment.
class PostCard extends StatefulWidget {
  const PostCard({
    required this.post,
    required this.onLike,
    required this.onComments,
    this.onMore,
    this.onAuthor,
    this.onReact,
    this.onReactions,
    this.myUserId,
    this.onVote,
    this.onOpenListing,
    this.onMessage,
    this.onShare,
    this.onSeen,
    this.onHashtag,
    this.onOpenVideo,
    super.key,
  });

  final Post post;

  /// The post's video was tapped: open the videos page at it.
  final VoidCallback? onOpenVideo;
  final VoidCallback onLike;
  final VoidCallback onComments;

  /// Opens the post's ⋯ menu; no button when null.
  final VoidCallback? onMore;

  /// Chosen from the picker a long press on Like opens; no picker when null.
  final ValueChanged<ReactionType>? onReact;

  /// Opens who reacted how, from the counts row.
  final VoidCallback? onReactions;

  /// The author's photo or name was tapped: open their profile.
  final VoidCallback? onAuthor;

  /// Who is looking, to mark their own poll vote.
  final String? myUserId;

  /// A poll option was tapped.
  final ValueChanged<String>? onVote;

  /// The listing a marketplace post points at was opened.
  final VoidCallback? onOpenListing;

  /// "Message" the author about this post or its listing.
  final VoidCallback? onMessage;

  /// Opens Share: repost, send in a message, copy the link.
  final VoidCallback? onShare;

  /// The post has been seen (half on screen for a second), to count a view
  /// (mobile#541). Called at most once; nothing is watched when null.
  final VoidCallback? onSeen;

  /// A `#tag` in the words was tapped; it is passed with its `#`.
  final ValueChanged<String>? onHashtag;

  /// Longer than this and the text folds behind "See more".
  static const foldAt = 280;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final onLike = widget.onLike;
    final onComments = widget.onComments;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final age = postAge(l10n, post.createdAt, locale);
    final fox = context.fox;
    final muted = AppTypography.body(size: 13, color: fox.muted);
    final chips = [
      if (post.type == PostTypes.venueSpotlight)
        StatusChip(label: l10n.republicVenueSpotlight, colors: fox.roleVenue),
    ];

    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // For you marks its one rotating featured post; other lists fall
          // back to the pin.
          if (post.showsFeatured)
            Container(
              color: fox.goldSoft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.star_rounded, size: 16, color: fox.gold),
                  const SizedBox(width: 6),
                  Text(
                    l10n.republicPinned,
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w700,
                      color: fox.socialText,
                    ),
                  ),
                ],
              ),
            ),
          // An older post For you brought back into the mix (app#308): an
          // eyebrow between two hairlines.
          if (post.resurfaced)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(child: Divider(height: 1, color: fox.line)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      l10n.republicFromEarlier,
                      style: AppTypography.label(color: fox.muted),
                    ),
                  ),
                  Expanded(child: Divider(height: 1, color: fox.line)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: widget.onAuthor,
                  child: AuthorAvatar(author: post.author),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onAuthor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.author.name.isEmpty
                              ? '\u2014'
                              : post.author.name,
                          style:
                              AppTypography.display(size: 15, color: fox.ink),
                        ),
                        Text(
                          [
                            if (age.isNotEmpty) age,
                            if (post.edited) l10n.republicEdited,
                          ].join(' \u00b7 '),
                          style: AppTypography.body(size: 12, color: fox.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.onMore != null)
                  IconButton(
                    tooltip: l10n.republicMore,
                    onPressed: widget.onMore,
                    icon: Icon(Icons.more_horiz_rounded, color: fox.muted),
                  ),
              ],
            ),
          ),
          if (chips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Wrap(spacing: 6, runSpacing: 6, children: chips),
            ),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: _Body(
                text: post.content,
                onHashtag: widget.onHashtag,
                expanded: _expanded,
                onToggle: () => setState(() => _expanded = !_expanded),
              ),
            ),
          PostEmbeds(
            post: post,
            myUserId: widget.myUserId,
            onVote: widget.onVote,
            onOpenListing: widget.onOpenListing,
            onMessage: widget.onMessage,
          ),
          if (post.mediaUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            PostMedia(
              urls: post.mediaUrls,
              onVideo: widget.onOpenVideo == null
                  ? null
                  : (_) => widget.onOpenVideo!(),
              // A lone video plays in the feed as it scrolls into view.
              singleVideoBuilder: widget.onOpenVideo == null
                  ? null
                  : (url) => FeedVideo(
                        post: post,
                        url: url,
                        onOpen: widget.onOpenVideo!,
                      ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                InkWell(
                  onTap: post.likesCount > 0 ? widget.onReactions : null,
                  child: Row(
                    children: [
                      if (post.topReactions.isNotEmpty)
                        ReactionStack(reactions: post.topReactions)
                      else
                        Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: fox.primary,
                        ),
                      const SizedBox(width: 4),
                      Text('${post.likesCount}', style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    postActivityLine(
                      l10n,
                      post,
                      locale: Localizations.localeOf(context).toString(),
                    ),
                    key: const ValueKey('post-activity'),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
              ],
            ),
          ),
          if (post.viewsCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  l10n.republicViewsCount(
                    post.viewsCount,
                    compactCount(post.viewsCount, locale: locale),
                  ),
                  key: const ValueKey('post-views'),
                  style: muted,
                ),
              ),
            ),
          Divider(height: 1, color: fox.line),
          Row(
            children: [
              Expanded(
                child: _LikeButton(
                  reaction: post.myReaction,
                  onTap: onLike,
                  onPick: widget.onReact,
                ),
              ),
              Expanded(
                child: _ActionButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: l10n.republicComments,
                  onTap: onComments,
                ),
              ),
              if (widget.onShare != null)
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_outlined,
                    label: l10n.republicShare,
                    onTap: widget.onShare!,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    final onSeen = widget.onSeen;
    if (onSeen == null) return card;
    return PostViewWatcher(postId: post.id, onSeen: onSeen, child: card);
  }
}

/// "3 comments · 2 reposts · 1 sent · 4 shares" (app#303). The comment count
/// always shows, as before; the others only once they are above zero, in
/// short form (1.2K) so the line stays on one row.
String postActivityLine(
  AppLocalizations l10n,
  Post post, {
  String? locale,
}) {
  String short(int n) => compactCount(n, locale: locale);
  return [
    l10n.republicCommentsCount(post.commentsCount),
    if (post.repostsCount > 0)
      l10n.republicRepostsCount(post.repostsCount, short(post.repostsCount)),
    if (post.sendsCount > 0) l10n.republicSendsCount(short(post.sendsCount)),
    if (post.sharesCount > 0)
      l10n.republicSharesCount(post.sharesCount, short(post.sharesCount)),
  ].join(' · ');
}

/// The words of a post, folded behind "See more" when they are long.
class _Body extends StatelessWidget {
  const _Body({
    required this.text,
    required this.expanded,
    required this.onToggle,
    this.onHashtag,
  });

  final String text;
  final ValueChanged<String>? onHashtag;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final long = text.length > PostCard.foldAt;
    final shown = long && !expanded
        ? text.substring(0, PostCard.foldAt).trimRight()
        : text;
    final fox = context.fox;
    return Text.rich(
      TextSpan(
        style: AppTypography.body(size: 14.5, color: fox.ink),
        children: [
          ..._withTags(shown, onHashtag, fox.primaryText),
          if (long) ...[
            TextSpan(text: expanded ? ' ' : '… '),
            TextSpan(
              text: expanded ? l10n.republicSeeLess : l10n.republicSeeMore,
              style: AppTypography.body(
                weight: FontWeight.w700,
                color: fox.muted,
              ),
              recognizer: TapGestureRecognizer()..onTap = onToggle,
            ),
          ],
        ],
      ),
    );
  }
}

/// Comments and Share: an icon and one line of text. The label shrinks to
/// fit rather than wrapping, so three of them share a phone's width.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: fox.muted),
              const SizedBox(width: 8),
              Text(
                label,
                maxLines: 1,
                style: AppTypography.body(
                  color: fox.muted,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A post's most chosen reactions as overlapping emojis, most chosen in
/// front, like the summary under a Facebook post.
class ReactionStack extends StatelessWidget {
  const ReactionStack({required this.reactions, super.key});

  final List<ReactionType> reactions;

  static const double _size = 20;
  static const double _step = 14;

  @override
  Widget build(BuildContext context) {
    final n = reactions.length;
    final fox = context.fox;
    return SizedBox(
      width: _size + _step * (n - 1),
      height: _size,
      child: Stack(
        children: [
          // Drawn last-first so the most chosen sits on top.
          for (var i = n - 1; i >= 0; i--)
            Positioned(
              left: _step * i,
              child: Container(
                key: ValueKey('reaction-${reactions[i].name}'),
                width: _size,
                height: _size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fox.chip,
                  shape: BoxShape.circle,
                  border: Border.all(color: fox.surface, width: 1.5),
                ),
                child: Text(
                  reactions[i].emoji,
                  style: const TextStyle(fontSize: 11, height: 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Like: a tap likes or takes the reaction back; holding it opens the six
/// reactions to slide across (`FlowRepublicReact`). Once reacted it shows
/// that reaction's emoji and name.
class _LikeButton extends StatefulWidget {
  const _LikeButton({
    required this.reaction,
    required this.onTap,
    required this.onPick,
  });

  final ReactionType? reaction;
  final VoidCallback onTap;
  final ValueChanged<ReactionType>? onPick;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> {
  HoldToReact? _hold;

  @override
  void dispose() {
    _hold?.close();
    super.dispose();
  }

  void _start() {
    final onPick = widget.onPick;
    if (onPick == null) return;
    _hold?.close();
    _hold = HoldToReact(
      anchor: context,
      onPick: onPick,
      lit: _LikeFace(reaction: widget.reaction, lit: true),
    )..start();
  }

  @override
  Widget build(BuildContext context) {
    final holdable = widget.onPick != null;
    return Semantics(
      onLongPress: holdable ? _start : null,
      child: GestureDetector(
        onLongPressStart: holdable ? (_) => _start() : null,
        onLongPressMoveUpdate:
            holdable ? (d) => _hold?.move(d.globalPosition) : null,
        onLongPressEnd: holdable ? (d) => _hold?.end(d.globalPosition) : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: widget.onTap,
          child: _LikeFace(reaction: widget.reaction),
        ),
      ),
    );
  }
}

/// What the Like button shows. [lit] is the held button over the scrim.
class _LikeFace extends StatelessWidget {
  const _LikeFace({required this.reaction, this.lit = false});

  final ReactionType? reaction;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final reacted = reaction != null;
    final color = reacted || lit ? fox.primaryStrong : fox.muted;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: lit
          ? BoxDecoration(
              color: fox.surface,
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (reacted)
              Text(reaction!.emoji, style: const TextStyle(fontSize: 18))
            else
              Icon(
                lit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 20,
                color: color,
              ),
            const SizedBox(width: 8),
            Text(
              !reacted ? l10n.republicLike : reactionLabel(l10n, reaction!),
              style: AppTypography.body(
                color: color,
                weight: reacted || lit ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Words with each `@name` in `primaryText` and each `#tag` too, the
/// tag opening a search when [onHashtag] is given.
List<InlineSpan> _withTags(
  String text,
  ValueChanged<String>? onHashtag,
  Color tagColor,
) {
  final spans = <InlineSpan>[];
  var from = 0;
  for (final m in RegExp('[@#][A-Za-z0-9_]{1,32}').allMatches(text)) {
    if (m.start > 0 && !RegExp(r'\s').hasMatch(text[m.start - 1])) continue;
    if (m.start > from) {
      spans.add(TextSpan(text: text.substring(from, m.start)));
    }
    final word = m.group(0)!;
    spans.add(
      TextSpan(
        text: word,
        style: TextStyle(color: tagColor, fontWeight: FontWeight.w700),
        recognizer: word.startsWith('#') && onHashtag != null
            ? (TapGestureRecognizer()..onTap = () => onHashtag(word))
            : null,
      ),
    );
    from = m.end;
  }
  if (from < text.length) spans.add(TextSpan(text: text.substring(from)));
  return spans;
}
