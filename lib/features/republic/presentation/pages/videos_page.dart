import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/asset_url.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/data/viewer_place.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/pages/video_full_screen_page.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_actions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart'
    show decodeWidthFor;
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

/// The video player (HANDOFF Phase 3, `FlowVideo`): videos one to a screen,
/// swiped up and down. Opened from Home it has a back arrow and sits above
/// the bottom bar; as the Republic's Reels view it has neither. Upright clips
/// fill the phone; wide ones show whole with a Full screen button. The one
/// on screen plays (muted at first, looping); the next and the last are got
/// ready so a swipe does not wait.
class VideosPage extends ConsumerStatefulWidget {
  const VideosPage({
    this.tab,
    this.initialPostId,
    this.onPost,
    this.onBack,
    super.key,
  });

  /// The feed the videos come from (null is the whole Republic), so what is
  /// opened from a tab is what that tab lists.
  final String? tab;

  /// The video to open at; the first one when null or not in the feed.
  final String? initialPostId;

  /// Opens the composer on the video picker. Without it there is no way in.
  final VoidCallback? onPost;

  /// Shows a back button at the top left: the page was opened on its own
  /// (from Home), not as the Republic's Reels view.
  final VoidCallback? onBack;

  @override
  ConsumerState<VideosPage> createState() => _VideosPageState();
}

