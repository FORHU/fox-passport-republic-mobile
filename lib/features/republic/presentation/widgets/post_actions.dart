import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/reaction.dart';
import 'package:flutter_template/features/republic/presentation/widgets/comments_sheet.dart';
import 'package:flutter_template/features/republic/presentation/widgets/compose_sheet.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_menu_sheet.dart';
import 'package:flutter_template/features/republic/presentation/widgets/reaction_picker.dart';
import 'package:flutter_template/features/republic/presentation/widgets/share_sheets.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/reports/report_sheet.dart';
import 'package:flutter_template/shared/voice/open_chat.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// What a person can do with a post in a feed list, shared by the Republic
/// and the Saved posts so both behave the same. [tab] picks the feed whose
/// list is updated (`null` is all, [RepublicRepository.savedTab] is Saved).
class PostActions {
  PostActions(this.context, this.ref, this.tab);

  final BuildContext context;
  final WidgetRef ref;
  final String? tab;

  FeedController get _feed => ref.read(feedControllerProvider(tab).notifier);

  bool _signedIn() {
    if (ref.read(authControllerProvider).user != null) return true;
    showTopToast(context, context.l10n.signInToContinue);
    return false;
  }

  Future<void> like(String postId) async {
    if (!_signedIn()) return;
    final ok = await _feed.toggleLike(postId);
    if (!ok && context.mounted) {
      showTopToast(context, context.l10n.republicLikeFailed);
    }
  }

  Future<void> react(String postId, ReactionType type) async {
    if (!_signedIn()) return;
    final ok = await _feed.react(postId, type);
    if (!ok && context.mounted) {
      showTopToast(context, context.l10n.republicLikeFailed);
    }
  }

  Future<void> vote(String postId, String optionId) async {
    if (!_signedIn()) return;
    final ok = await _feed.vote(postId, optionId);
    if (!ok && context.mounted) {
      showTopToast(context, context.l10n.republicVoteFailed);
    }
  }

  /// Opens the venue, gear, service or event a post advertises. An event made
  /// from a public package opens that package, where I'm in leads to its
  /// dates (mobile#708); without one, the event's own read-only page.
  void openListing(Post post) {
    final item = post.listing;
    if (item == null) return;
    final packageId = post.packageId;
    unawaited(
      switch (item.kind) {
        CatalogKind.venues => context.push(RouteNames.venueDetail, extra: item),
        CatalogKind.events when packageId != null =>
          context.push(RouteNames.eventById(packageId)),
        CatalogKind.events =>
          context.push(RouteNames.scheduledEventDetail, extra: item),
        _ => context.push(RouteNames.itemBooking, extra: item),
      },
    );
  }

