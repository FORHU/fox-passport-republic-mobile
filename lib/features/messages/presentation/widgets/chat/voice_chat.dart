import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/voice_recorder_bar.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// The safety line under the header of a private chat between citizens.
class VoiceChatBanner extends StatelessWidget {
  const VoiceChatBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fox.goldSoft,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: fox.goldLine),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_rounded, size: 22, color: fox.socialText),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.voiceChatBanner,
                style: AppTypography.cardTitle(color: fox.socialText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Bianca accepted your request", once, after the first day's pill.
class VoiceAcceptedLine extends StatelessWidget {
  const VoiceAcceptedLine({
    required this.name,
    required this.iAsked,
    super.key,
  });

  final String name;

  /// I sent the hello, so the other citizen is the one who accepted.
  final bool iAsked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        iAsked
            ? l10n.voiceChatAcceptedYours(name)
            : l10n.voiceChatAcceptedMine(name),
        textAlign: TextAlign.center,
        style: AppTypography.body(size: 13, color: context.fox.muted),
      ),
    );
  }
}

/// A voice message in any chat: the note (mine in the primary colour, theirs
/// white), the time under it and, between two people, "Sent", or "Heard" once
/// the other has played my note.
class VoiceChatBubble extends StatelessWidget {
  const VoiceChatBubble({
    required this.message,
    required this.isMine,
    this.unheard = false,
    this.autoplay = false,
    this.onPlayed,
    this.receipts = true,
    this.onLongPress,
    this.showTime = true,
    super.key,
  });

  /// Off in a group's run, whose time sits beside the sender's name.
  final bool showTime;

  /// "Sent" and "Heard" under mine; off in a group, where read means little.
  final bool receipts;

  /// The message menu, for those who may pin or delete it.
  final VoidCallback? onLongPress;

  /// Theirs, and I have not played it: a red dot and grey bars.
  final bool unheard;

  /// Starts the note by itself, after the one before it ended.
  final bool autoplay;

  /// Their note played to its end.
  final VoidCallback? onPlayed;

  /// The bars drawn for a note sent before the API kept them.
  static final _plainBars = List<double>.filled(24, 0.35);

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final note = message.voice!;
    final time = DateFormat.jm(Localizations.localeOf(context).toString())
        .format(message.createdAt.toLocal());
    final heard = receipts && isMine && message.isRead;
    final caption = AppTypography.caption(color: fox.muted);
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: showTime ? 14 : 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.82,
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onLongPress: onLongPress,
                child: VoicePill(
                  key: ValueKey(message.id),
                  bubble: true,
                  showSpeed: true,
                  heard: heard,
                  unheard: unheard,
                  autoplay: autoplay,
                  onPlayed: onPlayed,
                  tone: isMine ? VoicePillTone.mine : VoicePillTone.theirs,
                  note: note.waveform.isEmpty
                      ? VoiceNote(
                          id: note.id,
                          url: note.url,
                          duration: note.duration,
                          waveform: _plainBars,
                        )
                      : note,
                ),
              ),
              if (showTime) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text.rich(
                    TextSpan(
                      style: caption,
                      children: [
                        TextSpan(text: time),
                        if (isMine && receipts) ...[
                          const TextSpan(text: ' · '),
                          TextSpan(
                            text: heard
                                ? context.l10n.voiceHeard
                                : context.l10n.voiceSent,
                            style: heard
                                ? caption.copyWith(
                                    color: fox.ink,
                                    fontWeight: FontWeight.w700,
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The bottom of a voice chat: what this is, and the mic to hold.
class VoiceChatComposer extends StatelessWidget {
  const VoiceChatComposer({
    required this.onSend,
    this.enabled = true,
    this.note,
    this.hasDraft,
    super.key,
  });

  /// A line under the hint, such as when an event's chat closes.
  final String? note;

  /// True while a note is being recorded or waits to be sent.
  final ValueNotifier<bool>? hasDraft;

  /// Uploads the note. False keeps it in review, to try again.
  final Future<bool> Function(VoiceRecording recording) onSend;

  /// Off when this chat takes no recording right now.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      // The surface runs under the system bar, so the chat's ground never
      // shows below the composer.
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          // Tap the mic to record hands-free, or hold it; either way the note
          // waits in review until Send.
          child: VoiceRecorderBar(
            voiceEnabled: enabled,
            onSend: onSend,
            hasDraft: hasDraft,
            idle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.voiceChatTapToTalk,
                  style: AppTypography.cardTitle(color: fox.ink, size: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.voiceChatNoText,
                  style: AppTypography.caption(color: fox.muted, size: 13),
                ),
                if (note != null)
                  Text(
                    note!,
                    style: AppTypography.caption(color: fox.faint),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
