import 'dart:io';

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
