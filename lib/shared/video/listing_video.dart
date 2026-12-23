import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/shared/video/video_poster.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:video_player/video_player.dart';

/// A venue's, event's or listing's one video, upright as the server makes it
/// (720×1280). It shows its poster until tapped, then plays in place; a tap
/// pauses and plays again. Nothing loads until the first tap.
// shortcut: plays inline only; add full screen if people ask for it.
class ListingVideo extends ConsumerStatefulWidget {
  const ListingVideo({required this.url, this.maxHeight = 420, super.key});

  final String url;

  /// The tallest it may be; it keeps 9:16 inside that.
  final double maxHeight;

  @override
  ConsumerState<ListingVideo> createState() => _ListingVideoState();
}

class _ListingVideoState extends ConsumerState<ListingVideo> {
  VideoPlayerController? _player;
  bool _starting = false;
  bool _failed = false;

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _tap() async {
    final player = _player;
    if (player != null) {
      unawaited(player.value.isPlaying ? player.pause() : player.play());
      setState(() {});
      return;
    }
    if (_starting) return;
    setState(() {
      _starting = true;
      _failed = false;
    });
    final created = ref.read(reelPlayerFactoryProvider)(widget.url);
    try {
      await created.initialize();
      await created.setLooping(true);
      if (!mounted) {
        unawaited(created.dispose());
        return;
      }
      created.addListener(_changed);
      unawaited(created.play());
      setState(() {
        _player = created;
        _starting = false;
      });
    } on Object {
      unawaited(created.dispose());
      if (!mounted) return;
      setState(() {
        _starting = false;
        _failed = true;
      });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final player = _player;
    final playing = player?.value.isPlaying ?? false;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxHeight),
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: ClipRRect(
            borderRadius: AppRadius.brLg,
            child: Semantics(
              button: true,
              label: context.l10n.listingVideoPlay,
              child: GestureDetector(
                key: const ValueKey('listing-video'),
                behavior: HitTestBehavior.opaque,
                onTap: _tap,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (player != null)
                      VideoPlayer(player)
                    else
                      PhotoBox(url: videoPosterUrl(widget.url), radius: 0),
                    if (!playing)
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: fox.scrim,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: _starting
                              ? SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: fox.onMedia,
                                  ),
                                )
                              : Icon(
                                  _failed
                                      ? Icons.refresh_rounded
                                      : Icons.play_arrow_rounded,
                                  color: fox.onMedia,
                                  size: 32,
                                ),
                        ),
                      ),
                    // A thin edge so a dark frame does not melt into the page.
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.brLg,
                          border: Border.all(color: fox.line),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
