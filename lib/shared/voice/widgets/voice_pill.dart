import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/asset_url.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/voice/data/voice_note_cache.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/widgets/waveform_bars.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:video_player/video_player.dart';

/// Minutes and seconds, as 0:09.
String voicePillClock(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// How a pill is drawn: soft red in comments, primary for my notes in a
/// chat, white for theirs and for a voice intro.
enum VoicePillTone { soft, mine, theirs }

/// The one note playing anywhere, so starting another pauses it.
final ValueNotifier<Object?> _playing = ValueNotifier<Object?>(null);

/// A voice note player: play/pause, bars with played progress, the clock and,
/// in comments, a 1x/1.5x/2x speed chip. The sound loads on first play, and
/// is kept on the phone (see [VoiceNoteCache]) so it loads once.
class VoicePill extends ConsumerStatefulWidget {
  const VoicePill({
    required this.note,
    this.tone = VoicePillTone.soft,
    this.showSpeed = false,
    this.bubble = false,
    this.heard = false,
    this.unheard = false,
    this.autoplay = false,
    this.expand = false,
    this.onPlayed,
    super.key,
  });

  final VoiceNote note;
  final VoicePillTone tone;
  final bool showSpeed;

  /// The chat bubble: 44 high and 220 wide whatever the length, a 20 radius
  /// with a 6 tail corner on the sender's side, and the speed chip only while
  /// the note plays.
  final bool bubble;

  /// My note, and the other citizen has played it: the bars show full white.
  final bool heard;

  /// Their note, and I have not played it yet: grey bars and a red dot on
  /// the button.
  final bool unheard;

  /// Turns true to start the note by itself, when the one before it ended.
  final bool autoplay;

  /// Fills the width it is given, the bars stretching to use the room.
  final bool expand;

  /// Called once, the first time the note plays to its end.
  final VoidCallback? onPlayed;

  @override
  ConsumerState<VoicePill> createState() => _VoicePillState();
}

class _VoicePillState extends ConsumerState<VoicePill> {
  static const _speeds = [1.0, 1.5, 2.0];

  VideoPlayerController? _player;
  bool _loading = false;
  bool _reported = false;
  int _speed = 0;

  @override
  void initState() {
    super.initState();
    _playing.addListener(_yield);
  }

  @override
  void didUpdateWidget(VoicePill old) {
    super.didUpdateWidget(old);
    if (widget.autoplay && !old.autoplay) {
      final playing = _player?.value.isPlaying ?? false;
      if (!playing) unawaited(_toggle());
    }
  }

  @override
  void dispose() {
    _playing.removeListener(_yield);
    _player?.removeListener(_watch);
    unawaited(_player?.dispose());
    super.dispose();
  }

  void _yield() {
    final player = _player;
    if (_playing.value != this && (player?.value.isPlaying ?? false)) {
      unawaited(player!.pause());
    }
  }

  void _watch() {
    final v = _player?.value;
    if (v == null || _reported || v.duration == Duration.zero) return;
    if (v.position >= v.duration) {
      _reported = true;
      widget.onPlayed?.call();
    }
  }

  Future<VideoPlayerController> _open(String url) async {
    // Seeded demo notes ship as assets.
    if (url.startsWith('asset:')) {
      return VideoPlayerController.asset(url.substring(6));
    }
    // A hello recorded on this phone, before it is sent.
    if (url.startsWith('file:')) {
      return VideoPlayerController.file(File(url.substring(5)));
    }
    final remote = resolveAssetUrl(url);
    // Played from the phone once it is saved there, so a replay downloads
    // nothing. When it can't be saved, it streams as before.
    final cache = ref.read(voiceNoteCacheProvider);
    final saved = cache == null
        ? null
        : await cache
            .fileFor(widget.note, remote)
            .timeout(const Duration(seconds: 20), onTimeout: () => null)
            .catchError((Object _) => null);
    if (saved != null) return VideoPlayerController.file(saved);
    return VideoPlayerController.networkUrl(Uri.parse(remote));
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
        player = await _open(widget.note.url);
        if (!mounted) {
          await player.dispose();
          return;
        }
        // An address the phone cannot reach would otherwise spin forever.
        await player.initialize().timeout(const Duration(seconds: 15));
        if (!mounted) {
          await player.dispose();
          return;
        }
        player.addListener(_watch);
        await player.setPlaybackSpeed(_speeds[_speed]);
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

  void _nextSpeed() {
    setState(() => _speed = (_speed + 1) % _speeds.length);
    unawaited(_player?.setPlaybackSpeed(_speeds[_speed]));
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (player == null) return _pill(context, null);
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      builder: (context, value, _) => _pill(context, value),
    );
  }

  Widget _pill(BuildContext context, VideoPlayerValue? value) {
    final l10n = context.l10n;
    final fox = context.fox;
    final playing = value?.isPlaying ?? false;
    final length = (value?.duration ?? Duration.zero) == Duration.zero
        ? widget.note.duration
        : value!.duration;
    final progress = value == null || length == Duration.zero
        ? 0.0
        : (value.position.inMilliseconds / length.inMilliseconds)
            .clamp(0.0, 1.0);
    final started = value != null && value.position > Duration.zero;
    final (fill, border, button, icon, played, idle, clock) =
        switch (widget.tone) {
      VoicePillTone.soft => (
          fox.primarySoft,
          fox.primarySoftBorder,
          fox.primaryStrong,
          fox.onPrimary,
          fox.primaryStrong,
          fox.lineStrong,
          fox.primaryText,
        ),
      VoicePillTone.mine => (
          fox.primaryStrong,
          fox.primaryStrong,
          fox.surface,
          fox.primaryStrong,
          fox.onPrimary,
          fox.onPrimary.withValues(alpha: widget.bubble ? 0.45 : 0.55),
          fox.onPrimary,
        ),
      VoicePillTone.theirs => (
          fox.surface,
          fox.line,
          fox.primaryStrong,
          fox.onPrimary,
          fox.primaryStrong,
          started || widget.unheard ? fox.lineStrong : fox.primaryStrong,
          started ? fox.primaryText : fox.muted,
        ),
    };
    final seconds = voicePillClock(
      playing || started ? (value?.position ?? Duration.zero) : length,
    );
    return Semantics(
      label: l10n.voiceNoteLabel(voicePillClock(length)),
      child: Container(
        width: widget.bubble ? 220 : null,
        height: widget.bubble ? 44 : null,
        constraints: widget.bubble || widget.expand
            ? null
            : const BoxConstraints(maxWidth: 340),
        padding: widget.bubble
            ? const EdgeInsets.fromLTRB(4, 4, 10, 4)
            : const EdgeInsets.fromLTRB(6, 6, 10, 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: widget.bubble
              // The 36 button sits 4 in, so the ends are 18 + 4 = 22,
              // concentric with it. Only the tail corner is small.
              ? BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(
                    widget.tone == VoicePillTone.mine ? 22 : 6,
                  ),
                  bottomRight: Radius.circular(
                    widget.tone == VoicePillTone.mine ? 6 : 22,
                  ),
                )
              : AppRadius.brPill,
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  tooltip: playing ? l10n.voicePause : l10n.voicePlay,
                  style: IconButton.styleFrom(
                    backgroundColor: button,
                    foregroundColor: icon,
                    minimumSize:
                        widget.bubble ? const Size(36, 36) : const Size(44, 44),
                    padding: widget.bubble ? EdgeInsets.zero : null,
                  ),
                  onPressed: _toggle,
                  icon: _loading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: icon,
                          ),
                        )
                      : Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                ),
                if (widget.unheard && !started)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: IgnorePointer(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: fox.primaryStrong,
                          shape: BoxShape.circle,
                          border: Border.all(color: fox.surface, width: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: widget.bubble ? 8 : 10),
            if (widget.expand)
              Expanded(child: _bars(progress, started, playing, played, idle))
            else
              Flexible(
                fit: widget.bubble ? FlexFit.tight : FlexFit.loose,
                child: SizedBox(
                  width: widget.bubble ? null : 150,
                  child: _bars(progress, started, playing, played, idle),
                ),
              ),
            SizedBox(width: widget.bubble ? 8 : 10),
            ExcludeSemantics(
              child: Text(
                seconds,
                style: AppTypography.cardTitle(color: clock, size: 13).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (widget.showSpeed && (!widget.bubble || playing || started)) ...[
              const SizedBox(width: 6),
              Semantics(
                button: true,
                label: l10n.voiceSpeed(_label(_speeds[_speed])),
                child: InkWell(
                  onTap: _nextSpeed,
                  customBorder: const StadiumBorder(),
                  child: Container(
                    constraints:
                        BoxConstraints(minHeight: widget.bubble ? 24 : 32),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: fox.ink,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        _label(_speeds[_speed]),
                        style: AppTypography.cardTitle(
                          color: fox.surface,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _barsIdle(bool started, bool playing, Color played, Color idle) {
    // Mine: 45% white until the other citizen has played it, then full.
    if (widget.bubble && widget.tone == VoicePillTone.mine) {
      return widget.heard ? played : idle;
    }
    if (widget.unheard && !started) return idle;
    return started || playing ? idle : played;
  }

  Widget _bars(
    double progress,
    bool started,
    bool playing,
    Color played,
    Color idle,
  ) =>
      WaveformBars(
        levels: widget.note.waveform,
        progress: started ? progress : 0,
        played: played,
        idle: _barsIdle(started, playing, played, idle),
        pitch: widget.expand ? 6 : null,
      );

  static String _label(double s) =>
      '${s == s.roundToDouble() ? s.toInt() : s}x';
}
