import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:record/record.dart';

/// One recording, ready to upload.
class VoiceClip {
  const VoiceClip({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// The microphone. Behind an interface so tests record without one.
abstract class VoiceRecorder {
  /// False when the person did not allow the microphone.
  Future<bool> start();

  /// The recording, or null when nothing was captured.
  Future<VoiceClip?> stop();

  Future<void> cancel();

  Future<void> dispose();

  /// Loudness while recording, 0 to 1, a few times a second. Drawn as the
  /// live waveform and kept as the note's bars.
  Stream<double> get levels;
}

/// A finished recording with its length and bars.
class VoiceRecording {
  const VoiceRecording({
    required this.clip,
    required this.duration,
    required this.waveform,
  });

  final VoiceClip clip;
  final Duration duration;
  final List<double> waveform;
}

/// About [count] bars from the levels heard while recording.
List<double> sampleWaveform(List<double> levels, {int count = 36}) {
  if (levels.isEmpty) return List.filled(count, 0.1);
  return [
    for (var i = 0; i < count; i++)
      levels[(i * levels.length / count).floor()].clamp(0.05, 1.0),
  ];
}

class DeviceVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    // Browsers record Opus in WebM; phones record AAC. The API takes both
    // and keeps every message as one format.
    await _recorder.start(
      const RecordConfig(
        encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc,
        numChannels: 1,
        bitRate: 64000,
      ),
      path: kIsWeb
          ? ''
          : '${Directory.systemTemp.path}/'
              'voice-${DateTime.now().millisecondsSinceEpoch}.m4a',
    );
    return true;
  }

  @override
  Future<VoiceClip?> stop() async {
    final path = await _recorder.stop();
    if (path == null) return null;
    final bytes = await XFile(path).readAsBytes();
    if (!kIsWeb) await _delete(path);
    if (bytes.isEmpty) return null;
    return VoiceClip(bytes: bytes, name: kIsWeb ? 'voice.webm' : 'voice.m4a');
  }

  @override
  Future<void> cancel() => _recorder.cancel();

  // dBFS: speech sits near -45 to -15, so that span fills 0 to 1, and a
  // square root lifts quiet speech. 60 ms keeps the bars close to the voice.
  @override
  Stream<double> get levels => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 60))
      .map((a) => math.sqrt(((a.current + 45) / 30).clamp(0.0, 1.0)));

  @override
  Future<void> dispose() => _recorder.dispose();

  Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // A leftover in the temporary folder is cleared by the phone.
    }
  }
}

/// A new recorder for each chat that asks for one.
final voiceRecorderProvider = Provider<VoiceRecorder Function()>(
  (ref) => DeviceVoiceRecorder.new,
);