class _VideosPageState extends ConsumerState<VideosPage>
    with WidgetsBindingObserver {
  PageController _pages = PageController();

  /// The players that are ready or getting ready, by post id: the video on
  /// screen and the ones either side of it.
  final _players = <String, VideoPlayerController>{};
  final _failed = <String>{};

  int _index = 0;
  bool _openedAtPost = false;
  bool _muted = true;
  bool _userPaused = false;
  bool _appActive = true;

  /// True while this video plays full screen: that page drives the player.
  bool _fullScreen = false;

  /// False while the Republic's tab is behind another bottom tab: the tabs
  /// are kept alive side by side, so the video would play on unseen.
  bool _tabActive = true;

  /// How many times the page asked for more because it had no video to show.
  int _emptyLoads = 0;

  /// The feed the videos come from: reels from the viewer's place outwards
  /// once they chose "near you" (api#646), otherwise the page's own tab.
  String? get _tab => ref.read(viewerPlaceProvider) != null
      ? RepublicRepository.reelsTab
      : widget.tab;

  /// Turns "near you" on, asking where the phone is, or off.
  Future<void> _toggleNearby() async {
    final place = ref.read(viewerPlaceProvider.notifier);
    if (ref.read(viewerPlaceProvider) != null) {
      _startOver();
      place.clear();
      return;
    }
    final failure = await place.find();
    if (!mounted) return;
    if (failure != null) {
      final l10n = context.l10n;
      showTopToast(
        context,
        failure == ViewerPlaceFailure.denied
            ? l10n.republicNearYouDenied
            : l10n.republicNearYouUnknown,
      );
      return;
    }
    _startOver();
  }

  /// A different list is coming: begin at its first video.
  void _startOver() {
    for (final p in _players.values) {
      unawaited(p.dispose());
    }
    setState(() {
      _players.clear();
      _failed.clear();
      _index = 0;
      _emptyLoads = 0;
      _openedAtPost = true;
      _pages.dispose();
      _pages = PageController();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tabActive) return;
    _tabActive = active;
    // Not during the build: playing or pausing notifies the players'
    // listeners at once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _applyPlayback();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    for (final p in _players.values) {
      unawaited(p.dispose());
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _applyPlayback();
  }

  /// Gets the players for the video on screen and its neighbours going, and
  /// lets go of the rest.
  void _sync(List<Post> videos) {
    final wanted = <String>{
      for (var i = _index - 1; i <= _index + 1; i++)
        if (i >= 0 && i < videos.length) videos[i].id,
    };
    var changed = false;
    for (final id in _players.keys.toList()) {
      if (!wanted.contains(id)) {
        unawaited(_players.remove(id)!.dispose());
        changed = true;
      }
    }
    for (final id in wanted) {
      if (_players.containsKey(id) || _failed.contains(id)) continue;
      final post = videos.firstWhere((p) => p.id == id);
      final url = post.videoUrl;
      if (url == null) continue;
      final player = ref.read(reelPlayerFactoryProvider)(resolveAssetUrl(url));
      _players[id] = player;
      changed = true;
      unawaited(_start(id, player));
    }
    _applyPlayback(videos);
    // The pages hold their player, so they are built again with the new ones.
    if (changed) setState(() {});
  }

  Future<void> _start(String id, VideoPlayerController player) async {
    try {
      await player.initialize();
      if (!mounted || _players[id] != player) return;
      await player.setLooping(true);
      await player.setVolume(_muted ? 0 : 1);
      _applyPlayback();
    } on Object {
      if (!mounted || _players[id] != player) return;
      setState(() {
        _failed.add(id);
        _players.remove(id);
      });
      unawaited(player.dispose());
    }
  }

  List<Post> _videos = const [];

  /// Plays the video on screen, unless it was paused or the app is in the
  /// background, and holds the others.
  void _applyPlayback([List<Post>? videos]) {
    if (_fullScreen) return;
    final list = videos ?? _videos;
    final current =
        _index >= 0 && _index < list.length ? list[_index].id : null;
    for (final entry in _players.entries) {
      final player = entry.value;
      if (!player.value.isInitialized) continue;
      final play =
          entry.key == current && !_userPaused && _appActive && _tabActive;
      if (play && !player.value.isPlaying) {
        unawaited(player.play());
      } else if (!play && player.value.isPlaying) {
        unawaited(player.pause());
      }
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _userPaused = false;
    });
    _sync(_videos);
    final feed = ref.read(feedControllerProvider(_tab)).value;
    if (feed != null &&
        feed.hasMore &&
        !feed.loadingMore &&
        index >= _videos.length - 3) {
      unawaited(ref.read(feedControllerProvider(_tab).notifier).loadMore());
    }
  }

  void _togglePause() {
    setState(() => _userPaused = !_userPaused);
    _applyPlayback();
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    for (final p in _players.values) {
      if (p.value.isInitialized) unawaited(p.setVolume(_muted ? 0 : 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nearby = ref.watch(viewerPlaceProvider) != null;
    final feed = ref.watch(feedControllerProvider(_tab));

    return Scaffold(
      backgroundColor: context.fox.mediaBg,
      body: feed.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: context.fox.onMedia),
        ),
        error: (_, __) => _Plain(
          child: AppStateView(
            kind: AppStateKind.error,
            title: l10n.apiLoadFailed,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(feedControllerProvider(_tab)),
          ),
        ),
        data: (state) {
          final videos = [
            for (final p in state.posts)
              if (p.videoUrl != null) p,
          ];
          _videos = videos;
          if (_index >= videos.length && videos.isNotEmpty) {
            _index = videos.length - 1;
          }
          // Opened from a post or a tile: start on that video.
          if (!_openedAtPost && videos.isNotEmpty) {
            _openedAtPost = true;
            final at = videos.indexWhere((p) => p.id == widget.initialPostId);
            if (at > 0) {
              _index = at;
              _pages.dispose();
              _pages = PageController(initialPage: at);
            }
          }

          // The feed's pages hold few videos: ask for more until there is one
          // to show, or the feed is out.
          if (videos.isEmpty &&
              state.hasMore &&
              !state.loadingMore &&
              _emptyLoads < 8) {
            _emptyLoads++;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              unawaited(
                ref.read(feedControllerProvider(_tab).notifier).loadMore(),
              );
            });
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _sync(videos);
          });

          if (videos.isEmpty) {
            final loading = state.hasMore && _emptyLoads < 8;
            return _Plain(
              child: loading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: context.fox.onMedia,
                      ),
                    )
                  : AppStateView(
                      kind: AppStateKind.empty,
                      icon: Icons.play_circle_outline_rounded,
                      title: nearby
                          ? l10n.republicNearYouEmpty
                          : l10n.republicVideosEmpty,
                      message: nearby
                          ? l10n.republicNearYouEmptyHint
                          : l10n.republicVideosEmptyHint,
                      actionLabel:
                          widget.onPost == null ? null : l10n.republicPostVideo,
                      onAction: widget.onPost,
                    ),
            );
          }

          // The buttons at the top are in a layer of their own over the pager,
          // so they stay put as the reels slide under them.
          final current = videos[_index.clamp(0, videos.length - 1)];
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: _pager(videos)),
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Row(
                      children: [
                        if (widget.onBack != null)
                          FoxIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: widget.onBack,
                            variant: FoxIconButtonVariant.onMedia,
                            size: 40,
                          ),
                        Expanded(
                          child: widget.onBack == null
                              ? const SizedBox.shrink()
                              : const _FeedTabs(),
                        ),
                        if (widget.onPost != null) ...[
                          FoxIconButton(
                            icon: Icons.add_rounded,
                            tooltip: l10n.republicPostVideo,
                            onPressed: widget.onPost,
                            variant: FoxIconButtonVariant.filledPrimary,
                            size: 40,
                          ),
                          const SizedBox(width: 8),
                        ],
                        FoxIconButton(
                          icon: Icons.location_on_rounded,
                          tooltip: nearby
                              ? l10n.republicNearYouOff
                              : l10n.republicNearYou,
                          onPressed: () => unawaited(_toggleNearby()),
                          variant: nearby
                              ? FoxIconButtonVariant.filledPrimary
                              : FoxIconButtonVariant.onMedia,
                          size: 40,
                        ),
                        const SizedBox(width: 8),
                        FoxIconButton(
                          icon: _muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          tooltip: _muted
                              ? l10n.republicVideoSoundOn
                              : l10n.republicVideoSoundOff,
                          onPressed: _toggleMute,
                          variant: FoxIconButtonVariant.onMedia,
                          size: 40,
                        ),
                        // In the Republic's Reels view the pill needs the
                        // room: there the menu is at the foot of the rail.
                        if (widget.onBack != null) ...[
                          const SizedBox(width: 8),
                          FoxIconButton(
                            icon: Icons.more_horiz_rounded,
                            tooltip: l10n.republicMore,
                            onPressed: () => unawaited(
                              PostActions(context, ref, _tab).menu(current),
                            ),
                            variant: FoxIconButtonVariant.onMedia,
                            size: 40,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Turns the phone sideways and plays this video full screen, on the same
  /// player, so it carries on where it was.
  Future<void> _openFullScreen(Post post) async {
    final player = _players[post.id];
    if (player == null || !player.value.isInitialized) return;
    setState(() => _fullScreen = true);
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            VideoFullScreenPage(postId: post.id, tab: _tab, player: player),
      ),
    );
    if (!mounted) return;
    setState(() => _fullScreen = false);
    _applyPlayback();
  }

  Widget _pager(List<Post> videos) {
    return PageView.builder(
      controller: _pages,
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, i) {
        final post = videos[i];
        return _ReelPage(
          key: ValueKey(post.id),
          post: post,
          player: _players[post.id],
          failed: _failed.contains(post.id),
          active: i == _index,
          paused: _userPaused && i == _index,
          onTap: _togglePause,
          onFullScreen: () => unawaited(_openFullScreen(post)),
          moreInRail: widget.onBack == null,
          onSave: () => unawaited(
            ref.read(feedControllerProvider(_tab).notifier).toggleSave(post.id),
          ),
          actions: PostActions(context, ref, _tab),
        );
      },
    );
  }
}

