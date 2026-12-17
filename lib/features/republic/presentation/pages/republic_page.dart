import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/post_view_tracker.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/feed_skeleton.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_actions.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_card.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart'
    show decodeWidthFor;
import 'package:flutter_template/shared/widgets/post_media.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The Republic: what the community is posting. Everyone can read; liking,
/// commenting and posting need an account.
class RepublicPage extends ConsumerStatefulWidget {
  const RepublicPage({super.key});

  @override
  ConsumerState<RepublicPage> createState() => _RepublicPageState();
}

class _RepublicPageState extends ConsumerState<RepublicPage> {
  // Tab ids as the API names them; null is everything.
  static const _tabs = <String?>[null, 'community', 'marketplace', 'partners'];

  String? _tab;
  final _scroll = ScrollController();
  final _search = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      unawaited(ref.read(feedControllerProvider(_tab).notifier).loadMore());
    }
  }

  bool _signedIn() {
    if (ref.read(authControllerProvider).user != null) return true;
    showTopToast(context, context.l10n.signInToContinue);
    return false;
  }

  /// Posting is for Foxers (api#644). Signed out, it is still offered, and
  /// asks them to sign in.
  bool get _mayPost =>
      ref.watch(authControllerProvider).user?.canPostOnRepublic ?? true;

  PostActions get _actions => PostActions(context, ref, _tab);

  void _applySearch(String term) {
    ref.read(feedSearchProvider.notifier).set(term);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clearSearch() {
    _search.clear();
    _applySearch('');
  }

  /// A tapped `#tag` searches for it.
  void _searchFor(String tag) {
    _search.text = tag;
    setState(() => _searching = true);
    _applySearch(tag);
  }

  Future<void> _compose() async {
    if (!_signedIn()) return;
    final id = await context.push<String>(RouteNames.republicCompose);
    if (id == null || !mounted) return;
    showTopToast(context, context.l10n.republicPosted);
    final repo = ref.read(republicRepositoryProvider);
    Post? post;
    try {
      post = id.isEmpty ? null : await repo.post(id);
    } on Object {
      post = null;
    }
    if (!mounted) return;
    if (post == null) {
      // Not read back: a fresh list will have it, wherever it sorts.
      await ref.read(feedControllerProvider(_tab).notifier).refresh();
      return;
    }
    // The post may belong to a tab other than the open one: open its tab.
    if (_tab != null && _tab != post.tab) {
      setState(() => _tab = post!.tab);
      // Let the page start watching the new tab's list first: read before
      // that, it would be built, dropped and built again.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    await ref.read(feedControllerProvider(_tab).future);
    if (!mounted) return;
    ref.read(feedControllerProvider(_tab).notifier).addFirst(post);
    if (_scroll.hasClients) {
      unawaited(
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  /// Videos are watched in the Home player, not in the Republic (HANDOFF
  /// Phase 5).
  void _openVideo(Post post) =>
      unawaited(context.push(RouteNames.videosAt(post.id)));

  /// "New posts": puts them on top, then scrolls up to them.
  Future<void> _showNewPosts() async {
    await ref.read(feedControllerProvider(_tab).notifier).showNewPosts();
    if (!mounted || !_scroll.hasClients) return;
    await _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// The sort chip toggles For you and Recent.
  void _toggleMode(FeedMode mode) {
    ref
        .read(feedModeProvider.notifier)
        .select(mode == FeedMode.forYou ? FeedMode.recent : FeedMode.forYou);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _selectTab(String? tab) {
    setState(() => _tab = tab);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  String _modeLabel(FeedMode mode) => switch (mode) {
        FeedMode.forYou => context.l10n.republicSortForYou,
        FeedMode.recent => context.l10n.republicSortRecent,
      };

  String _tabLabel(String? tab) {
    final l10n = context.l10n;
    return switch (tab) {
      'community' => l10n.republicTabCommunity,
      'marketplace' => l10n.republicTabMarketplace,
      'partners' => l10n.republicTabPartners,
      _ => l10n.republicTabAll,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final feed = ref.watch(feedControllerProvider(_tab));
    final term = ref.watch(feedSearchProvider);
    final mode = ref.watch(feedModeProvider);

    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_searching)
              // Search (`FlowRepublicSearch`): back, the field, its clear.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    FoxIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: l10n.republicSearchClose,
                      onPressed: () {
                        _clearSearch();
                        setState(() => _searching = false);
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _search,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _applySearch,
                        style: AppTypography.body(color: fox.ink),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: fox.sunken,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: fox.muted,
                          ),
                          hintText: l10n.republicSearchHint,
                          suffixIcon: IconButton(
                            tooltip: l10n.republicClearSearch,
                            onPressed: _clearSearch,
                            icon: Icon(Icons.close_rounded, color: fox.muted),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    // A tab now; the arrow only shows if it was pushed.
                    if (Navigator.canPop(context)) ...[
                      FoxIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        l10n.republicTitle,
                        style: AppTypography.display(size: 24, color: fox.ink),
                      ),
                    ),
                    FoxIconButton(
                      icon: Icons.search_rounded,
                      tooltip: l10n.republicSearchHint,
                      onPressed: () => setState(() => _searching = true),
                    ),
                    // Posting is for Foxers (api#644); signed out it asks them
                    // to sign in.
                    if (_mayPost) ...[
                      const SizedBox(width: 8),
                      FoxIconButton(
                        icon: Icons.add_rounded,
                        tooltip: l10n.republicCompose,
                        variant: FoxIconButtonVariant.filledPrimary,
                        onPressed: () => unawaited(_compose()),
                      ),
                    ],
                  ],
                ),
              ),
            // Sort, a hairline, then the sections; always in view. A Row,
            // not a lazy list, so every chip is built and can be read out.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  FoxChip(
                    label: _modeLabel(mode),
                    icon: Icons.swap_vert_rounded,
                    selected: true,
                    onTap: () => _toggleMode(mode),
                  ),
                  Container(
                    width: 1,
                    height: 24,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: fox.line,
                  ),
                  for (final t in _tabs) ...[
                    FoxChip(
                      label: _tabLabel(t),
                      style: FoxChipStyle.soft,
                      selected: t == _tab,
                      onTap: () => _selectTab(t),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: feed.when(
                loading: () => const FeedSkeleton(),
                error: (_, __) => AppStateView(
                  kind: AppStateKind.error,
                  title: l10n.apiLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(feedControllerProvider(_tab)),
                ),
                data: (state) => Stack(
                  children: [
                    _feedList(context, state, term),
                    // Floats over the list, so nothing moves until tapped.
                    if (state.newCount > 0)
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: _NewPostsPill(
                            count: state.newCount,
                            onTap: () => unawaited(_showNewPosts()),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The composer, the posts and the footer; pull it down
  /// for a new mix.
  Widget _feedList(BuildContext context, FeedState state, String term) {
    final l10n = context.l10n;
    final mayPost = _mayPost;
    final fox = context.fox;
    return RefreshIndicator(
      color: fox.primary,
      onRefresh: () =>
          ref.read(feedControllerProvider(_tab).notifier).refresh(),
      // The composer is the first row, then the posts as cards.
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, FoxBottomNav.overlap),
        itemCount: state.posts.length + 2,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i == 0) {
            return mayPost
                ? _ComposerRow(onTap: () => unawaited(_compose()))
                : const SizedBox.shrink();
          }
          if (i == state.posts.length + 1) {
            return state.posts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Text(
                          term.isEmpty
                              ? l10n.republicEmpty
                              : l10n.republicSearchEmpty(term),
                          textAlign: TextAlign.center,
                          style: AppTypography.body(color: fox.muted),
                        ),
                        if (term.isNotEmpty)
                          TextButton(
                            onPressed: _clearSearch,
                            child: Text(l10n.republicClearSearch),
                          ),
                      ],
                    ),
                  )
                : _Footer(
                    state: state,
                    onRetry: () => unawaited(
                      ref
                          .read(feedControllerProvider(_tab).notifier)
                          .loadMore(),
                    ),
                  );
          }
          final post = state.posts[i - 1];
          if (term.isNotEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (i == 1) _SearchCount(term: term, count: state.posts.length),
                _SearchRow(
                  post: post,
                  onTap: () => context.push(RouteNames.republicPost(post.id)),
                ),
                if (i == state.posts.length)
                  _RelatedTags(
                    posts: state.posts,
                    term: term,
                    onTag: _searchFor,
                  ),
              ],
            );
          }
          return PostCard(
            post: post,
            onSeen: () => ref
                .read(postViewTrackerProvider)
                ?.seen(post.id, authorId: post.author.id),
            onLike: () => unawaited(_actions.like(post.id)),
            onComments: () => unawaited(_actions.comments(post.id)),
            onMore: () => unawaited(_actions.menu(post)),
            onAuthor: post.author.isDeleted
                ? null
                : () => unawaited(
                      context.push(RouteNames.citizen(post.author.id)),
                    ),
            onReact: (r) => unawaited(_actions.react(post.id, r)),
            onReactions: () => unawaited(_actions.reactions(post.id)),
            myUserId: ref.read(authControllerProvider).user?.id,
            onVote: (o) => unawaited(_actions.vote(post.id, o)),
            onOpenListing: () => _actions.openListing(post),
            onMessage: () => unawaited(_actions.messageAuthor(post)),
            onShare: () => unawaited(_actions.share(post)),
            onHashtag: _searchFor,
            onOpenVideo: () => _openVideo(post),
          );
        },
      ),
    );
  }
}

/// "↑ N new posts": floats at the top of the feed while posts are waiting.
class _NewPostsPill extends StatelessWidget {
  const _NewPostsPill({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brPill,
        boxShadow: AppEffects.pillShadow,
      ),
      child: Material(
        color: fox.primaryStrong,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_upward_rounded,
                  size: 16,
                  color: fox.onPrimary,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.republicNewPosts(count),
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: fox.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "What's on your mind?": your photo and a field that opens the composer.
class _ComposerRow extends ConsumerWidget {
  const _ComposerRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final fox = context.fox;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AuthorAvatar(
                author: PostAuthor(
                  id: user?.id ?? '',
                  name: user?.name ?? '',
                  imageUrl: user?.imageUrl,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.republicComposePrompt,
                  style: AppTypography.body(color: fox.muted),
                ),
              ),
              Icon(Icons.image_outlined, color: fox.muted),
              const SizedBox(width: 8),
              Icon(Icons.poll_outlined, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.onRetry});

  final FeedState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (state.loadMoreFailed) {
      return TextButton(onPressed: onRetry, child: Text(context.l10n.retry));
    }
    return const SizedBox(height: 8);
  }
}

/// "12 posts tagged #rooftop", or "12 posts" for words. Follow tag is not
/// offered: the API cannot follow a tag yet.
class _SearchCount extends StatelessWidget {
  const _SearchCount({required this.term, required this.count});

  final String term;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Text(
        term.startsWith('#')
            ? l10n.republicSearchTagged(count, term)
            : l10n.republicSearchCount(count),
        style: AppTypography.sectionTitle(color: context.fox.ink),
      ),
    );
  }
}

