import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';

/// A just-recorded clip as a playable note, before it is sent: a data URL in
/// a browser, a file in the temporary folder on a phone (the phone players
/// do not read data URLs).
Future<VoiceNote> localNote(VoiceRecording r) async {
  final id = 'local-${DateTime.now().microsecondsSinceEpoch}';
  String url;
  if (kIsWeb) {
    url = Uri.dataFromBytes(
      r.clip.bytes,
      mimeType: r.clip.name.endsWith('.webm') ? 'audio/webm' : 'audio/mp4',
    ).toString();
  } else {
    final file = File('${Directory.systemTemp.path}/$id-${r.clip.name}');
    await file.writeAsBytes(r.clip.bytes);
    url = 'file:${file.path}';
  }
  return VoiceNote(
    id: id,
    url: url,
    duration: r.duration,
    waveform: r.waveform,
  );
}

/// Removes the temporary file behind a [localNote], once it is sent or
/// thrown away. A data URL has nothing to remove.
Future<void> deleteLocalNote(VoiceNote note) async {
  if (kIsWeb || !note.url.startsWith('file:')) return;
  try {
    await File(note.url.substring(5)).delete();
  } on FileSystemException {
    // A leftover in the temporary folder is cleared by the phone.
  }
}
