import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/widgets/hold_to_record.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/voice_transcript.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final privateVoiceChatProvider = FutureProvider.autoDispose
    .family<PrivateVoiceChat, String>((ref, id) async {
  final result = await ref.watch(voiceRequestRepositoryProvider).chat(id);
  return result.fold((f) => throw Exception(f.message), (c) => c);
});

/// A private voice chat (`6 · Private voice chat, no text`): voice notes
/// only, for the window an accepted request opened. There is no text field;
/// when the window ends, recording stops and only Extend is offered.
class PrivateVoiceChatPage extends ConsumerStatefulWidget {
  const PrivateVoiceChatPage({required this.conversationId, super.key});

  final String conversationId;

  @override
  ConsumerState<PrivateVoiceChatPage> createState() =>
      _PrivateVoiceChatPageState();
}

class _PrivateVoiceChatPageState extends ConsumerState<PrivateVoiceChatPage> {
  bool _busy = false;

  /// Redraws "23 h left" and closes the window on time.
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _reload() =>
      ref.invalidate(privateVoiceChatProvider(widget.conversationId));

  Future<void> _send(VoiceRecording note) async {
    setState(() => _busy = true);
    final r = await ref
        .read(voiceRequestRepositoryProvider)
        .sendNote(widget.conversationId, note);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((f) => showTopToast(context, f.message), (_) => _reload());
  }

  Future<void> _extend() async {
    final l10n = context.l10n;
    final price = ref.read(voicePricesProvider).extend;
    final balance = (await ref.read(voiceShopProvider.future)).tokens;
    if (!mounted) return;
    final short = tokensShort(balance: balance, price: price);
    if (short > 0) {
      final bought = await context.push<bool>(RouteNames.voiceTopUp(short));
      if (bought != true || !mounted) return;
    }
    setState(() => _busy = true);
    final r = await ref
        .read(voiceRequestRepositoryProvider)
        .extend(widget.conversationId);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((f) => showTopToast(context, f.message), (_) {
      ref.invalidate(voiceShopProvider);
      showTopToast(context, l10n.voiceExtended);
      _reload();
    });
  }

