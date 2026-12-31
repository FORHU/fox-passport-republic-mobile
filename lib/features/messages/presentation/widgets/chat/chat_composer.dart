import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/widgets/voice_recorder_bar.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Photos in one message: the most the API takes as attachments.
const int chatMaxPhotos = 10;

/// "Replying to" or "Editing message" above the field, with the quoted text
/// and a ✕ (HANDOFF `FlowChatCompose`).
class ChatComposerStrip extends StatelessWidget {
  const ChatComposerStrip({
    required this.title,
    required this.text,
    required this.onCancel,
    super.key,
  });

  final String title;
  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: AppRadius.brSm,
        border: Border(left: BorderSide(color: fox.primaryStrong, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EyebrowLabel(title, color: fox.primaryStrong),
                const SizedBox(height: 2),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 13, color: fox.ink),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.messageCancelReply,
            onPressed: onCancel,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Icon(Icons.close_rounded, size: 18, color: fox.muted),
          ),
        ],
      ),
    );
  }
}

/// The photos chosen for the next message: 72 thumbnails with a name and a ✕,
/// then a dashed "+ n of 10" tile while there is room.
class ChatPhotosStrip extends StatelessWidget {
  const ChatPhotosStrip({
    required this.photos,
    required this.onRemove,
    required this.onAdd,
    super.key,
  });

  final List<PickedPhoto> photos;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final room = photos.length < chatMaxPhotos;
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        itemCount: photos.length + (room ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          if (i == photos.length) {
            return Semantics(
              button: true,
              label: l10n.messageAttachPhoto,
              child: GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.brSm,
                    border: Border.all(color: fox.lineStrong),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+ ${l10n.chatPhotosOf(photos.length, chatMaxPhotos)}',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(size: 11, color: fox.muted),
                  ),
                ),
              ),
            );
          }
          return SizedBox(
            width: 72,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.brSm,
                      child: Image.memory(
                        photos[i].bytes,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Semantics(
                        button: true,
                        label: l10n.messageCancel,
                        child: GestureDetector(
                          onTap: () => onRemove(i),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: fox.ink,
                              shape: BoxShape.circle,
                              border: Border.all(color: fox.surface, width: 2),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 12,
                              color: fox.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  photos[i].name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 11, color: fox.muted),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Photo button, the "Type a message" field and the round send button.
/// With [onVoice] (an event chat's Foxers, api#888) it is the voice chat's
/// recorder: the mic sits where Send is until something is typed.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onAttach,
    required this.onChanged,
    this.onVoice,
    this.enabled = true,
    super.key,
  });

  /// False greys it out, as while a message request I sent waits.
  final bool enabled;

  /// Uploads a recording; false keeps it in review, to try again.
  final Future<bool> Function(VoiceRecording recording)? onVoice;

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final pill = OutlineInputBorder(
      borderRadius: AppRadius.brPill,
      borderSide: BorderSide.none,
    );
    final field = Row(
      children: [
        FoxIconButton(
          icon: Icons.add_photo_alternate_outlined,
          tooltip: l10n.messageAttachPhoto,
          onPressed: enabled ? onAttach : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend(),
            cursorColor: fox.primaryStrong,
            style: AppTypography.body(color: fox.ink),
            decoration: InputDecoration(
              hintText: l10n.messageTypeHint,
              hintStyle: AppTypography.body(color: fox.faint),
              filled: true,
              fillColor: fox.ground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: pill,
              enabledBorder: pill,
              focusedBorder: pill,
            ),
          ),
        ),
      ],
    );
    final onVoice = this.onVoice;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: onVoice == null
          ? Row(
              children: [
                Expanded(child: field),
                const SizedBox(width: 8),
                FoxIconButton(
                  icon: sending
                      ? Icons.hourglass_top_rounded
                      : Icons.send_rounded,
                  tooltip: l10n.messageSend,
                  onPressed: sending || !enabled ? null : onSend,
                  variant: FoxIconButtonVariant.filledPrimary,
                ),
              ],
            )
          : ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => VoiceRecorderBar(
                onSend: onVoice,
                voiceEnabled: !sending,
                showTextSend: value.text.trim().isNotEmpty,
                onTextSend: sending ? null : onSend,
                idle: field,
              ),
            ),
    );
  }
}

/// Above a citizen's composer in an event chat: the way to type to the
/// event's Foxers, in a thread only they see, since citizens talk to each
/// other by voice here.
class TextTheFoxersBar extends StatelessWidget {
  const TextTheFoxersBar({required this.onTap, super.key});

  /// Null while the thread is being opened.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Material(
      color: fox.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: fox.line)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          child: Row(
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 18,
                color: fox.primaryText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.eventChatTextFoxers,
                      style: AppTypography.body(
                        color: fox.ink,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.eventChatTextFoxersHint,
                      style: AppTypography.caption(color: fox.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the composer was, while only an event chat's Foxers can send
/// (api#888).
class EventChatMutedBar extends StatelessWidget {
  const EventChatMutedBar({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.voice_over_off_outlined, size: 18, color: fox.muted),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ),
        ],
      ),
    );
  }
}
