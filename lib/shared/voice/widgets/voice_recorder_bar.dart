import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/voice/data/local_clip.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/waveform_bars.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

enum _Phase { idle, recording, review, sending }

/// The voice side of a composer. Tap the mic to record hands-free and tap
/// Stop to finish, or hold it and let go; sliding left while holding throws
/// the note away. Either way the note then waits in review, to be played
/// back, deleted or sent. Recording stops by itself at [maxLength], also
/// into review. Nothing is sent until Send is tapped.
class VoiceRecorderBar extends ConsumerStatefulWidget {
  const VoiceRecorderBar({
    required this.onSend,
    this.idle = const SizedBox.shrink(),
    this.voiceEnabled = true,
    this.showTextSend = false,
    this.onTextSend,
    this.hasDraft,
    this.maxLength = const Duration(seconds: 60),
    super.key,
  });

  /// Uploads the note. False keeps it in review, to try again.
  final Future<bool> Function(VoiceRecording recording) onSend;

  /// Shown while nothing is recorded, such as the text field.
  final Widget idle;
  final bool voiceEnabled;

  /// The round button sends typed text instead of recording; a null
  /// [onTextSend] shows it disabled.
  final bool showTextSend;
  final VoidCallback? onTextSend;

  /// True while a note is being recorded or waits to be sent.
  final ValueNotifier<bool>? hasDraft;
  final Duration maxLength;

  @override
  ConsumerState<VoiceRecorderBar> createState() => _VoiceRecorderBarState();
}

class _VoiceRecorderBarState extends ConsumerState<VoiceRecorderBar> {
  static const _cancelDrag = 80.0;
  static const _minLength = Duration(milliseconds: 600);
  static const _step = Duration(milliseconds: 200);
  static const _liveBars = 36;
  static const _iconCurve = Cubic(0.2, 0, 0, 1);

  /// Made on the first recording, so a sheet that never records opens no mic.
  VoiceRecorder? _mic;

  VoiceRecorder get _recorder => _mic ??= ref.read(voiceRecorderProvider)();
  StreamSubscription<double>? _levels;
  Timer? _tick;
  final _heard = <double>[];
  Duration _elapsed = Duration.zero;
  _Phase _phase = _Phase.idle;

  /// Recording while the mic is held, as opposed to tapped.
  bool _hold = false;
  bool _starting = false;
  bool _fingerDown = false;
  bool _pressed = false;
  double _dx = 0;
  VoiceRecording? _draft;
  VoiceNote? _playback;

  @override
  void dispose() {
    unawaited(_levels?.cancel());
    _tick?.cancel();
    unawaited(_mic?.dispose());
    final note = _playback;
    if (note != null) unawaited(deleteLocalNote(note));
    super.dispose();
  }

  void _setPhase(_Phase phase) {
    setState(() => _phase = phase);
    widget.hasDraft?.value = phase != _Phase.idle;
  }

  Future<void> _start({required bool hold}) async {
    if (!widget.voiceEnabled || _phase != _Phase.idle || _starting) return;
    // A second tap while the microphone is being asked for opens no second
    // recording.
    _starting = true;
    final bool allowed;
    try {
      allowed = await _recorder.start();
    } finally {
      _starting = false;
    }
    if (!mounted) return;
    if (!allowed) {
      showTopToast(context, context.l10n.voiceMicDenied);
      return;
    }
    _heard.clear();
    _levels = _recorder.levels.listen((l) => setState(() => _heard.add(l)));
    // Counted in steps, not read from the clock, so tests can drive it.
    _tick = Timer.periodic(_step, (_) {
      setState(() => _elapsed += _step);
      if (_elapsed >= widget.maxLength) unawaited(_stop());
    });
    _elapsed = Duration.zero;
    _dx = 0;
    _hold = hold;
    _setPhase(_Phase.recording);
    // Let go while the microphone was still being asked for.
    if (hold && !_fingerDown) unawaited(_stop());
  }

