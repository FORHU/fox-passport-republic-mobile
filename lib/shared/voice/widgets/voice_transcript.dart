import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "TRANSCRIPT · "…"" under a voice note. Collapsed shows "Show transcript";
/// a transcript the server has not written yet says so.
class VoiceTranscript extends StatefulWidget {
  const VoiceTranscript({
    required this.note,
    this.collapsed = false,
    this.label = true,
    super.key,
  });

  final VoiceNote note;
  final bool collapsed;

  /// Whether to lead with the "TRANSCRIPT ·" label.
  final bool label;

  @override
  State<VoiceTranscript> createState() => _VoiceTranscriptState();
}

class _VoiceTranscriptState extends State<VoiceTranscript> {
  late bool _open = !widget.collapsed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    if (widget.note.transcriptPending) {
      return Text(
        l10n.voiceTranscriptPending,
        style: AppTypography.caption(color: fox.muted),
      );
    }
    if (!_open) {
      return TextButton(
        onPressed: () => setState(() => _open = true),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 32),
          foregroundColor: fox.muted,
        ),
        child: Text(
          l10n.voiceShowTranscript,
          style: AppTypography.caption(color: fox.muted)
              .copyWith(fontWeight: FontWeight.w700),
        ),
      );
    }
    final quote = l10n.voiceQuoted(widget.note.transcript!);
    return Text.rich(
      TextSpan(
        children: [
          if (widget.label) ...[
            TextSpan(
              text: l10n.voiceTranscript.toUpperCase(),
              style: AppTypography.eyebrow(color: fox.muted),
            ),
            TextSpan(
              text: '  ·  ',
              style: AppTypography.caption(color: fox.muted),
            ),
          ],
          TextSpan(
            text: quote,
            style: AppTypography.bodyText(color: fox.muted),
          ),
        ],
      ),
    );
  }
}