/// Friends · Following · For You (HANDOFF Phase 3). Only For You has a feed
/// behind it yet, so it is the one tab shown.
// shortcut: Friends and Following are hidden until the API has those feeds.
class _FeedTabs extends StatelessWidget {
  const _FeedTabs();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    // heightFactor: 1 keeps the bar as tall as its buttons. A bare Center
    // fills the screen, and the Row then centres the buttons mid-screen.
    return Center(
      heightFactor: 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.playerForYou,
            style: AppTypography.display(color: fox.onMedia),
          ),
          const SizedBox(height: 4),
          Container(
            width: 24,
            height: 2,
            decoration: BoxDecoration(
              color: fox.onMedia,
              borderRadius: AppRadius.brPill,
            ),
          ),
        ],
      ),
    );
  }
}

/// A plain page for a loading, empty or failed state, clear of the buttons
/// floating over the top.
class _Plain extends StatelessWidget {
  const _Plain({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(padding: const EdgeInsets.only(top: 56), child: child),
      );
}

class _ReelPage extends StatelessWidget {
  const _ReelPage({
    required this.post,
    required this.player,
    required this.failed,
    required this.active,
    required this.paused,
    required this.onTap,
    required this.onFullScreen,
    required this.onSave,
    required this.actions,
    this.moreInRail = false,
    super.key,
  });