  Future<void> _stop() async {
    final tick = _tick;
    if (_phase != _Phase.recording || tick == null) return;
    tick.cancel();
    _tick = null;
    await _stopLevels();
    final length = _elapsed > widget.maxLength ? widget.maxLength : _elapsed;
    if (length < _minLength) {
      await _recorder.cancel();
      if (mounted) _setPhase(_Phase.idle);
      return;
    }
    final clip = await _recorder.stop();
    if (!mounted) return;
    if (clip == null) {
      _setPhase(_Phase.idle);
      showTopToast(context, context.l10n.voiceRecordFailed);
      return;
    }
    final draft = VoiceRecording(
      clip: clip,
      duration: length,
      waveform: sampleWaveform(_heard),
    );
    final note = await localNote(draft);
    if (!mounted) {
      unawaited(deleteLocalNote(note));
      return;
    }
    _draft = draft;
    _playback = note;
    _dx = 0;
    _setPhase(_Phase.review);
  }

  /// Cancels the level stream once; a second cancel is never awaited.
  Future<void> _stopLevels() async {
    final levels = _levels;
    _levels = null;
    await levels?.cancel();
  }

  Future<void> _discard() async {
    final recording = _phase == _Phase.recording;
    _tick?.cancel();
    _tick = null;
    await _stopLevels();
    if (recording) await _recorder.cancel();
    final note = _playback;
    _draft = null;
    _playback = null;
    _dx = 0;
    if (mounted) _setPhase(_Phase.idle);
    if (note != null) await deleteLocalNote(note);
  }

  Future<void> _send() async {
    final draft = _draft;
    if (draft == null || _phase != _Phase.review) return;
    _setPhase(_Phase.sending);
    final sent = await widget.onSend(draft);
    if (!mounted) return;
    if (!sent) {
      _setPhase(_Phase.review);
      return;
    }
    final note = _playback;
    _draft = null;
    _playback = null;
    _setPhase(_Phase.idle);
    if (note != null) unawaited(deleteLocalNote(note));
  }

  void _tap() {
    switch (_phase) {
      case _Phase.idle:
        if (widget.showTextSend) {
          widget.onTextSend?.call();
        } else {
          unawaited(_start(hold: false));
        }
      case _Phase.recording:
        if (!_hold) unawaited(_stop());
      case _Phase.review:
        unawaited(_send());
      case _Phase.sending:
        break;
    }
  }

  bool get _active => switch (_phase) {
        _Phase.idle =>
          widget.showTextSend ? widget.onTextSend != null : widget.voiceEnabled,
        _Phase.recording || _Phase.review => true,
        _Phase.sending => false,
      };

  /// The long press stays attached through a held recording, or the gesture
  /// would be dropped halfway.
  bool get _holdable =>
      (_phase == _Phase.idle && !widget.showTextSend && widget.voiceEnabled) ||
      (_phase == _Phase.recording && _hold);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    Duration motion(int ms) =>
        still ? Duration.zero : Duration(milliseconds: ms);

    final content = switch (_phase) {
      _Phase.idle => KeyedSubtree(
          key: const ValueKey('idle'),
          child: widget.idle,
        ),
      _Phase.recording => KeyedSubtree(
          key: const ValueKey('recording'),
          child: _recordingRow(context, still: still),
        ),
      _Phase.review || _Phase.sending => KeyedSubtree(
          key: const ValueKey('review'),
          child: _reviewRow(context),
        ),
    };

