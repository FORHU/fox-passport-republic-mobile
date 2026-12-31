import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/provider_card.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/skeleton.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Home's video grid (HANDOFF Phase 2): the Republic's video posts and reels
/// as 9:16 tiles, two to a row, loading more as it is scrolled. A sliver, so
/// Home scrolls the header, the chips and the grid as one.
///
/// Foxers in the category with a listing but no reel yet show among them as
/// photo tiles of the same size, one after every [cardEvery] reels and the
/// rest after the last reel (mobile#748). Not while words are searched.
class HomeVideoGrid extends ConsumerWidget {
  const HomeVideoGrid({
    required this.onOpen,
    required this.labelFor,
    this.onOpenFoxer,
    this.feedTab,
    this.categoryLabel,
    this.search = '',
    super.key,
  });

  /// The feed to show: null for every reel, or Home's narrowed one
  /// (`homeFeedTab`), filtered on the server (api#871).
  final String? feedTab;

  /// The chosen category's words, for the empty state.
  final String? categoryLabel;

  /// The words searched for, for the empty state.
  final String search;

  final ValueChanged<Post> onOpen;

  /// Opens the listing of a Foxer with no reel yet.
  final ValueChanged<ProviderCard>? onOpenFoxer;

  /// The words for an occasion, shown under a tile's title.
  final String Function(Occasion occasion) labelFor;

  /// Fewer than this videos on a page and the grid asks for the next, since
  /// the feed also has posts without a video.
  static const _minVideos = 6;

  /// A post the grid shows: one with a video.
  static bool shows(Post post) => post.videoUrl != null;

  /// A photo tile after every this many reels.
  static const cardEvery = 3;

  /// The tiles in order: [videos], with one of [cards] after every [every],
  /// then, once there are no more videos to load ([videosDone]), the cards
  /// left over. Each tile is a [Post] or a [ProviderCard].
  static List<Object> mix(
    List<Post> videos,
    List<ProviderCard> cards, {
    required bool videosDone,
    int every = cardEvery,
  }) {
    final tiles = <Object>[];
    var next = 0;
    for (var i = 0; i < videos.length; i++) {
      tiles.add(videos[i]);
      if ((i + 1) % every == 0 && next < cards.length) tiles.add(cards[next++]);
    }
    if (videosDone) tiles.addAll(cards.skip(next));
    return tiles;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final feed = ref.watch(feedControllerProvider(feedTab));
    final notifier = ref.read(feedControllerProvider(feedTab).notifier);

    return feed.when(
      loading: () => const _SkeletonGrid(),
      error: (_, __) => SliverToBoxAdapter(
        child: AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(feedControllerProvider(feedTab)),
        ),
      ),
      data: (state) {
        final videos = [
          for (final p in state.posts)
            if (shows(p)) p,
        ];
        final cardsKey = homeCardsKey(feedTab);
        final cardsAsync = cardsKey == null
            ? null
            : ref.watch(providerCardsProvider(cardsKey));
        final cardsState = cardsAsync?.value;
        final cards = cardsState?.cards ?? const <ProviderCard>[];
        final videosDone = !state.hasMore || state.loadMoreFailed;
        final tiles = mix(videos, cards, videosDone: videosDone);

        // Only posts with a video show, so a page of mostly words asks for
        // the next one.
        void more() {
          if (!state.hasMore || state.loadingMore || state.loadMoreFailed) {
            return;
          }
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => unawaited(notifier.loadMore()),
          );
        }

        // The next Foxers, once the ones loaded are nearly all placed.
        void moreCards() {
          if (cardsKey == null || cardsState == null) return;
          if (!cardsState.hasMore || cardsState.loadingMore) return;
          final placed = videosDone ? cards.length : videos.length ~/ cardEvery;
          if (placed < cards.length - 2) return;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => unawaited(
              ref.read(providerCardsProvider(cardsKey).notifier).loadMore(),
            ),
          );
        }

        if (videos.length < _minVideos) more();

        if (tiles.isEmpty) {
          if (state.loadMoreFailed && cardsAsync?.isLoading != true) {
            return SliverToBoxAdapter(
              child: AppStateView(
                kind: AppStateKind.error,
                title: l10n.apiLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => unawaited(notifier.loadMore()),
              ),
            );
          }
          if (state.hasMore && !state.loadMoreFailed) {
            return const _SkeletonGrid();
          }
          if (cardsAsync?.isLoading ?? false) return const _SkeletonGrid();
          return SliverToBoxAdapter(
            child: AppStateView(
              kind: AppStateKind.empty,
              icon: Icons.videocam_off_outlined,
              title: search.isNotEmpty
                  ? l10n.homeGridEmptySearch(search)
                  : categoryLabel != null
                      ? l10n.homeGridEmptyIn(categoryLabel!)
                      : l10n.homeGridEmpty,
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid.builder(
                gridDelegate: _grid,
                itemCount: tiles.length,
                itemBuilder: (context, i) {
                  if (i >= tiles.length - 4) {
                    more();
                    moreCards();
                  }
                  final tile = tiles[i];
                  if (tile is ProviderCard) {
                    final about = [
                      if (tile.foxerName.isNotEmpty) tile.foxerName,
                      if (tile.city != null) tile.city!,
                    ].join(' · ');
                    return PhotoTile(
                      key: ValueKey('home-foxer-${tile.foxerId}'),
                      title: tile.listingName,
                      subtitle: about.isEmpty ? null : about,
                      photoUrl: tile.photoUrl,
                      badge: l10n.homeGridPhotos,
                      onTap:
                          onOpenFoxer == null ? null : () => onOpenFoxer!(tile),
                    );
                  }
                  final post = tile as Post;
                  final about = Occasion.fromName(post.listing?.category);
                  final title = _title(post);
                  return VideoTile(
                    key: ValueKey('home-video-${post.id}'),
                    title: title,
                    subtitle: about != null
                        ? labelFor(about)
                        : title == post.author.name
                            ? null
                            : post.author.name,
                    coverUrl: post.posterUrl,
                    onTap: () => onOpen(post),
                  );
                },
              ),
            ),
            if (state.loadingMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: context.fox.primaryStrong,
                    ),
                  ),
                ),
              ),
            if (state.loadMoreFailed)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Text(
                      l10n.apiLoadFailed,
                      style: AppTypography.body(color: context.fox.muted),
                    ),
                    TextButton(
                      onPressed: () => unawaited(notifier.loadMore()),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// The first line of what the post says, or who posted it when it says
  /// nothing.
  static String _title(Post post) {
    final line = post.content.trim().split('\n').first.trim();
    return line.isEmpty ? post.author.name : line;
  }
}

const _grid = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  childAspectRatio: 9 / 16,
);

class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverGrid.builder(
        gridDelegate: _grid,
        itemCount: 4,
        itemBuilder: (_, __) => SkeletonPulse(
          child: SkeletonBox(height: double.infinity, radius: AppRadius.brTile),
        ),
      ),
    );
  }
}
