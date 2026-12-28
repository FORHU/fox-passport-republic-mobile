import 'package:equatable/equatable.dart';

/// One recorded voice note: where to play it, how long it runs and the bars
/// to draw. The server sends the bars (about 30-40 values, 0 to 1); the app
/// never decodes audio to draw them.
class VoiceNote extends Equatable {
  const VoiceNote({
    required this.id,
    required this.url,
    required this.duration,
    required this.waveform,
    this.transcript,
  });

  final String id;
  final String url;
  final Duration duration;
  final List<double> waveform;

  /// Null while the server is still writing it.
  final String? transcript;

  bool get transcriptPending => transcript == null || transcript!.isEmpty;

  @override
  List<Object?> get props => [id, url, duration, waveform, transcript];
}

/// The longest note in a chat or a comment, and in a hello. Kept short to keep
/// what is stored and played back small; the API refuses longer ones.
const voiceNoteMax = Duration(seconds: 30);
const voiceHelloMax = Duration(seconds: 30);

/// A note as the API sends it: `{url, durationMs, waveform: [..], transcript}`.
/// Null when [json] is not a note.
VoiceNote? voiceNoteFromJson(Object? json, {required String id}) {
  if (json is! Map || json['url'] is! String) return null;
  final transcript = json['transcript'];
  return VoiceNote(
    id: '${json['id'] ?? id}',
    url: json['url'] as String,
    duration:
        Duration(milliseconds: (json['durationMs'] as num?)?.toInt() ?? 0),
    waveform: [
      for (final v in json['waveform'] as List? ?? const [])
        if (v is num) v.toDouble().clamp(0.0, 1.0),
    ],
    transcript: transcript is String && transcript.trim().isNotEmpty
        ? transcript.trim()
        : null,
  );
}

/// The note as JSON, the same shape [voiceNoteFromJson] reads.
Map<String, dynamic> voiceNoteToJson(VoiceNote n) => {
      'id': n.id,
      'url': n.url,
      'durationMs': n.duration.inMilliseconds,
      'waveform': n.waveform,
      'transcript': n.transcript,
    };