    return ConstrainedBox(
      // Recording and review are as tall as the one-line field, so the
      // comments above never jump.
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: motion(200),
              reverseDuration: motion(150),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeOut,
              child: content,
            ),
          ),
          const SizedBox(width: 8),
          _button(context, still: still, motion: motion),
        ],
      ),
    );
  }

  Widget _recordingRow(BuildContext context, {required bool still}) {
    final l10n = context.l10n;
    final fox = context.fox;
    final clock = voicePillClock(_elapsed);
    return Semantics(
      liveRegion: true,
      label: l10n.voiceRecordingAt(clock),
      child: Row(
        children: [
          if (_hold)
            const SizedBox(width: 12)
          else
            IconButton(
              tooltip: l10n.voiceDelete,
              onPressed: () => unawaited(_discard()),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: fox.primaryStrong,
              ),
            ),
          _LiveDot(still: still),
          const SizedBox(width: 6),
          ExcludeSemantics(
            child: Text(
              clock,
              style: AppTypography.cardTitle(color: fox.primaryText).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: WaveformBars(
              // Fixed slots filled with silence, so bars keep their width
              // and scroll left from the first sample.
              levels: _heard.length >= _liveBars
                  ? _heard.sublist(_heard.length - _liveBars)
                  : [
                      ...List<double>.filled(_liveBars - _heard.length, 0),
                      ..._heard,
                    ],
              progress: 1,
              played: fox.primaryStrong,
              idle: fox.lineStrong,
              height: 28,
            ),
          ),
          if (_hold) ...[
            const SizedBox(width: 8),
            Opacity(
              opacity: (1 - _dx.abs() / _cancelDrag).clamp(0.0, 1.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_left_rounded,
                      size: 16,
                      color: fox.muted,
                    ),
                    Flexible(
                      child: Text(
                        l10n.voiceSlideToCancel,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(color: fox.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reviewRow(BuildContext context) {
    final playback = _playback;
    return Row(
      children: [
        IconButton(
          tooltip: context.l10n.voiceDelete,
          onPressed:
              _phase == _Phase.sending ? null : () => unawaited(_discard()),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: context.fox.primaryStrong,
          ),
        ),
        const SizedBox(width: 4),
        if (playback != null)
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              // The same pill the posted comment shows.
              child: VoicePill(note: playback),
            ),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context, {
    required bool still,
    required Duration Function(int ms) motion,
  }) {
    final l10n = context.l10n;
    final fox = context.fox;
    final active = _active;
    final (icon, label) = switch (_phase) {
      _Phase.idle => widget.showTextSend
          ? (Icons.send_rounded, l10n.republicSend)
          : (Icons.mic_rounded, l10n.commentsRecordVoice),
      _Phase.recording => _hold
          ? (Icons.mic_rounded, l10n.voiceRecording)
          : (Icons.stop_rounded, l10n.voiceStopRecording),
      _Phase.review || _Phase.sending => (
          Icons.send_rounded,
          l10n.commentsSendVoice,
        ),
    };
    final heldLevel = _heard.isEmpty ? 0.0 : _heard.last;
    final ring = _phase == _Phase.recording && _hold
        ? (still ? 6.0 : 4 + heldLevel * 10)
        : 0.0;
    final holdable = _holdable;

    return Semantics(
      button: true,
      enabled: active,
      label: label,
      child: GestureDetector(
        onTap: active ? _tap : null,
        onTapDown: active ? (_) => setState(() => _pressed = true) : null,
        onTapUp: active ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: active ? () => setState(() => _pressed = false) : null,
        onLongPressStart: holdable
            ? (_) {
                _fingerDown = true;
                setState(() => _pressed = false);
                unawaited(_start(hold: true));
              }
            : null,
        onLongPressMoveUpdate: holdable
            ? (d) {
                if (_phase != _Phase.recording) return;
                final dx = d.offsetFromOrigin.dx;
                setState(() => _dx = dx.clamp(-_cancelDrag, 0.0));
                if (dx <= -_cancelDrag) unawaited(_discard());
              }
            : null,
        onLongPressEnd: holdable
            ? (_) {
                setState(() {
                  _fingerDown = false;
                  _dx = 0;
                });
                unawaited(_stop());
              }
            : null,
        child: AnimatedContainer(
          // Follows the finger at once, eases back once let go.
          duration: _fingerDown ? Duration.zero : motion(200),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(_dx, 0, 0),
          child: AnimatedScale(
            scale: _pressed && active ? 0.96 : 1,
            duration: motion(150),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: motion(120),
              curve: Curves.easeOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? fox.primaryStrong : fox.lineStrong,
                // The ring follows the voice while the mic is held.
                boxShadow: [
                  BoxShadow(color: fox.primarySoft, spreadRadius: ring),
                ],
              ),
              child: AnimatedSwitcher(
                duration: motion(300),
                switchInCurve: _iconCurve,
                switchOutCurve: _iconCurve,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale:
                        Tween<double>(begin: 0.25, end: 1).animate(animation),
                    child: child,
                  ),
                ),
                child: _phase == _Phase.sending
                    ? SizedBox(
                        key: const ValueKey('sending'),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fox.onPrimary,
                        ),
                      )
                    : Icon(
                        icon,
                        key: ValueKey(icon),
                        color: fox.onPrimary,
                        size: 22,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The red dot while recording: it slowly fades in and out, because the
/// recording is live. Still where animations are turned off.
class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.still});

  final bool still;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.35,
  );

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_LiveDot old) {
    super.didUpdateWidget(old);
    if (old.still != widget.still) _follow();
  }

  void _follow() {
    if (widget.still) {
      _blink.value = 1;
    } else {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: CurvedAnimation(parent: _blink, curve: Curves.easeInOut),
        child: Icon(Icons.circle, size: 10, color: context.fox.primaryStrong),
      );
}