  Future<void> _menu(VoiceCard other) async {
    final l10n = context.l10n;
    final picked = await showFoxSheet<String>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.notifications_off_outlined),
            title: Text(l10n.voiceMute),
            onTap: () => Navigator.pop(ctx, 'mute'),
          ),
          ListTile(
            leading: const Icon(Icons.block_rounded),
            title: Text(l10n.voiceBlockName(other.name)),
            onTap: () => Navigator.pop(ctx, 'block'),
          ),
          ListTile(
            leading: Icon(Icons.flag_outlined, color: context.fox.danger),
            title: Text(
              l10n.voiceReportName(other.name),
              style: TextStyle(color: context.fox.danger),
            ),
            onTap: () => Navigator.pop(ctx, 'report'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (picked) {
      case 'mute':
        try {
          await ref
              .read(messagesRepositoryProvider)
              .setMuted(widget.conversationId, muted: true);
          if (mounted) showTopToast(context, l10n.voiceMuted);
        } on Object {
          if (mounted) showTopToast(context, l10n.voiceActionFailed);
        }
      case 'block':
        final blocked = await confirmBlock(
          context,
          ref,
          userId: other.userId,
          name: other.name,
        );
        if (blocked && mounted) context.pop();
      case 'report':
        await fileReport(
          context,
          ref,
          target: ReportTarget.user,
          id: other.userId,
          title: l10n.voiceReportName(other.name),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final chat = ref.watch(privateVoiceChatProvider(widget.conversationId));
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        child: chat.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: fox.primaryStrong),
          ),
          error: (_, __) => Center(
            child: TextButton(onPressed: _reload, child: Text(l10n.retry)),
          ),
          data: (chat) {
            final now = DateTime.now();
            final left = chat.request.windowLeft(now);
            final open = left > Duration.zero;
            return Column(
              children: [
                _Header(
                  chat: chat,
                  left: left,
                  onMenu: () => _menu(chat.other),
                ),
                Expanded(
                  child: _Notes(
                    chat: chat,
                    onHeard: (id) => unawaited(
                      ref
                          .read(voiceRequestRepositoryProvider)
                          .heard(widget.conversationId, id),
                    ),
                  ),
                ),
                _Bottom(
                  open: open,
                  busy: _busy,
                  extendPrice: ref.watch(voicePricesProvider).extend,
                  onRecorded: _send,
                  onExtend: _extend,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "23 h left", or minutes in the last hour.
String windowLeftLabel(BuildContext context, Duration left) {
  final l10n = context.l10n;
  if (left <= Duration.zero) return l10n.voiceWindowClosed;
  if (left.inHours >= 1) return l10n.voiceHoursLeft(left.inHours);
  return l10n.voiceMinutesLeft(left.inMinutes.clamp(1, 59));
}

class _Header extends StatelessWidget {
  const _Header({required this.chat, required this.left, required this.onMenu});

  final PrivateVoiceChat chat;
  final Duration left;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final other = chat.other;
    return Container(
      color: fox.surface,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.pop(),
            icon: Icon(Icons.chevron_left_rounded, color: fox.ink, size: 30),
          ),
          FoxAvatar(name: other.name, imageUrl: other.imageUrl, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  other.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink, size: 17),
                ),
                Text(
                  l10n.voicePrivateLeft(windowLeftLabel(context, left)),
                  style: AppTypography.body(color: fox.primaryText),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.republicMore,
            onPressed: onMenu,
            icon: Icon(Icons.more_horiz_rounded, color: fox.ink),
          ),
        ],
      ),
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.chat, required this.onHeard});

  final PrivateVoiceChat chat;
  final ValueChanged<String> onHeard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(locale);
    final until = chat.request.opensUntil?.toLocal();
    final lastMine = chat.notes.lastIndexWhere((n) => n.mine);
    final charged = chat.request.chargedTokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: fox.goldSoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: fox.goldLine),
          ),
          child: Row(
            children: [
              Icon(Icons.shield_rounded, color: fox.socialText, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.voiceSafetyBanner,
                  style: AppTypography.cardTitle(color: fox.socialText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: StatusChip(label: l10n.voiceToday, colors: fox.statusDraft),
        ),
        const SizedBox(height: 8),
        if (until != null)
          Text(
            // They sent the request and I accepted, or the other way round.
            (chat.request.fromId == chat.other.userId
                ? l10n.voiceYouAcceptedLine
                : l10n.voiceAcceptedLine)(
              chat.other.name,
              charged,
              [
                time.format(until),
                switch (_daysFromToday(until.toLocal())) {
                  0 => null,
                  1 => l10n.voiceTomorrow,
                  // After an Extend it can be days away: name the day.
                  _ => DateFormat.MMMEd(locale).format(until.toLocal()),
                },
              ].nonNulls.join(' '),
            ),
            textAlign: TextAlign.center,
            style: AppTypography.bodyText(color: fox.muted),
          ),
        for (var i = 0; i < chat.notes.length; i++)
          _Bubble(
            note: chat.notes[i],
            time: time.format(chat.notes[i].sentAt),
            showHeard: i == lastMine && chat.notes[i].heard,
            onPlayed: chat.notes[i].mine
                ? null
                : () => onHeard(chat.notes[i].note.id),
          ),
      ],
    );
  }

  static int _daysFromToday(DateTime t) {
    final now = DateTime.now();
    // Rounded: a day across a clock change is 23 or 25 hours.
    final hours = DateTime(t.year, t.month, t.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inHours;
    return (hours / 24).round();
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.note,
    required this.time,
    required this.showHeard,
    this.onPlayed,
  });

  final VoiceChatNote note;
  final String time;
  final bool showHeard;
  final VoidCallback? onPlayed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final mine = note.mine;
    final small = AppTypography.body(size: 13, color: fox.muted);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            crossAxisAlignment:
                mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              VoicePill(
                note: note.note,
                tone: mine ? VoicePillTone.mine : VoicePillTone.theirs,
                onPlayed: onPlayed,
              ),
              const SizedBox(height: 6),
              // "Transcript not ready yet" until the server sends one.
              VoiceTranscript(note: note.note, label: false),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: time),
                    if (showHeard)
                      TextSpan(
                        text: ' · ${l10n.voiceHeard}',
                        style:
                            AppTypography.cardTitle(color: fox.ink, size: 13),
                      ),
                  ],
                ),
                style: small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bottom extends StatelessWidget {
  const _Bottom({
    required this.open,
    required this.busy,
    required this.extendPrice,
    required this.onRecorded,
    required this.onExtend,
  });

  final bool open;
  final bool busy;
  final int extendPrice;
  final ValueChanged<VoiceRecording> onRecorded;
  final VoidCallback onExtend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final extend = OutlinedButton(
      onPressed: busy ? null : onExtend,
      style: OutlinedButton.styleFrom(
        foregroundColor: fox.ink,
        side: BorderSide(color: fox.line),
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 44),
      ),
      child: Text(
        l10n.voiceExtend(extendPrice),
        style: AppTypography.cardTitle(color: fox.ink),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: open
          ? HoldToRecord(
              enabled: !busy,
              size: 72,
              onRecorded: onRecorded,
              idle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.voiceHoldToTalk,
                    style: AppTypography.cardTitle(color: fox.ink, size: 16),
                  ),
                  Text(
                    l10n.voiceNoTextHere,
                    style: AppTypography.bodyText(color: fox.muted),
                  ),
                ],
              ),
              trailing: extend,
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.voiceWindowEnded,
                    style: AppTypography.bodyText(color: fox.muted),
                  ),
                ),
                const SizedBox(width: 12),
                extend,
              ],
            ),
    );
  }
}