  /// Starts a chat with the post's author.
  Future<void> messageAuthor(Post post) async {
    if (!_signedIn()) return;
    final me = ref.read(authControllerProvider).user;
    if (me != null && me.id == post.author.id) return;
    final l10n = context.l10n;
    try {
      await openChatWithUser(
        context,
        ref.read(messagesRepositoryProvider).startWithUser,
        post.author.id,
      );
      ref.invalidate(conversationsProvider);
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.messageStartFailed,
        );
      }
    }
  }

  Future<void> reactions(String postId) =>
      showReactionBreakdown(context, postId);

  Future<void> comments(String postId) async {
    final post = _find(postId);
    final result = await showCommentsSheet(
      context,
      postId: postId,
      signedIn: ref.read(authControllerProvider).user != null,
      creatorId: post?.author.id,
      link: post == null ? null : () => _link(post),
    );
    // The socket usually has the count here already; reading it back covers
    // a dropped connection without counting the same comment twice.
    if (result.added > 0 || result.removed) await _feed.reload(postId);
  }

  /// The link to a post on the web, or null when the app has no web address.
  String? _link(Post post) {
    final base = AppConfig.instance.webAppUrl;
    if (base.isEmpty) return null;
    final trimmed =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return '$trimmed/republic?postId=${post.id}';
  }

  /// The post with [postId] in this feed, if it is loaded.
  Post? _find(String postId) {
    final posts = ref.read(feedControllerProvider(tab)).value?.posts;
    for (final p in posts ?? const <Post>[]) {
      if (p.id == postId) return p;
    }
    return null;
  }

  /// The Share sheet (send in a chat, repost, save, share outside, not
  /// interested, report) and whatever is picked in it.
  Future<void> share(Post post) async {
    if (!_signedIn()) return;
    final l10n = context.l10n;
    final me = ref.read(authControllerProvider).user;
    final link = _link(post);
    final result = await showShareSheet(
      context,
      post: post,
      // A repost cannot be reposted; share the original instead. Reposting
      // is posting, so only Foxers get it (api#644).
      canRepost: post.original == null && (me?.canPostOnRepublic ?? false),
      canCopyLink: link != null,
      isOwner: me != null && me.id == post.author.id,
    );
    if (!context.mounted) return;
    if (result.sent > 0) {
      _feed.updateShareCounts(post.id, addSends: result.sent);
      showTopToast(
        context,
        result.sent == 1
            ? l10n.republicPostSent
            : l10n.republicPostSentMany(result.sent),
      );
      return;
    }
    switch (result.action) {
      case null:
        return;
      case ShareAction.repost:
        await _repost(post);
      case ShareAction.save:
        await _save(post);
      case ShareAction.planLike:
        openListing(post);
      case ShareAction.copyLink:
        if (link == null) return;
        await Clipboard.setData(ClipboardData(text: link));
        if (context.mounted) showTopToast(context, l10n.republicLinkCopied);
        unawaited(_trackShare(post.id));
      case ShareAction.textMessage:
        await _openOutside(
          post,
          Uri(scheme: 'sms', queryParameters: {'body': link}),
        );
      case ShareAction.email:
        await _openOutside(
          post,
          Uri(scheme: 'mailto', queryParameters: {'body': link}),
        );
      case ShareAction.notInterested:
        await _hide(post);
      case ShareAction.report:
        await _report(post);
    }
  }

  /// Reposts at once, then offers to take it back (`FlowReposted`).
  Future<void> _repost(Post post) async {
    final l10n = context.l10n;
    final repo = ref.read(republicRepositoryProvider);
    final feed = _feed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    String? newId;
    try {
      newId = await repo.repost(post.id, '');
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.republicActionFailed,
        );
      }
      return;
    }
    // Shown at once; the refresh then brings the server's numbers.
    feed.updateShareCounts(post.id, addReposts: 1);
    unawaited(feed.refresh());
    final id = newId;
    if (messenger == null || id == null) {
      if (context.mounted) showTopToast(context, l10n.shareReposted);
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shareReposted),
        action: SnackBarAction(
          label: l10n.shareUndo,
          onPressed: () => unawaited(() async {
            try {
              await repo.delete(id);
              feed.updateShareCounts(post.id, addReposts: -1);
              unawaited(feed.refresh());
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.shareRepostUndone)),
              );
            } on Object {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.republicActionFailed)),
              );
            }
          }()),
        ),
      ),
    );
  }

  /// Opens a text message or an email with the post's link, and counts the
  /// share.
  Future<void> _openOutside(Post post, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } on Object {
      opened = false;
    }
    if (opened) {
      unawaited(_trackShare(post.id));
    } else if (context.mounted) {
      showTopToast(context, context.l10n.republicActionFailed);
    }
  }

  Future<void> _save(Post post) async {
    final wasSaved = post.isSavedByMe;
    final ok = await _feed.toggleSave(post.id);
    if (!context.mounted) return;
    showTopToast(
      context,
      !ok
          ? context.l10n.republicActionFailed
          : wasSaved
              ? context.l10n.republicUnsaved
              : context.l10n.republicSaved,
    );
  }

  Future<void> _hide(Post post) =>
      _run(() => _feed.hide(post.id), context.l10n.republicHidden);

  Future<void> _report(Post post) async {
    final reason = await showReportSheet(context);
    if (reason == null || !context.mounted) return;
    await _run(
      () => ref.read(republicRepositoryProvider).report(post.id, reason),
      context.l10n.republicReported,
    );
  }

  /// Counts the share on the server (once per person, as on the web) and
  /// shows the new total. A lost count isn't worth telling anyone about.
  Future<void> _trackShare(String postId) async {
    // Read before the wait: the card may be gone by the time it answers.
    final feed = _feed;
    final repo = ref.read(republicRepositoryProvider);
    try {
      final count = await repo.trackShare(postId);
      if (count != null) feed.updateShareCounts(postId, sharesCount: count);
    } on Object {
      // The link is copied either way.
    }
  }

  /// The ⋯ menu of [post] and whatever the person picks from it.
  Future<void> menu(Post post) async {
    final me = ref.read(authControllerProvider).user;
    final base = AppConfig.instance.webAppUrl;
    final action = await showPostMenu(
      context,
      isOwner: me != null && me.id == post.author.id,
      saved: post.isSavedByMe,
      canCopyLink: base.isNotEmpty,
      authorName: post.author.name,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case PostMenuAction.copyLink:
        final trimmed =
            base.endsWith('/') ? base.substring(0, base.length - 1) : base;
        await Clipboard.setData(
          ClipboardData(text: '$trimmed/republic?postId=${post.id}'),
        );
        if (context.mounted) {
          showTopToast(context, context.l10n.republicLinkCopied);
        }
      case PostMenuAction.save:
        if (!_signedIn()) return;
        await _save(post);
      case PostMenuAction.share:
        await share(post);
      case PostMenuAction.edit:
        await _edit(post);
      case PostMenuAction.delete:
        await _delete(post);
      case PostMenuAction.hide:
        if (!_signedIn()) return;
        await _hide(post);
      case PostMenuAction.block:
        if (!_signedIn()) return;
        final blocked = await confirmBlock(
          context,
          ref,
          userId: post.author.id,
          name: post.author.name,
        );
        // Their posts leave the feed once they are blocked.
        if (blocked) await _feed.refresh();
      case PostMenuAction.report:
        if (!_signedIn()) return;
        await _report(post);
    }
  }

  Future<void> _edit(Post post) async {
    final l10n = context.l10n;
    final text = await showComposeSheet(
      context,
      initial: post.content,
      title: l10n.republicEditTitle,
      action: l10n.republicEditSave,
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    await _run(() => _feed.edit(post.id, text), l10n.republicUpdated);
  }

  Future<void> _delete(Post post) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.republicDeleteTitle),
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
    if (sure != true || !context.mounted) return;
    await _run(() => _feed.delete(post.id), l10n.republicDeleted);
  }

  /// Runs [job], then says [done], or why it did not work.
  Future<void> _run(Future<void> Function() job, String done) async {
    final l10n = context.l10n;
    try {
      await job();
      if (context.mounted) showTopToast(context, done);
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.republicActionFailed,
        );
      }
    }
  }
}
