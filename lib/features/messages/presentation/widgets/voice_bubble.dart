import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/asset_url.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:video_player/video_player.dart';

/// A voice message is an .m4a attachment (api#645).
bool isVoiceUrl(String url) =>
    (Uri.tryParse(url)?.path ?? url).toLowerCase().endsWith('.m4a');

/// Minutes and seconds, as 0:14.
String voiceClock(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// The one voice message playing, so starting another pauses it.
final ValueNotifier<Object?> _playing = ValueNotifier<Object?>(null);

/// Play and pause for one voice message. The sound is only loaded when first
/// played, so a long chat does not open a player per message.
class VoiceBubble extends StatefulWidget {
  const VoiceBubble({required this.url, this.labelColor, super.key});

  /// The colour of the label, for a bubble with a coloured background.
  final Color? labelColor;

  final String url;

  @override
  State<VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<VoiceBubble> {
  VideoPlayerController? _player;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _playing.addListener(_yield);
  }

  @override
  void dispose() {
    _playing.removeListener(_yield);
    unawaited(_player?.dispose());
    super.dispose();
  }

  void _yield() {
    final player = _player;
    if (_playing.value != this && (player?.value.isPlaying ?? false)) {
      unawaited(player!.pause());
    }
  }

  Future<void> _toggle() async {
    if (_loading) return;
    var player = _player;
    if (player != null && player.value.isPlaying) {
      await player.pause();
      return;
    }
    _playing.value = this;
    try {
      if (player == null) {
        setState(() => _loading = true);
        // Demo notes from the mock backend ship as assets.
        player = widget.url.startsWith('asset:')
            ? VideoPlayerController.asset(widget.url.substring(6))
            : VideoPlayerController.networkUrl(
                Uri.parse(resolveAssetUrl(widget.url)),
              );
        // An address the phone cannot reach would otherwise spin forever.
        await player.initialize().timeout(const Duration(seconds: 15));
        if (!mounted) {
          await player.dispose();
          return;
        }
        setState(() {
          _player = player;
          _loading = false;
        });
      }
      if (player.value.position >= player.value.duration) {
        await player.seekTo(Duration.zero);
      }
      if (_playing.value == this) await player.play();
    } on Object {
      if (_player == null) await player?.dispose();
      if (!mounted) return;
      setState(() => _loading = false);
      showTopToast(context, context.l10n.voicePlayFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (player == null) return _row(context, null);
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      builder: (context, value, _) => _row(context, value),
    );
  }

  Widget _row(BuildContext context, VideoPlayerValue? value) {
    final l10n = context.l10n;
    final fox = context.fox;
    final playing = value?.isPlaying ?? false;
    final length = value?.duration ?? Duration.zero;
    final done = value == null || length == Duration.zero
        ? 0.0
        : (value.position.inMilliseconds / length.inMilliseconds)
            .clamp(0.0, 1.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: playing ? l10n.voicePause : l10n.voicePlay,
          style: IconButton.styleFrom(
            backgroundColor: fox.primaryStrong,
            foregroundColor: fox.onPrimary,
            minimumSize: const Size(44, 44),
          ),
          onPressed: _toggle,
          icon: _loading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fox.onPrimary,
                  ),
                )
              : Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 110,
          child: LinearProgressIndicator(
            value: done,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
            color: fox.primaryStrong,
            backgroundColor: fox.lineStrong,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value == null
                ? l10n.voiceMessage
                : voiceClock(playing ? value.position : length),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 12,
              color: widget.labelColor ?? fox.muted,
            ),
          ),
        ),
      ],
    );
  }
}