  final Post post;
  final VideoPlayerController? player;
  final bool failed;
  final bool active;
  final bool paused;
  final VoidCallback onTap;
  final VoidCallback onFullScreen;
  final VoidCallback onSave;
  final PostActions actions;

  /// Puts the post's menu at the foot of the rail, for when the top bar has
  /// no room for it.
  final bool moreInRail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final controller = player;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: fox.mediaBg),
        // The poster holds the screen until the first frame is ready.
        if (post.posterUrl != null)
          Image.network(
            resolveAssetUrl(post.posterUrl!),
            fit: BoxFit.cover,
            // Full screen wide, not the poster's own (maybe 4K) size.
            cacheWidth: decodeWidthFor(
              width: MediaQuery.sizeOf(context).width,
              height: null,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        if (controller != null)
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (!value.isInitialized) {
                return Center(
                  child: CircularProgressIndicator(color: fox.onMedia),
                );
              }
              // Upright video fills the screen; wide video is shown whole,
              // centred on black, with a way to turn it sideways.
              if (value.aspectRatio > 1) {
                return ColoredBox(
                  color: fox.mediaBg,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AspectRatio(
                          aspectRatio: value.aspectRatio,
                          child: VideoPlayer(controller),
                        ),
                        const SizedBox(height: 12),
                        // Room for the button, drawn above the tap layer.
                        const Opacity(
                          opacity: 0,
                          child: _FullScreenButton(onTap: null),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: value.size.width,
                  height: value.size.height,
                  child: VideoPlayer(controller),
                ),
              );
            },
          )
        else if (!failed)
          Center(child: CircularProgressIndicator(color: fox.onMedia)),
        // A tap anywhere on the picture plays or pauses.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onTap,
          ),
        ),
        const _Shade(),
        // The Full screen button sits over the tap layer so it can be hit.
        if (controller != null)
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) =>
                value.isInitialized && value.aspectRatio > 1
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Where the video is, so the button sits under it.
                            AspectRatio(aspectRatio: value.aspectRatio),
                            const SizedBox(height: 12),
                            _FullScreenButton(onTap: onFullScreen),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
          ),
        if (paused)
          Center(
            child: IgnorePointer(
              child: Icon(
                Icons.play_arrow_rounded,
                size: 84,
                color: fox.onMedia,
              ),
            ),
          ),
        if (failed)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                l10n.republicVideoFailed,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: fox.onMedia),
              ),
            ),
          ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _SocialBlock(post: post, actions: actions),
                  ),
                  const SizedBox(width: 12),
                  _Rail(
                    post: post,
                    actions: actions,
                    onSave: onSave,
                    more: moreInRail,
                  ),
                ],
              ),
            ),
          ),
        ),
        // How far along it is, as a thin line at the bottom.
        if (controller != null && active)
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: 3,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: false,
                padding: EdgeInsets.zero,
                colors: VideoProgressColors(
                  playedColor: fox.onMedia,
                  bufferedColor: fox.onMedia.withValues(alpha: 0.4),
                  backgroundColor: fox.onMedia.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FullScreenButton extends StatelessWidget {
  const _FullScreenButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.glassOnMedia,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fullscreen_rounded, size: 18, color: fox.onMedia),
              const SizedBox(width: 6),
              Text(
                context.l10n.playerFullScreen,
                style: AppTypography.label(color: fox.onMedia),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fade at the top and bottom so the words read over any picture.
class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.55, 1],
              colors: [
                context.fox.mediaBg.withValues(alpha: 0.35),
                context.fox.mediaBg.withValues(alpha: 0),
                context.fox.mediaScrim,
              ],
            ),
          ),
        ),
      );
}

