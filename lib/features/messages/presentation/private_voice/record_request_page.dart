import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_card_sheet.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/data/local_clip.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/waveform_bars.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// What the Request sent screen needs.
typedef RequestSent = ({VoiceCard card, Duration hello, int held});

/// Record a hello (`2 · Record a hello, 50 Tokens`): up to 30 s, delete and
/// play back, the rules, the balance, then send, or top up first when the
/// balance is short (`3 · Not enough Tokens`).
class RecordRequestPage extends ConsumerStatefulWidget {
  const RecordRequestPage({required this.userId, this.postId, super.key});

  final String userId;
  final String? postId;

  @override
  ConsumerState<RecordRequestPage> createState() => _RecordRequestPageState();
}

class _RecordRequestPageState extends ConsumerState<RecordRequestPage> {
  VoiceRecorder? _mic;
  StreamSubscription<double>? _levels;
  Timer? _tick;
  final _heard = <double>[];
  DateTime _startedAt = DateTime.now();
  Duration _elapsed = Duration.zero;
  bool _recording = false;
  bool _sending = false;

  VoiceRecording? _hello;
  VoiceNote? _playback;

  VoiceRecorder get _recorder => _mic ??= ref.read(voiceRecorderProvider)();

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_levels?.cancel());
    unawaited(_mic?.dispose());
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_recording) return _stop();
    final l10n = context.l10n;
    if (!await _recorder.start()) {
      if (mounted) showTopToast(context, l10n.voiceMicDenied);
      return;
    }
    _heard.clear();
    _levels = _recorder.levels.listen((l) => setState(() => _heard.add(l)));
    _startedAt = DateTime.now();
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => _elapsed = DateTime.now().difference(_startedAt));
      if (_elapsed >= voiceHelloMax) unawaited(_stop());
    });
    setState(() {
      _recording = true;
      _hello = null;
      _playback = null;
      _elapsed = Duration.zero;
    });
  }

  Future<void> _stop() async {
    if (!_recording) return;
    _tick?.cancel();
    await _levels?.cancel();
    final length = _elapsed > voiceHelloMax ? voiceHelloMax : _elapsed;
    setState(() => _recording = false);
    final clip = await _recorder.stop();
    if (clip == null || !mounted) return;
    final hello = VoiceRecording(
      clip: clip,
      duration: length,
      waveform: sampleWaveform(_heard),
    );
    final note = await localNote(hello);
    if (mounted) {
      setState(() {
        _hello = hello;
        _playback = note;
      });
    }
  }

  Future<void> _delete() async {
    if (_recording) {
      _tick?.cancel();
      await _levels?.cancel();
      await _recorder.cancel();
    }
    setState(() {
      _recording = false;
      _hello = null;
      _playback = null;
      _elapsed = Duration.zero;
    });
  }

  Future<void> _send(VoiceCard card, int balance) async {
    final hello = _hello;
    if (hello == null || _sending) return;
    final l10n = context.l10n;
    final short = tokensShort(balance: balance, price: card.price);
    if (short > 0) {
      final bought = await context.push<bool>(RouteNames.voiceTopUp(short));
      if (bought != true || !mounted) return;
      ref.invalidate(voiceShopProvider);
      final now = await ref.read(voiceShopProvider.future);
      if (!mounted) return;
      if (tokensShort(balance: now.tokens, price: card.price) > 0) {
        showTopToast(context, l10n.voiceStillShort);
        return;
      }
    }
    setState(() => _sending = true);
    final repo = ref.read(voiceRequestRepositoryProvider);
    // The server holds the line too; this saves a wasted recording.
    final sent = await repo.sentToday();
    if (!mounted) return;
    if (!sent.fold((_) => true, (t) => underDailyLimit(t, DateTime.now()))) {
      setState(() => _sending = false);
      showTopToast(context, l10n.voiceDailyLimit(voiceRequestsPerDay));
      return;
    }
    final result = await repo.send(
      toId: card.userId,
      hello: hello,
      contextPostId: widget.postId,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    result.fold(
      (f) => showTopToast(context, f.message),
      (request) {
        ref.invalidate(voiceShopProvider);
        context.pushReplacement(
          RouteNames.voiceRequestSent,
          extra: (
            card: card,
            hello: hello.duration,
            held: request.heldTokens,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final card = ref.watch(voiceCardProvider(widget.userId));
    final shop = ref.watch(voiceShopProvider);
    return Scaffold(
      backgroundColor: fox.surface,
      body: SafeArea(
        child: card.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: fox.primaryStrong),
          ),
          error: (_, __) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(voiceCardProvider(widget.userId)),
              child: Text(l10n.retry),
            ),
          ),
          data: (card) {
            final balance = shop.asData?.value.tokens;
            final short = balance == null
                ? 0
                : tokensShort(balance: balance, price: card.price);
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      Row(
                        children: [
                          FoxIconButton(
                            icon: Icons.chevron_left_rounded,
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            onPressed: () => context.pop(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.voiceAskToTalk(card.name),
                              style: AppTypography.screenTitle(color: fox.ink),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.voiceRecordHelloIntro,
                        style: AppTypography.bodyText(color: fox.muted),
                      ),
                      const SizedBox(height: 16),
                      _Recorder(
                        recording: _recording,
                        elapsed: _recording
                            ? _elapsed
                            : _hello?.duration ?? Duration.zero,
                        levels:
                            _recording ? _heard : _hello?.waveform ?? const [],
                        playback: _playback,
                        onMic: _toggle,
                        onDelete: _recording || _hello != null ? _delete : null,
                      ),
                      const SizedBox(height: 16),
                      _Rules(card: card, balance: balance, short: short),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FoxButton(
                    label: short > 0
                        ? l10n.voiceTopUpAndSend
                        : l10n.voiceSendRequest,
                    expand: true,
                    height: 56,
                    onPressed: _hello == null ||
                            _sending ||
                            (card.price > 0 && balance == null)
                        ? null
                        : () => _send(card, balance ?? 0),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Recorder extends StatelessWidget {
  const _Recorder({
    required this.recording,
    required this.elapsed,
    required this.levels,
    required this.onMic,
    this.playback,
    this.onDelete,
  });

  final bool recording;
  final Duration elapsed;
  final List<double> levels;
  final VoiceNote? playback;
  final VoidCallback onMic;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final playback = this.playback;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: fox.primarySoftBorder),
      ),
      child: Column(
        children: [
          Semantics(
            liveRegion: recording,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (recording) ...[
                  Icon(Icons.circle, size: 12, color: fox.primaryStrong),
                  const SizedBox(width: 8),
                ],
                Text(
                  l10n.voiceHelloClock(
                    voicePillClock(elapsed),
                    voicePillClock(voiceHelloMax),
                  ),
                  style: AppTypography.sectionTitle(color: fox.primaryText)
                      .copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (playback != null && !recording)
            VoicePill(note: playback, tone: VoicePillTone.theirs)
          else
            WaveformBars(
              levels: levels.length > 36
                  ? levels.sublist(levels.length - 36)
                  : levels,
              progress: 1,
              played: fox.primaryStrong,
              idle: fox.lineStrong,
              height: 40,
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FoxIconButton(
                icon: Icons.delete_outline_rounded,
                tooltip: l10n.voiceDelete,
                onPressed: onDelete,
              ),
              const SizedBox(width: 20),
              Semantics(
                button: true,
                label: recording
                    ? l10n.voiceStopRecording
                    : l10n.voiceStartRecording,
                child: InkWell(
                  onTap: onMic,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fox.primaryStrong,
                      border: Border.all(
                        color: fox.primarySoftBorder,
                        width: 8,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    ),
                    child: Icon(
                      recording ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 38,
                      color: fox.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 64),
            ],
          ),
        ],
      ),
    );
  }
}

class _Rules extends StatelessWidget {
  const _Rules({
    required this.card,
    required this.balance,
    required this.short,
  });

  final VoiceCard card;
  final int? balance;
  final int short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final balance = this.balance;
    final free = card.price == 0;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.voicePrivateChat,
                  style: AppTypography.cardTitle(color: fox.ink, size: 16),
                ),
              ),
              if (!free) ...[
                Icon(Icons.toll_rounded, size: 20, color: fox.gold),
                const SizedBox(width: 6),
                Text(
                  l10n.voiceTokens(card.price),
                  style: AppTypography.cardTitle(color: fox.ink, size: 16),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            free
                ? l10n.voiceRequestRulesFree(card.name)
                : l10n.voiceRequestRules(card.name, card.price),
            style: AppTypography.bodyText(color: fox.muted),
          ),
          if (!free) ...[
            Divider(height: 24, color: fox.line),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.voiceYourBalance,
                    style: AppTypography.bodyText(color: fox.muted),
                  ),
                ),
                if (balance != null)
                  Text(
                    short > 0
                        ? l10n.voiceBalanceShort(balance, short)
                        : l10n.voiceTokens(balance),
                    style: AppTypography.cardTitle(
                      color: short > 0 ? fox.primaryText : fox.ink,
                      size: 15,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
