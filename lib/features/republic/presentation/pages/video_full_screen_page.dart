import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_actions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

/// A wide video played sideways, full screen (HANDOFF Phase 3,
/// `FlowVideoFull`). It drives the player it is given, the one the upright
/// player was using, so the video carries on where it was. The controls hide
/// after 3 seconds; a tap shows them again.
class VideoFullScreenPage extends ConsumerStatefulWidget {
  const VideoFullScreenPage({
    required this.postId,
    required this.player,
    this.tab,
    super.key,
  });

  final String postId;

  /// The feed the post is in, so likes and saves show as they change.
  final String? tab;
  final VideoPlayerController player;

  @override
  ConsumerState<VideoFullScreenPage> createState() =>
      _VideoFullScreenPageState();
}

class _VideoFullScreenPageState extends ConsumerState<VideoFullScreenPage> {
  static const _speeds = [1.0, 1.5, 2.0, 0.5];

  Timer? _hide;
  bool _controls = true;

  @override
  void initState() {
    super.initState();
    unawaited(
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]),
    );
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive));
    // After the first frame: starting it notifies the player's listeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.player.value.isPlaying) {
        unawaited(widget.player.play());
      }
    });
    _scheduleHide();
  }

  @override
  void dispose() {
    _hide?.cancel();
    // Back to whatever the phone allows, and the bars back.
    unawaited(SystemChrome.setPreferredOrientations(const []));
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _scheduleHide() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _controls = false);
    });
  }

  /// Any touch shows the controls and restarts their 3 seconds.
  void _poke() {
    setState(() => _controls = true);
    _scheduleHide();
  }

  void _togglePlay() {
    final player = widget.player;
    unawaited(player.value.isPlaying ? player.pause() : player.play());
    _poke();
  }

  void _nextSpeed() {
    final now = widget.player.value.playbackSpeed;
    final at = _speeds.indexOf(now);
    unawaited(
      widget.player.setPlaybackSpeed(_speeds[(at + 1) % _speeds.length]),
    );
    _poke();
  }

  Post? _post() {
    final feed = ref.watch(feedControllerProvider(widget.tab)).value;
    for (final p in feed?.posts ?? const <Post>[]) {
      if (p.id == widget.postId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final post = _post();
    final actions = PostActions(context, ref, widget.tab);
    final compact = NumberFormat.compact(
      locale: Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      backgroundColor: fox.mediaBg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _controls
            ? () {
                _hide?.cancel();
                setState(() => _controls = false);
              }
            : _poke,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: widget.player,
                builder: (context, value, _) => AspectRatio(
                  aspectRatio: value.isInitialized ? value.aspectRatio : 16 / 9,
                  child: VideoPlayer(widget.player),
                ),
              ),
            ),
            if (_controls)
              ColoredBox(
                color: fox.mediaScrim.withValues(alpha: 0.35),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            FoxIconButton(
                              icon: Icons.arrow_back_rounded,
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: () => Navigator.of(context).pop(),
                              variant: FoxIconButtonVariant.onMedia,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post?.listing?.title ?? post?.content ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.display(
                                      size: 15,
                                      color: fox.onMedia,
                                    ),
                                  ),
                                  if (post != null)
                                    Text(
                                      post.author.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.body(
                                        size: 12,
                                        color: fox.onMedia,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (post != null) ...[
                              FoxIconButton(
                                icon: Icons.more_vert_rounded,
                                tooltip: l10n.republicMore,
                                onPressed: () => unawaited(actions.menu(post)),
                                variant: FoxIconButtonVariant.onMedia,
                                size: 40,
                              ),
                              const SizedBox(width: 8),
                              FoxIconButton(
                                icon: Icons.share_outlined,
                                tooltip: l10n.republicShare,
                                onPressed: () => unawaited(actions.share(post)),
                                variant: FoxIconButtonVariant.onMedia,
                                size: 40,
                              ),
                            ],
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: ValueListenableBuilder<VideoPlayerValue>(
                              valueListenable: widget.player,
                              builder: (context, value, _) => FoxIconButton(
                                icon: value.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                tooltip: value.isPlaying
                                    ? l10n.playerPause
                                    : l10n.playerPlay,
                                onPressed: _togglePlay,
                                variant: FoxIconButtonVariant.onMedia,
                                size: 64,
                                iconSize: 36,
                              ),
                            ),
                          ),
                        ),
                        _Scrubber(player: widget.player, onTouch: _poke),
                        Row(
                          children: [
                            if (post != null) ...[
                              _SmallAction(
                                tooltip: l10n.republicLike,
                                icon: post.isLikedByMe
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: post.isLikedByMe ? fox.primary : null,
                                label: compact.format(post.likesCount),
                                onTap: () => unawaited(actions.like(post.id)),
                              ),
                              _SmallAction(
                                tooltip: l10n.republicComments,
                                icon: Icons.chat_bubble_outline_rounded,
                                label: compact.format(post.commentsCount),
                                onTap: () =>
                                    unawaited(actions.comments(post.id)),
                              ),
                              _SmallAction(
                                tooltip: post.isSavedByMe
                                    ? l10n.playerUnsave
                                    : l10n.playerSave,
                                icon: post.isSavedByMe
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                label: l10n.playerSave,
                                onTap: () => unawaited(
                                  ref
                                      .read(
                                        feedControllerProvider(widget.tab)
                                            .notifier,
                                      )
                                      .toggleSave(post.id),
                                ),
                              ),
                            ],
                            const Spacer(),
                            // shortcut: no captions toggle; posts carry no
                            // caption tracks yet.
                            ValueListenableBuilder<VideoPlayerValue>(
                              valueListenable: widget.player,
                              builder: (context, value, _) => TextButton(
                                onPressed: _nextSpeed,
                                child: Text(
                                  l10n.playerSpeed(
                                    NumberFormat('0.#').format(
                                      value.playbackSpeed,
                                    ),
                                  ),
                                  style: AppTypography.display(
                                    size: 14,
                                    color: fox.onMedia,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Elapsed time, a scrubber, and the length.
class _Scrubber extends StatelessWidget {
  const _Scrubber({required this.player, required this.onTouch});

  final VideoPlayerController player;
  final VoidCallback onTouch;

  static String _time(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final style = AppTypography.body(size: 12, color: fox.onMedia);
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      builder: (context, value, _) {
        final total = value.duration.inMilliseconds;
        final at = value.position.inMilliseconds.clamp(0, total);
        return Row(
          children: [
            Text(_time(value.position), style: style),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: fox.onMedia,
                  inactiveTrackColor: fox.onMedia.withValues(alpha: 0.3),
                  thumbColor: fox.onMedia,
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: Slider(
                  value: total == 0 ? 0 : at / total,
                  onChanged: total == 0
                      ? null
                      : (v) {
                          onTouch();
                          unawaited(
                            player.seekTo(
                              Duration(milliseconds: (v * total).round()),
                            ),
                          );
                        },
                ),
              ),
            ),
            Text(_time(value.duration), style: style),
          ],
        );
      },
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color ?? fox.onMedia),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTypography.display(size: 13, color: fox.onMedia),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