/// Who posted it, then the event it is for and an I'm in button.
class _SocialBlock extends StatelessWidget {
  const _SocialBlock({required this.post, required this.actions});

  final Post post;
  final PostActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final listing = post.listing;
    final category = listing?.category;
    final facts = listing == null ? '' : _facts(context, listing);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: post.author.isDeleted
              ? null
              : () =>
                  unawaited(context.push(RouteNames.citizen(post.author.id))),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FoxAvatar(
                name: post.author.name,
                imageUrl: post.author.imageUrl,
                size: 36,
                ring: true,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  post.author.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 15, color: fox.onMedia),
                ),
              ),
            ],
          ),
        ),
        if (post.location?.city != null) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: fox.onMedia),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  post.location!.city!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 12, color: fox.onMedia),
                ),
              ),
            ],
          ),
        ],
        if (category != null && category.isNotEmpty) ...[
          const SizedBox(height: 10),
          EyebrowLabel(categoryLabel(category), color: fox.onMedia),
        ],
        if (listing != null) ...[
          const SizedBox(height: 4),
          Text(
            listing.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.display(size: 20, color: fox.onMedia),
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              facts,
              style: AppTypography.body(size: 13, color: fox.onMedia),
            ),
          ],
        ],
        if (post.content.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            post.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(size: 13, color: fox.onMedia),
          ),
        ],
        if (listing != null) ...[
          const SizedBox(height: 12),
          FoxButton(
            label: l10n.playerImIn,
            onPressed: () => actions.openListing(post),
            height: 44,
          ),
        ],
      ],
    );
  }

  /// "Tonight 6 PM · ₱350": when it is, then the price, each left out when
  /// the listing has none.
  static String _facts(BuildContext context, CatalogItem item) {
    final locale = Localizations.localeOf(context).toString();
    final at = item.eventStartAt;
    final price = item.price;
    return [
      if (at != null) DateFormat('EEE d MMM · h:mm a', locale).format(at),
      if (price != null && price > 0) formatMoney(price, item.currency),
    ].join(' · ');
  }
}

/// Like, comment, save and share down the right edge: 48 glass circles with
/// their counts.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.post,
    required this.actions,
    required this.onSave,
    required this.more,
  });

  final Post post;
  final PostActions actions;
  final VoidCallback onSave;
  final bool more;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final compact = NumberFormat.compact(
      locale: Localizations.localeOf(context).toString(),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RailButton(
          tooltip: l10n.republicLike,
          icon: post.isLikedByMe
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          color: post.isLikedByMe ? fox.primary : null,
          label: compact.format(post.likesCount),
          onTap: () => unawaited(actions.like(post.id)),
        ),
        _RailButton(
          tooltip: l10n.republicComments,
          icon: Icons.chat_bubble_outline_rounded,
          label: compact.format(post.commentsCount),
          onTap: () => unawaited(actions.comments(post.id)),
        ),
        _RailButton(
          tooltip: post.isSavedByMe ? l10n.playerUnsave : l10n.playerSave,
          icon: post.isSavedByMe
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          label: l10n.playerSave,
          onTap: onSave,
        ),
        _RailButton(
          tooltip: l10n.republicShare,
          icon: Icons.reply_rounded,
          mirror: true,
          label: compact.format(post.sharesCount),
          onTap: () => unawaited(actions.share(post)),
        ),
        if (more)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: IconButton(
              tooltip: l10n.republicMore,
              onPressed: () => unawaited(actions.menu(post)),
              icon: Icon(Icons.more_horiz_rounded, color: fox.onMedia),
            ),
          ),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    required this.label,
    this.color,
    this.mirror = false,
  });

  final String tooltip;
  final IconData icon;
  final String label;

  /// Defaults to `onMedia`: the rail sits on the video.
  final Color? color;

  /// Flips the icon: the share arrow points right.
  final bool mirror;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final glyph = Icon(icon, size: 24, color: color ?? fox.onMedia);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: tooltip,
            child: Material(
              color: fox.glassOnMedia,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: mirror
                        ? Transform.flip(flipX: true, child: glyph)
                        : glyph,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.display(size: 12, color: fox.onMedia),
          ),
        ],
      ),
    );
  }
}
