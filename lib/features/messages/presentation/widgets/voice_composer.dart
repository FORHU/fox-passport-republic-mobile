import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/voice_recorder.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_bubble.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The longest voice message the API takes.
const voiceLimit = Duration(minutes: 2);

/// Where a voice-only chat's text field would be: tap to record, then send or
/// cancel. At the limit the recording is sent as it is.
class VoiceComposer extends ConsumerStatefulWidget {
  const VoiceComposer({
    required this.onSend,
    this.note,
    this.enabled = true,
    super.key,
  });

  /// Off when this chat takes no recording right now.
  final bool enabled;

  /// A line under the record button, about this chat.
  final String? note;

  /// Uploads the clip and reports its own failures.
  final Future<void> Function(VoiceClip clip) onSend;

  @override
  ConsumerState<VoiceComposer> createState() => _VoiceComposerState();
}

class _VoiceComposerState extends ConsumerState<VoiceComposer> {
  late final VoiceRecorder _recorder;
  Timer? _timer;
  Duration _length = Duration.zero;
  bool _recording = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Made here, not on first use: dispose can no longer read providers.
    _recorder = ref.read(voiceRecorderProvider)();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    var started = false;
    try {
      started = await _recorder.start();
    } on Object {
      started = false;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _recording = started;
      _length = Duration.zero;
    });
    if (!started) {
      showTopToast(context, context.l10n.voiceMicDenied);
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _length += const Duration(seconds: 1));
      if (_length >= voiceLimit) unawaited(_send());
    });
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    setState(() => _recording = false);
    await _recorder.cancel();
  }

  Future<void> _send() async {
    if (_busy || !_recording) return;
    _timer?.cancel();
    setState(() => _busy = true);
    VoiceClip? clip;
    try {
      clip = await _recorder.stop();
    } on Object {
      clip = null;
    }
    if (!mounted) return;
    setState(() => _recording = false);
    if (clip == null) {
      showTopToast(context, context.l10n.voiceRecordFailed);
    } else {
      await widget.onSend(clip);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: _recording
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.circle, size: 12, color: fox.danger),
                    const SizedBox(width: 8),
                    Text(l10n.voiceRecording, style: AppTypography.body()),
                    const SizedBox(width: 12),
                    Text(
                      '${voiceClock(_length)} / ${voiceClock(voiceLimit)}',
                      style: AppTypography.display(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _busy ? null : _cancel,
                        child: Text(l10n.messageCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: fox.primaryStrong,
                          foregroundColor: fox.onPrimary,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _busy ? null : _send,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(l10n.voiceSend),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.voiceRecord,
                  style: IconButton.styleFrom(
                    backgroundColor: fox.primaryStrong,
                    foregroundColor: fox.onPrimary,
                    disabledBackgroundColor: fox.primarySoft,
                    minimumSize: const Size(64, 64),
                  ),
                  iconSize: 30,
                  onPressed: _busy || !widget.enabled ? null : _start,
                  icon: Icon(
                    _busy ? Icons.hourglass_top_rounded : Icons.mic_rounded,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.voiceTapToRecord,
                  style: AppTypography.body(size: 13),
                ),
                if (widget.note != null)
                  Text(
                    widget.note!,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
    );
  }
}