/// One search result: a 72 thumbnail, the author, two lines of the post and
/// "3h · 128 reactions".
class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final thumb = post.posterUrl ??
        post.mediaUrls.where((u) => !isVideoUrl(u)).firstOrNull;
    final reactions = post.reactionCounts.fold(0, (n, c) => n + c.count);
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: thumb == null
                      ? ColoredBox(
                          color: fox.sunken,
                          child: Icon(Icons.notes_rounded, color: fox.muted),
                        )
                      : Image.network(
                          thumb,
                          fit: BoxFit.cover,
                          cacheWidth: decodeWidthFor(
                            width: 72,
                            height: 72,
                            pixelRatio: MediaQuery.devicePixelRatioOf(context),
                          ),
                          errorBuilder: (_, __, ___) =>
                              ColoredBox(color: fox.sunken),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink),
                    ),
                    Text(
                      post.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 13, color: fox.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.republicSearchMeta(
                        postAge(l10n, post.createdAt, locale),
                        reactions,
                      ),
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

/// Other tags in the results, as outline chips that search for them.
class _RelatedTags extends StatelessWidget {
  const _RelatedTags({
    required this.posts,
    required this.term,
    required this.onTag,
  });

  final List<Post> posts;
  final String term;
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context) {
    final wanted = term.toLowerCase();
    final tags = <String>{
      for (final p in posts)
        for (final m in RegExp('#[A-Za-z0-9_]{1,32}').allMatches(p.content))
          if (m.group(0)!.toLowerCase() != wanted) m.group(0)!,
    }.take(8).toList();
    if (tags.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(context.l10n.republicSearchRelated),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in tags)
                FoxChip(label: t, selected: false, onTap: () => onTag(t)),
            ],
          ),
        ],
      ),
    );
  }
}
