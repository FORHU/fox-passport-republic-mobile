import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_card.dart';
import 'package:flutter_template/features/republic/presentation/widgets/share_sheets.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/voice_recorder_bar.dart';
import 'package:flutter_template/shared/voice/widgets/voice_transcript.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// What happened while the comments were open, so the post can follow: how
/// many comments were added, and whether any was deleted.
class CommentsResult {
  const CommentsResult({this.added = 0, this.removed = false});

  final int added;
  final bool removed;
}

/// A post's comments, the TikTok way (HANDOFF Phase 3, `FlowComments`):
/// rows with a like on the right, replies one level in, and a field to add
/// one. [creatorId] is the post's author, whose comments carry a Creator
/// badge; [link] gives the post's web address (null when there is none),
/// for sharing a comment outside.
Future<CommentsResult> showCommentsSheet(
  BuildContext context, {
  required String postId,
  required bool signedIn,
  String? creatorId,
  String? Function()? link,
}) async {
  // Colour, scrim, top radius and the drag handle come from the sheet theme.
  final result = await showModalBottomSheet<CommentsResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _Comments(
      postId: postId,
      signedIn: signedIn,
      creatorId: creatorId,
      link: link,
    ),
  );
  return result ?? const CommentsResult();
}

class _Comments extends ConsumerStatefulWidget {
  const _Comments({
    required this.postId,
    required this.signedIn,
    this.creatorId,
    this.link,
  });

  final String postId;
  final bool signedIn;
  final String? creatorId;
  final String? Function()? link;

  @override
  ConsumerState<_Comments> createState() => _CommentsState();
}

/// Which comments the chips under the title show.
enum _Filter { all, voice, text }

class _CommentsState extends ConsumerState<_Comments> {
  final _field = TextEditingController();
  _Filter _filter = _Filter.all;
  final _focus = FocusNode();
  bool _busy = false;
  int _added = 0;
  bool _removed = false;

  /// A voice comment is being recorded or waits to be sent.
  final _voiceDraft = ValueNotifier<bool>(false);

  /// The top-level comment being replied to, or the one being edited.
  PostComment? _replyTo;
  PostComment? _editing;

  /// Comments whose replies are all showing.
  final _expanded = <String>{};

  /// Likes the person just tapped, shown before the list is read again:
  /// comment id to (liked, count).
  final _likes = <String, ({bool liked, int count})>{};

  @override
  void initState() {
    super.initState();
    // The mic gives way to Send once something is typed.
    _field.addListener(_typed);
  }

  bool _hasText = false;

