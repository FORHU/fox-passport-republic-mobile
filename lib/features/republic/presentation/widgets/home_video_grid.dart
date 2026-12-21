import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/skeleton.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Home's video grid (HANDOFF Phase 2): the Republic's video posts and reels
/// as 9:16 tiles, two to a row, loading more as it is scrolled. A sliver, so
/// Home scrolls the header, the chips and the grid as one.
class HomeVideoGrid extends ConsumerWidget {
  const HomeVideoGrid({
    required this.onOpen,
    required this.labelFor,
    this.occasion,
    this.category,
    this.categoryLabel,
    super.key,
  });

  /// Only videos about an event of this occasion; null is all of them.
  final Occasion? occasion;

  /// Only videos about this category, `venues` or a Provider category such
  /// as `photography`; null is all of them. Combines with [occasion].
  final String? category;

  /// The words for [category], for the empty state.
  final String? categoryLabel;

  final ValueChanged<Post> onOpen;

  /// The words for an occasion, shown under a tile's title.
  final String Function(Occasion occasion) labelFor;

  /// Fewer than this after filtering and the grid asks for the next page, so a
  /// rare occasion still fills the screen.
  static const _minVideos = 6;

  /// A video post, of [occasion] when one is chosen. A post's occasion is the
  /// category of the event it is about; a post about no event is only in All.
  static bool shows(Post post, Occasion? occasion, [String? category]) =>
      post.videoUrl != null &&
      (occasion == null ||
          Occasion.fromName(post.listing?.category) == occasion) &&
      (category == null || isAbout(post, category));

  /// Whether [post] is about [category]: its event's package contains it, or
  /// it points at a listing of it (any venue, for `venues`).
  static bool isAbout(Post post, String category) {
    if (post.packageCategories.contains(category)) return true;
    final listing = post.listing;
    if (listing == null) return false;
    return switch (listing.kind) {
      CatalogKind.venues => category == 'venues',
      CatalogKind.services || CatalogKind.gear => listing.category == category,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final feed = ref.watch(feedControllerProvider(null));
    final notifier = ref.read(feedControllerProvider(null).notifier);

    return feed.when(
      loading: () => const _SkeletonGrid(),
      error: (_, __) => SliverToBoxAdapter(
        child: AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(feedControllerProvider(null)),
        ),
      ),
      data: (state) {
        final videos = [
          for (final p in state.posts)
            if (shows(p, occasion, category)) p,
        ];

        // shortcut: filters the Republic feed on the phone, so a rare
        // occasion can page through much of it; filter on the server once the
        // feed takes a category.
        void more() {
          if (!state.hasMore || state.loadingMore || state.loadMoreFailed) {
            return;
          }
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => unawaited(notifier.loadMore()),
          );
        }

        if (videos.length < _minVideos) more();

        if (videos.isEmpty) {
          if (state.loadMoreFailed) {
            return SliverToBoxAdapter(
              child: AppStateView(
                kind: AppStateKind.error,
                title: l10n.apiLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => unawaited(notifier.loadMore()),
              ),
            );
          }
          if (state.hasMore) return const _SkeletonGrid();
          return SliverToBoxAdapter(
            child: AppStateView(
              kind: AppStateKind.empty,
              icon: Icons.videocam_off_outlined,
              title: category != null
                  ? l10n.homeGridEmptyIn(categoryLabel ?? category!)
                  : occasion == null
                      ? l10n.homeGridEmpty
                      : l10n.homeGridEmptyIn(labelFor(occasion!)),
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid.builder(
                gridDelegate: _grid,
                itemCount: videos.length,
                itemBuilder: (context, i) {
                  if (i >= videos.length - 4) more();
                  final post = videos[i];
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
