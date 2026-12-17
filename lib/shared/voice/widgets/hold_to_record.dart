import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/waveform_bars.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A red mic: hold to record, release to send, slide left to cancel. While
/// recording, [idle] gives way to a red dot, the timer, the live waveform
/// and a delete button. Stops by itself at [maxLength].
class HoldToRecord extends ConsumerStatefulWidget {
  const HoldToRecord({
    required this.onRecorded,
    this.idle = const SizedBox.shrink(),
    this.trailing,
    this.action,
    this.maxLength = const Duration(seconds: 60),
    this.enabled = true,
    this.size = 52,
    super.key,
  });

  final ValueChanged<VoiceRecording> onRecorded;
  final Widget idle;

  /// Drawn after the mic, such as Extend in a private chat.
  final Widget? trailing;

  /// Drawn in the mic's place while set, such as Send once text is typed.
  final Widget? action;
  final Duration maxLength;
  final bool enabled;
  final double size;

  @override
  ConsumerState<HoldToRecord> createState() => _HoldToRecordState();
}

class _HoldToRecordState extends ConsumerState<HoldToRecord> {
  static const _cancelDrag = 80.0;

  /// Made on the first hold, so a screen that never records opens no mic.
  VoiceRecorder? _mic;

  VoiceRecorder get _recorder => _mic ??= ref.read(voiceRecorderProvider)();
  StreamSubscription<double>? _levels;
  Timer? _tick;
  final _heard = <double>[];
  late DateTime _startedAt;
  Duration _elapsed = Duration.zero;
  bool _recording = false;

  @override
  void dispose() {
    unawaited(_levels?.cancel());
    _tick?.cancel();
    unawaited(_mic?.dispose());
    super.dispose();
  }

  Future<void> _start() async {
    if (!widget.enabled || _recording) return;
    final allowed = await _recorder.start();
    if (!mounted) return;
    if (!allowed) {
      showTopToast(context, context.l10n.voiceMicDenied);
      return;
    }
    _heard.clear();
    _levels = _recorder.levels.listen((l) => setState(() => _heard.add(l)));
    _startedAt = DateTime.now();
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final elapsed = DateTime.now().difference(_startedAt);
      setState(() => _elapsed = elapsed);
      if (elapsed >= widget.maxLength) unawaited(_finish(send: true));
    });
    setState(() {
      _recording = true;
      _elapsed = Duration.zero;
    });
  }

  Future<void> _finish({required bool send}) async {
    if (!_recording) return;
    _tick?.cancel();
    await _levels?.cancel();
    final duration = _elapsed > widget.maxLength ? widget.maxLength : _elapsed;
    setState(() => _recording = false);
    if (!send || duration < const Duration(milliseconds: 600)) {
      await _recorder.cancel();
      return;
    }
    final clip = await _recorder.stop();
    if (clip == null || !mounted) return;
    widget.onRecorded(
      VoiceRecording(
        clip: clip,
        duration: duration,
        waveform: sampleWaveform(_heard),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final mic = Semantics(
      button: true,
      enabled: widget.enabled,
      label: l10n.voiceHoldToRecord,
      child: GestureDetector(
        onLongPressStart: (_) => unawaited(_start()),
        onLongPressMoveUpdate: (d) {
          if (d.offsetFromOrigin.dx < -_cancelDrag) {
            unawaited(_finish(send: false));
          }
        },
        onLongPressEnd: (_) => unawaited(_finish(send: true)),
        onTap: widget.enabled
            ? () => showTopToast(context, l10n.voiceHoldHint)
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.enabled ? fox.primaryStrong : fox.lineStrong,
            boxShadow: _recording
                ? [BoxShadow(color: fox.primarySoft, spreadRadius: 8)]
                : null,
          ),
          child: Icon(
            Icons.mic_rounded,
            color: fox.onPrimary,
            size: widget.size * 0.5,
          ),
        ),
      ),
    );
    return Row(
      children: [
        Expanded(
          child: _recording
              ? Semantics(
                  liveRegion: true,
                  label: l10n.voiceRecordingAt(voicePillClock(_elapsed)),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: l10n.voiceDelete,
                        onPressed: () => unawaited(_finish(send: false)),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: fox.primaryStrong,
                        ),
                      ),
                      Icon(Icons.circle, size: 10, color: fox.primaryStrong),
                      const SizedBox(width: 6),
                      ExcludeSemantics(
                        child: Text(
                          voicePillClock(_elapsed),
                          style: AppTypography.cardTitle(
                            color: fox.primaryText,
                          ).copyWith(
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _heard.isEmpty
                            ? Text(
                                l10n.voiceSlideToCancel,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(color: fox.muted),
                              )
                            : WaveformBars(
                                levels: _heard.length > 36
                                    ? _heard.sublist(_heard.length - 36)
                                    : _heard,
                                progress: 1,
                                played: fox.primaryStrong,
                                idle: fox.lineStrong,
                                height: 28,
                              ),
                      ),
                    ],
                  ),
                )
              : widget.idle,
        ),
        const SizedBox(width: 8),
        if (widget.action != null && !_recording) widget.action! else mic,
        if (widget.trailing != null) ...[
          const SizedBox(width: 8),
          widget.trailing!,
        ],
      ],
    );
  }
}