  void _typed() {
    final has = _field.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  @override
  void dispose() {
    _field
      ..removeListener(_typed)
      ..dispose();
    _focus.dispose();
    _voiceDraft.dispose();
    super.dispose();
  }

  RepublicRepository get _repo => ref.read(republicRepositoryProvider);

  void _fail(Object e, String fallback) {
    if (!mounted) return;
    showTopToast(context, e is AppException ? e.message : fallback);
  }

  void _clearMode() {
    _replyTo = null;
    _editing = null;
    _field.clear();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final text = _field.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final editing = _editing;
      if (editing != null) {
        await _repo.editComment(widget.postId, editing.id, text);
      } else {
        await _repo.addComment(widget.postId, text, parentId: _replyTo?.id);
        _added++;
      }
      _clearMode();
      ref.invalidate(postCommentsProvider(widget.postId));
    } on Object catch (e) {
      _fail(e, l10n.republicCommentFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Posts a voice comment, as a reply when one is being written. False
  /// keeps the recording in review, to send again.
  Future<bool> _sendVoice(VoiceRecording recording) async {
    final l10n = context.l10n;
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await _repo.addVoiceComment(
        widget.postId,
        recording,
        parentId: _replyTo?.id,
      );
      _added++;
      if (mounted) setState(_clearMode);
      ref.invalidate(postCommentsProvider(widget.postId));
      return true;
    } on Object catch (e) {
      _fail(e, l10n.republicCommentFailed);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Closes the sheet, asking first when a voice comment would be lost.
  Future<void> _close() async {
    if (_voiceDraft.value) {
      final l10n = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.commentsDiscardVoiceTitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commentsKeep),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commentsDiscard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    Navigator.pop(context, CommentsResult(added: _added, removed: _removed));
  }

  Future<void> _like(PostComment c) async {
    final l10n = context.l10n;
    if (!widget.signedIn) {
      showTopToast(context, l10n.signInToContinue);
      return;
    }
    final before = _likes[c.id] ?? (liked: c.isLikedByMe, count: c.likesCount);
    // Shown at once; put back if the server refuses.
    setState(() {
      _likes[c.id] = (
        liked: !before.liked,
        count: (before.count + (before.liked ? -1 : 1)).clamp(0, 1 << 30),
      );
    });
    try {
      final now = await _repo.toggleCommentLike(widget.postId, c.id);
      if (mounted) setState(() => _likes[c.id] = now);
    } on Object {
      if (mounted) {
        setState(() => _likes[c.id] = before);
        showTopToast(context, l10n.republicLikeFailed);
      }
    }
  }

  /// Replies go under the top-level comment, so a reply to a reply goes to
  /// its parent and starts with an @ to the person answered.
  void _reply(PostComment c, PostComment parent) {
    setState(() {
      _clearMode();
      _replyTo = parent;
      if (c.id != parent.id) {
        _field.text = '@${c.author.name} ';
        _field.selection = TextSelection.collapsed(offset: _field.text.length);
      }
    });
    _focus.requestFocus();
  }

  void _edit(PostComment c) {
    setState(() {
      _clearMode();
      _editing = c;
      _field.text = c.content;
    });
    _focus.requestFocus();
  }

  /// Puts an @ where the cursor is, with a space before it if needed.
  void _mention() {
    final text = _field.text;
    final at = _field.selection.isValid ? _field.selection.start : text.length;
    final insert = at > 0 && text[at - 1] != ' ' ? ' @' : '@';
    _field
      ..text = text.replaceRange(at, at, insert)
      ..selection = TextSelection.collapsed(offset: at + insert.length);
    _focus.requestFocus();
  }

  Future<void> _delete(PostComment c) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.republicDeleteCommentTitle),
        content: Text(l10n.republicDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.republicCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.republicDeleteConfirm),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    try {
      await _repo.deleteComment(widget.postId, c.id);
      _removed = true;
      if (_editing?.id == c.id || _replyTo?.id == c.id) {
        setState(_clearMode);
      }
      ref.invalidate(postCommentsProvider(widget.postId));
    } on Object catch (e) {
      _fail(e, l10n.republicActionFailed);
    }
  }

  /// The long-press menu (`FlowCommentMenu`) and what was picked in it.
  Future<void> _menu(
    PostComment c,
    PostComment parent, {
    required bool isMine,
  }) async {
    final l10n = context.l10n;
    final link = widget.link?.call();
    final picked = await showFoxSheet<_CommentPick>(
      context: context,
      builder: (_) => _CommentMenu(
        comment: c,
        postId: widget.postId,
        isMine: isMine,
        canReply: widget.signedIn,
        canShareOutside: link != null,
      ),
    );
    if (picked == null || !mounted) return;
    switch (picked) {
      case _CommentPick.reply:
        _reply(c, parent);
      case _CommentPick.copyText:
        await Clipboard.setData(ClipboardData(text: c.content));
        if (mounted) showTopToast(context, l10n.commentsCopied);
      case _CommentPick.edit:
        _edit(c);
      case _CommentPick.delete:
        await _delete(c);
      case _CommentPick.sent:
        showTopToast(context, l10n.republicPostSent);
      case _CommentPick.copyLink:
        await Clipboard.setData(ClipboardData(text: link!));
        if (mounted) showTopToast(context, l10n.republicLinkCopied);
      case _CommentPick.textMessage:
        await _open(Uri(scheme: 'sms', queryParameters: {'body': link}));
      case _CommentPick.email:
        await _open(Uri(scheme: 'mailto', queryParameters: {'body': link}));
    }
  }

  Future<void> _open(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } on Object {
      opened = false;
    }
    if (!opened && mounted) {
      showTopToast(context, context.l10n.republicActionFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final comments = ref.watch(postCommentsProvider(widget.postId));
    final me = ref.watch(authControllerProvider.select((s) => s.user));
    final voiceOn = ref.watch(voiceRequestsOnProvider);
    final counts = comments.asData?.value.counts;
    final total = counts?.all;

    Widget row(PostComment c, PostComment parent, {required bool isReply}) {
      final isMine = me != null && me.id == c.author.id;
      return _CommentRow(
        comment: c,
        locale: locale,
        isReply: isReply,
        isMine: isMine,
        isCreator: widget.creatorId != null && c.author.id == widget.creatorId,
        isPinnedRow: c.pinned && !isReply,
        // Their Voice card, over the comments.
        onAuthor: voiceOn && widget.signedIn && !c.author.isDeleted
            ? () => context.push<void>(
                  RouteNames.voiceCard(c.author.id, widget.postId),
                )
            : null,
        likes: _likes[c.id] ?? (liked: c.isLikedByMe, count: c.likesCount),
        canReply: widget.signedIn,
        onLike: () => _like(c),
        onReply: () => _reply(c, parent),
        onMenu: () => _menu(c, parent, isMine: isMine),
      );
    }

    final banner = _editing != null
        ? l10n.republicEditingComment
        : _replyTo != null
            ? l10n.republicReplyingTo(_replyTo!.author.name)
            : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          // About 640 on a phone, never more than most of the screen.
          height: (MediaQuery.of(context).size.height * 0.8).clamp(0, 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                child: Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(
                      child: Text(
                        total == null
                            ? l10n.republicComments
                            : l10n.republicCommentsCount(total),
                        textAlign: TextAlign.center,
                        style: AppTypography.sheetTitle(color: fox.ink),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(Icons.close_rounded, color: fox.ink),
                    ),
                  ],
                ),
              ),
              if (counts != null && counts.voice > 0)
                _FilterChips(
                  counts: counts,
                  filter: _filter,
                  onPick: (f) => setState(() => _filter = f),
                ),
              Expanded(
                child: comments.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: fox.primaryStrong),
                  ),
                  error: (_, __) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.apiLoadFailed,
                          style: AppTypography.bodyText(color: fox.muted),
                        ),
                        TextButton(
                          onPressed: () => ref.invalidate(
                            postCommentsProvider(widget.postId),
                          ),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  data: (thread) => _shown(thread.comments).isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.republicNoComments,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.cardTitle(
                                    color: fox.ink,
                                    size: 16,
                                  ),
                                ),
                                if (widget.signedIn) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    voiceOn
                                        ? l10n.commentsEmptyVoice
                                        : l10n.commentsEmptyText,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bodyText(
                                      color: fox.muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(top: 4, bottom: 12),
                          children: [
                            for (final c in _shown(thread.comments)) ...[
                              row(c, c, isReply: false),
                              ..._replies(c, row),
                            ],
                          ],
                        ),
                ),
              ),
              Divider(height: 1, color: fox.line),
              if (widget.signedIn) ...[
                if (banner != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        height: 40,
                        padding:
                            const EdgeInsetsDirectional.only(start: 14, end: 2),
                        decoration: BoxDecoration(
                          color: fox.ground,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                banner,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body(
                                  size: 12,
                                  color: fox.ink,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: MaterialLocalizations.of(context)
                                  .closeButtonTooltip,
                              onPressed: () => setState(_clearMode),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: fox.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: VoiceRecorderBar(
                      voiceEnabled: voiceOn && !_busy && _editing == null,
                      onSend: _sendVoice,
                      hasDraft: _voiceDraft,
                      // Send takes the mic's place once something is typed,
                      // and always where voice comments are off.
                      showTextSend: _hasText || !voiceOn || _editing != null,
                      onTextSend: _busy ? null : _send,
                      idle: Row(
                        children: [
                          FoxAvatar(
                            name: me?.name,
                            imageUrl: me?.imageUrl,
                            size: 32,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _field,
                              focusNode: _focus,
                              maxLength: 1000,
                              minLines: 1,
                              maxLines: 4,
                              buildCounter: (
                                _, {
                                required currentLength,
                                required isFocused,
                                maxLength,
                              }) =>
                                  null,
                              style: AppTypography.body(color: fox.ink),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: l10n.commentsAddHint,
                                hintStyle: AppTypography.body(color: fox.muted),
                                filled: true,
                                fillColor: fox.ground,
                                contentPadding:
                                    const EdgeInsetsDirectional.only(
                                  start: 16,
                                  top: 12,
                                  bottom: 12,
                                ),
                                // @ sits inside the field, so the field keeps
                                // its width on a narrow phone.
                                suffixIcon: IconButton(
                                  tooltip: l10n.commentsMention,
                                  onPressed: _mention,
                                  icon: Icon(
                                    Icons.alternate_email_rounded,
                                    size: 20,
                                    color: fox.muted,
                                  ),
                                ),
                                suffixIconConstraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: AppRadius.brPill,
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onSubmitted: (_) => _send(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ] else
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Text(
                      l10n.signInToContinue,
                      style: AppTypography.bodyText(color: fox.muted),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The top-level comments the filter lets through. A thread stays whole
  /// under its comment.
  List<PostComment> _shown(List<PostComment> all) => switch (_filter) {
        _Filter.all => all,
        _Filter.voice => [
            for (final c in all)
              if (c.isVoice) c,
          ],
        _Filter.text => [
            for (final c in all)
              if (!c.isVoice) c,
          ],
      };

  /// A comment's replies, one level in: the first shows, and "View N more
  /// replies" opens the rest.
  List<Widget> _replies(
    PostComment parent,
    Widget Function(PostComment, PostComment, {required bool isReply}) row,
  ) {
    final fox = context.fox;
    final l10n = context.l10n;
    final replies = parent.replies;
    if (replies.isEmpty) return const [];
    final open = _expanded.contains(parent.id) || replies.length == 1;
    final shown = open ? replies : replies.take(1);
    return [
      for (final r in shown)
        Padding(
          padding: const EdgeInsets.only(left: 46),
          child: row(r, parent, isReply: true),
        ),
      if (replies.length > 1)
        Padding(
          padding: const EdgeInsets.only(left: 62, bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() {
                if (!_expanded.remove(parent.id)) _expanded.add(parent.id);
              }),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                foregroundColor: fox.muted,
              ),
              child: Text(
                open
                    ? l10n.commentsHideReplies
                    : l10n.commentsViewMore(replies.length - 1),
                style: AppTypography.caption(
                  color: fox.muted,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
    ];
  }
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({
    required this.comment,
    required this.locale,
    required this.isReply,
    required this.isMine,
    required this.isCreator,
    required this.likes,
    required this.canReply,
    required this.onLike,
    required this.onReply,
    required this.onMenu,
    this.isPinnedRow = false,
    this.onAuthor,
  });

  final PostComment comment;
  final String locale;
  final bool isReply;
  final bool isMine;
  final bool isCreator;
  final ({bool liked, int count}) likes;

  /// The creator's pinned comment: tinted, under a "Pinned by creator" line.
  final bool isPinnedRow;

  /// Opens the author's Voice card; null where there is none.
  final VoidCallback? onAuthor;
  final bool canReply;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final age = postAge(l10n, comment.createdAt, locale);
    final small = AppTypography.body(size: 12, color: fox.muted);
    final action = AppTypography.caption(
      color: fox.muted,
    ).copyWith(fontWeight: FontWeight.w700);
    // Text buttons, not bare taps: focusable, announced as buttons, 32 tall.
    final actionButton = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: fox.muted,
      textStyle: action,
    );

    final voice = comment.voice;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onMenu,
      child: Container(
        color: isPinnedRow ? fox.ground : null,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              // Its own node, so the row's text is not read as this button.
              container: true,
              button: onAuthor != null,
              label: onAuthor == null
                  ? null
                  : l10n.voiceOpenCard(comment.author.name),
              child: InkWell(
                onTap: onAuthor,
                customBorder: const CircleBorder(),
                child: ExcludeSemantics(
                  excluding: onAuthor != null,
                  child: FoxAvatar(
                    name: comment.author.name,
                    imageUrl: comment.author.imageUrl,
                    size: isReply ? 28 : 36,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPinnedRow)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.push_pin_rounded,
                            size: 14,
                            color: fox.muted,
                          ),
                          const SizedBox(width: 4),
                          Text(l10n.commentsPinnedByCreator, style: small),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          comment.author.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(
                            color: fox.ink,
                            size: 13,
                          ),
                        ),
                      ),
                      if (isCreator) ...[
                        const SizedBox(width: 6),
                        StatusChip(
                          label: l10n.commentsCreator,
                          colors: FoxPair(fox.primarySoft, fox.primaryText),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (voice != null) ...[
                    VoicePill(note: voice, showSpeed: true),
                    const SizedBox(height: 6),
                    VoiceTranscript(
                      note: voice,
                      // A long transcript starts folded away.
                      collapsed: (voice.transcript?.length ?? 0) > 80,
                    ),
                  ] else
                    Text(
                      comment.content,
                      style: AppTypography.bodyText(color: fox.ink),
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (age.isNotEmpty) Text(age, style: small),
                      if (comment.edited)
                        Text(l10n.republicEdited, style: small),
                      if (canReply)
                        TextButton(
                          onPressed: onReply,
                          style: actionButton,
                          child: Text(l10n.republicReply),
                        ),
                      TextButton(
                        onPressed: onMenu,
                        style: actionButton,
                        child: Text(l10n.republicShare),
                      ),
                      // The heart keeps its colour; the words stay quiet.
                      if (comment.likedByCreator)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              size: 14,
                              color: fox.primaryStrong,
                            ),
                            const SizedBox(width: 4),
                            Text(l10n.commentsLikedByCreator, style: small),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (isMine)
              IconButton(
                tooltip: l10n.republicMore,
                visualDensity: VisualDensity.compact,
                onPressed: onMenu,
                icon: Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: fox.muted,
                ),
              ),
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  // The count joins the button's name, and isSelected tells a
                  // screen reader whether it is liked.
                  Semantics(
                    value: likes.count > 0 ? '${likes.count}' : null,
                    child: IconButton(
                      tooltip: l10n.republicLike,
                      visualDensity: VisualDensity.compact,
                      isSelected: likes.liked,
                      onPressed: onLike,
                      icon: Icon(
                        Icons.favorite_border_rounded,
                        size: 20,
                        color: fox.muted,
                      ),
                      selectedIcon: Icon(
                        Icons.favorite_rounded,
                        size: 20,
                        color: fox.primaryStrong,
                      ),
                    ),
                  ),
                  if (likes.count > 0)
                    ExcludeSemantics(
                      child: Text('${likes.count}', style: small),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What was picked in a comment's menu.
enum _CommentPick {
  reply,
  copyText,
  edit,
  delete,
  sent,
  copyLink,
  textMessage,
  email,
}

/// The long-press menu of one comment (`FlowCommentMenu`): the comment, then
/// send it in Messages, share outside, and Reply, Copy text, Edit, Delete.
// shortcut: no Report and no Pin comment; the API can't report or pin a
// comment yet (only posts, people, venues and events).
class _CommentMenu extends ConsumerStatefulWidget {
  const _CommentMenu({
    required this.comment,
    required this.postId,
    required this.isMine,
    required this.canReply,
    required this.canShareOutside,
  });

  final PostComment comment;
  final String postId;
  final bool isMine;
  final bool canReply;
  final bool canShareOutside;

  @override
  ConsumerState<_CommentMenu> createState() => _CommentMenuState();
}

class _CommentMenuState extends ConsumerState<_CommentMenu> {
  final _selected = <String>{};
  bool _sending = false;

  Future<void> _send() async {
    if (_selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    final c = widget.comment;
    final sent = await sendToChats(
      context,
      ref,
      _selected,
      '“${c.content}” — ${c.author.name}',
      sharedPostId: widget.postId,
    );
    if (!mounted) return;
    if (sent > 0) {
      Navigator.pop(context, _CommentPick.sent);
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final c = widget.comment;
    void pick(_CommentPick p) => Navigator.pop(context, p);
    return SheetBody(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: fox.ground,
            borderRadius: AppRadius.brTile,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FoxAvatar(
                name: c.author.name,
                imageUrl: c.author.imageUrl,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.author.name,
                      style: AppTypography.label(color: fox.muted),
                    ),
                    if (c.voice != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: VoicePill(note: c.voice!),
                      )
                    else
                      Text(
                        c.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(color: fox.ink),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
          const SizedBox(height: 8),
          FoxButton(
            label: l10n.shareSendTo(_selected.length),
            onPressed: _sending ? null : _send,
          ),
        ],
        if (widget.canShareOutside) ...[
          const SizedBox(height: 16),
          EyebrowLabel(l10n.shareOutside),
          const SizedBox(height: 8),
          ShareOutsideRow(
            onPick: (a) => pick(
              switch (a) {
                ShareAction.textMessage => _CommentPick.textMessage,
                ShareAction.email => _CommentPick.email,
                _ => _CommentPick.copyLink,
              },
            ),
          ),
        ],
        Divider(color: fox.line, height: 28),
        if (widget.canReply)
          SheetRow(
            icon: Icons.reply_rounded,
            label: l10n.republicReply,
            onTap: () => pick(_CommentPick.reply),
          ),
        // A voice comment has no text to copy or edit.
        if (c.voice == null)
          SheetRow(
            icon: Icons.copy_rounded,
            label: l10n.commentsCopyText,
            onTap: () => pick(_CommentPick.copyText),
          ),
        if (widget.isMine) ...[
          if (c.voice == null)
            SheetRow(
              icon: Icons.edit_outlined,
              label: l10n.republicEditComment,
              onTap: () => pick(_CommentPick.edit),
            ),
          SheetRow(
            icon: Icons.delete_outline_rounded,
            label: l10n.republicDeleteComment,
            danger: true,
            onTap: () => pick(_CommentPick.delete),
          ),
        ],
      ],
    );
  }
}

/// All · Voice · Text, with counts, under the sheet's title.
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.counts,
    required this.filter,
    required this.onPick,
  });

  final CommentCounts counts;
  final _Filter filter;
  final ValueChanged<_Filter> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget chip(_Filter f, String label, {IconData? icon}) => FoxChip(
          label: label,
          icon: icon,
          selected: filter == f,
          onTap: () => onPick(f),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          chip(_Filter.all, l10n.commentsFilterAll(counts.all)),
          const SizedBox(width: 8),
          chip(
            _Filter.voice,
            l10n.commentsFilterVoice(counts.voice),
            icon: Icons.mic_rounded,
          ),
          const SizedBox(width: 8),
          chip(_Filter.text, l10n.commentsFilterText(counts.text)),
        ],
      ),
    );
  }
}
