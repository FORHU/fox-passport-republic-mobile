import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_card_sheet.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/data/local_clip.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/widgets/live_dot.dart';
import 'package:flutter_template/shared/voice/widgets/live_waveform.dart';
import 'package:flutter_template/shared/voice/widgets/verified_chips.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/wallet/refresh_wallet.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/route_settled.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

enum _Step { idle, recording, review, sent }

/// Ask someone to talk, as one bottom sheet in steps: say hi (idle), record
/// (up to 30 s, by tap or hold), review (play, Redo, Delete, Send), then Sent.
/// A short balance sends to the top-up page and comes back to review with the
/// recording kept.
class RecordRequestSheet extends ConsumerWidget {
  const RecordRequestSheet({required this.userId, this.postId, super.key});

  final String userId;
  final String? postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final card = ref.watch(voiceCardProvider(userId));
    // The sheet slides in at its full height, empty; its steps are built once
    // it has stopped.
    return RouteSettled(
      placeholder: const SizedBox(height: 500),
      child: card.when(
        loading: () => SizedBox(
          height: 240,
          child: Center(
            child: CircularProgressIndicator(color: fox.primaryStrong),
          ),
        ),
        error: (_, __) => SizedBox(
          height: 200,
          child: Center(
            child: TextButton(
              onPressed: () => ref.invalidate(voiceCardProvider(userId)),
              child: Text(l10n.retry),
            ),
          ),
        ),
        data: (card) => _Sheet(card: card, postId: postId),
      ),
    );
  }
}

class _Sheet extends ConsumerStatefulWidget {
  const _Sheet({required this.card, this.postId});

  final VoiceCard card;
  final String? postId;

  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  static const _cancelDrag = 80.0;
  static const _minLength = Duration(milliseconds: 600);
  static const _stepEvery = Duration(milliseconds: 200);

  /// Every step has the same two boxes, so nothing changes height between
  /// steps: the content above and the controls below.
  static const _bodyHeight = 372.0;
  static const _controlsHeight = 150.0;

  VoiceRecorder? _mic;
  VoiceRecorder get _recorder => _mic ??= ref.read(voiceRecorderProvider)();
  StreamSubscription<double>? _levels;
  Timer? _tick;
  final _heard = <double>[];
  Duration _elapsed = Duration.zero;

  _Step _step = _Step.idle;
  bool _hold = false;
  bool _starting = false;
  bool _fingerDown = false;
  double _dx = 0;
  bool _sending = false;

  VoiceRecording? _hello;
  VoiceNote? _playback;
  int _held = 0;
  Duration _sentLength = Duration.zero;

  bool get _hasDraft => _step == _Step.recording || _step == _Step.review;

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_levels?.cancel());
    unawaited(_mic?.dispose());
    final note = _playback;
    if (note != null) unawaited(deleteLocalNote(note));
    super.dispose();
  }

  Future<void> _start({required bool hold}) async {
    if (_step != _Step.idle || _starting) return;
    // A second tap while the microphone is being asked for opens no second
    // recording.
    _starting = true;
    final bool allowed;
    try {
      allowed = await _recorder.start();
    } finally {
      _starting = false;
    }
    if (!mounted) return;
    if (!allowed) {
      showTopToast(context, context.l10n.voiceMicDenied);
      return;
    }
    _heard.clear();
    _levels = _recorder.levels.listen((l) => setState(() => _heard.add(l)));
    // Counted in steps, not read from the clock, so tests can drive it.
    _tick = Timer.periodic(_stepEvery, (_) {
      setState(() => _elapsed += _stepEvery);
      if (_elapsed >= voiceHelloMax) unawaited(_stop());
    });
    setState(() {
      _elapsed = Duration.zero;
      _dx = 0;
      _hold = hold;
      _step = _Step.recording;
    });
    // Let go while the microphone was still being asked for.
    if (hold && !_fingerDown) unawaited(_stop());
  }

  Future<void> _stop() async {
    final tick = _tick;
    if (_step != _Step.recording || tick == null) return;
    tick.cancel();
    _tick = null;
    await _stopLevels();
    final length = _elapsed > voiceHelloMax ? voiceHelloMax : _elapsed;
    if (length < _minLength) {
      await _recorder.cancel();
      if (mounted) setState(() => _step = _Step.idle);
      return;
    }
    final clip = await _recorder.stop();
    if (!mounted) return;
    if (clip == null) {
      setState(() => _step = _Step.idle);
      showTopToast(context, context.l10n.voiceRecordFailed);
      return;
    }
    final hello = VoiceRecording(
      clip: clip,
      duration: length,
      waveform: sampleWaveform(_heard),
    );
    final note = await localNote(hello);
    if (!mounted) {
      unawaited(deleteLocalNote(note));
      return;
    }
    setState(() {
      _hello = hello;
      _playback = note;
      _dx = 0;
      _step = _Step.review;
    });
  }

  Future<void> _stopLevels() async {
    final levels = _levels;
    _levels = null;
    await levels?.cancel();
  }

  /// Throws the recording or the draft away and goes back to the start.
  Future<void> _discard() async {
    final recording = _step == _Step.recording;
    _tick?.cancel();
    _tick = null;
    await _stopLevels();
    if (recording) await _recorder.cancel();
    final note = _playback;
    _hello = null;
    _playback = null;
    if (mounted) {
      setState(() {
        _dx = 0;
        _elapsed = Duration.zero;
        _step = _Step.idle;
      });
    }
    if (note != null) await deleteLocalNote(note);
  }

  Future<void> _send(int balance) async {
    final hello = _hello;
    final card = widget.card;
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
    result.fold(
      (f) {
        setState(() => _sending = false);
        showTopToast(context, f.message);
      },
      (request) {
        ref
          ..invalidate(voiceShopProvider)
          ..invalidate(outgoingVoiceRequestsProvider);
        refreshWallet(ref);
        setState(() {
          _sending = false;
          _held = request.heldTokens;
          _sentLength = hello.duration;
          _step = _Step.sent;
        });
      },
    );
  }

  /// Closes the sheet; a recording or a draft is only thrown away once asked.
  Future<void> _close() async {
    if (_hasDraft) {
      final l10n = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.voiceDiscardHelloTitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commentsKeep),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commentsDiscard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = widget.card;
    final still = MediaQuery.disableAnimationsOf(context);
    Duration motion(int ms) =>
        still ? Duration.zero : Duration(milliseconds: ms);
    final shop = ref.watch(voiceShopProvider);
    final balance = shop.asData?.value.tokens;
    final short =
        balance == null ? 0 : tokensShort(balance: balance, price: card.price);
    final sent = _step == _Step.sent;

    final content = switch (_step) {
      _Step.idle => _IdleView(card: card),
      _Step.recording => _RecordingView(
          elapsed: _elapsed,
          levels: _heard,
          still: still,
        ),
      _Step.review => _ReviewView(
          card: card,
          playback: _playback,
          balance: balance,
          short: short,
        ),
      _Step.sent => _SentView(card: card, held: _held, length: _sentLength),
    };

    final body = sent
        ? _fade(content, _step, motion, fill: false)
        : SizedBox(
            height: _bodyHeight,
            child: Column(
              children: [
                Expanded(
                  child: ClipRect(
                    child: _fade(content, _step, motion),
                  ),
                ),
                SizedBox(
                  height: _controlsHeight,
                  child: _controls(
                    context,
                    short: short,
                    balance: balance,
                    motion: motion,
                  ),
                ),
              ],
            ),
          );

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          title: sent ? l10n.voiceRequestSent : l10n.voiceAskToTalk(card.name),
          price: sent ? null : card.price,
          onClose: _sending ? null : _close,
        ),
        if (!sent) ...[
          const SizedBox(height: 16),
          _PersonRow(card: card),
        ],
        const SizedBox(height: 8),
        body,
      ],
    );

    return PopScope(
      canPop: !_hasDraft,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      // The sheet itself eases to the Sent height. AnimatedSize with no
      // duration re-lays itself out while laying out, so it is skipped then.
      child: still
          ? column
          : AnimatedSize(
              duration: motion(220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: column,
            ),
    );
  }

  Widget _fade(
    Widget content,
    _Step step,
    Duration Function(int ms) motion, {
    bool fill = true,
  }) =>
      AnimatedSwitcher(
        duration: motion(200),
        reverseDuration: motion(120),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeOut,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          // Filling keeps the box one size while two steps cross-fade.
          fit: fill ? StackFit.expand : StackFit.loose,
          children: [...previous, if (current != null) current],
        ),
        child: KeyedSubtree(key: ValueKey(step), child: content),
      );

  Widget _controls(
    BuildContext context, {
    required int short,
    required int? balance,
    required Duration Function(int ms) motion,
  }) {
    final review = _step == _Step.review;
    return AnimatedSwitcher(
      duration: motion(180),
      reverseDuration: motion(120),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      // Idle and recording share one key: the big button stays one widget, so
      // a hold keeps its gesture when the recording starts.
      child: review
          ? KeyedSubtree(
              key: const ValueKey('review'),
              child: _reviewControls(context, short: short, balance: balance),
            )
          : KeyedSubtree(
              key: const ValueKey('record'),
              child: _recordControls(),
            ),
    );
  }

  Widget _reviewControls(
    BuildContext context, {
    required int short,
    required int? balance,
  }) {
    final l10n = context.l10n;
    final card = widget.card;
    {
      final waiting = _sending || (card.price > 0 && balance == null);
      return Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          children: [
            _RoundAction(
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.voiceDelete,
              onPressed: _sending ? null : () => unawaited(_discard()),
            ),
            const SizedBox(width: 8),
            _RedoButton(
              label: l10n.voiceRedo,
              onPressed: _sending ? null : () => unawaited(_discard()),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FoxButton(
                label:
                    short > 0 ? l10n.voiceTopUpAndSend : l10n.voiceSendRequest,
                icon: Icons.send_rounded,
                expand: true,
                height: 52,
                onPressed:
                    waiting ? null : () => unawaited(_send(balance ?? 0)),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _recordControls() => Align(
        alignment: Alignment.topCenter,
        child: _RecordControls(
          recording: _step == _Step.recording,
          hold: _hold,
          elapsed: _elapsed,
          dx: _dx,
          fingerDown: _fingerDown,
          level: _heard.isEmpty ? 0 : _heard.last,
          onDelete: () => unawaited(_discard()),
          onTap: () {
            if (_step == _Step.idle) {
              unawaited(_start(hold: false));
            } else if (!_hold) {
              unawaited(_stop());
            }
          },
          onHoldStart: () {
            _fingerDown = true;
            unawaited(_start(hold: true));
          },
          onHoldMove: (dx) {
            if (_step != _Step.recording) return;
            setState(() => _dx = dx.clamp(-_cancelDrag, 0.0));
            if (dx <= -_cancelDrag) unawaited(_discard());
          },
          onHoldEnd: () {
            setState(() {
              _fingerDown = false;
              _dx = 0;
            });
            unawaited(_stop());
          },
        ),
      );
}

/// Title, the price pill and Close. Not part of the step change.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.price, this.onClose});

  final String title;

  /// Null hides the pill; 0 is free.
  final int? price;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final price = this.price;
    final still = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            // The title changes once, at Sent: a quick fade, not a cut.
            child: AnimatedSwitcher(
              duration:
                  still ? Duration.zero : const Duration(milliseconds: 150),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [...previous, if (current != null) current],
              ),
              child: Text(
                title,
                key: ValueKey(title),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sheetTitle(color: fox.ink, size: 20),
              ),
            ),
          ),
        ),
        if (price != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: price == 0 ? fox.successSoft : fox.goldSoft,
              borderRadius: AppRadius.brPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (price > 0) ...[
                  Icon(Icons.toll_rounded, size: 16, color: fox.gold),
                  const SizedBox(width: 4),
                ],
                Text(
                  price == 0 ? l10n.voiceFreeForNow : l10n.voiceTokens(price),
                  style: AppTypography.cardTitle(
                    color: price == 0 ? fox.successText : fox.ink,
                    size: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(width: 8),
        FoxIconButton(
          icon: Icons.close_rounded,
          tooltip: l10n.voiceCloseSheet,
          size: 48,
          onPressed: onClose,
        ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.card});

  final VoiceCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final event = card.sharedEvent;
    return Row(
      children: [
        FoxAvatar(name: card.name, imageUrl: card.imageUrl),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    card.name,
                    style: AppTypography.cardTitle(color: fox.ink, size: 16),
                  ),
                  if (card.verified)
                    const VerifiedChips(verified: true, roles: []),
                ],
              ),
              if (event != null)
                Text(
                  l10n.voiceAlsoGoing(event.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyText(color: fox.muted, size: 13),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.card});

  final VoiceCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final hints = [
      l10n.voiceHintWhere,
      if (card.sharedEvent != null) l10n.voiceHintEvent,
      l10n.voiceHintWhy,
    ];
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            l10n.voiceSheetHeadline,
            style: AppTypography.sheetTitle(color: fox.ink, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.voiceSheetIntro(card.name),
            style: AppTypography.bodyText(color: fox.muted, size: 15),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final h in hints) _Hint(label: h)],
          ),
        ],
      ),
    );
  }
}

/// A prompt for what to say. It is a hint, not a control.
class _Hint extends StatelessWidget {
  const _Hint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: fox.primarySoftBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lightbulb_rounded, size: 16, color: fox.gold),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: AppTypography.cardTitle(color: fox.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingView extends StatelessWidget {
  const _RecordingView({
    required this.elapsed,
    required this.levels,
    required this.still,
  });

  final Duration elapsed;
  final List<double> levels;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final clock = voicePillClock(elapsed);
    return Semantics(
      liveRegion: true,
      label: l10n.voiceRecordingAt(clock),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LiveDot(still: still),
                const SizedBox(width: 10),
                Text(
                  clock,
                  style: AppTypography.bigNumber(color: fox.ink, size: 44)
                      .copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '/ ${voicePillClock(voiceHelloMax)}',
                  style: AppTypography.bodyText(color: fox.muted, size: 15)
                      .copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LiveWaveform(
            levels: levels,
            color: fox.primaryStrong,
            bars: 40,
            height: 56,
          ),
        ],
      ),
    );
  }
}

class _ReviewView extends StatelessWidget {
  const _ReviewView({
    required this.card,
    required this.playback,
    required this.balance,
    required this.short,
  });

  final VoiceCard card;
  final VoiceNote? playback;
  final int? balance;
  final int short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final playback = this.playback;
    final free = card.price == 0;
    final balance = this.balance;
    final body = AppTypography.bodyText(color: fox.muted);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 28),
          if (playback != null)
            VoicePill(
              note: playback,
              tone: VoicePillTone.theirs,
              expand: true,
            ),
          const SizedBox(height: 14),
          Text(
            free
                ? l10n.voiceReviewNote(card.name)
                : l10n.voiceRequestRules(card.name, card.price),
            style: body,
          ),
          if (!free && balance != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(l10n.voiceYourBalance, style: body)),
                Text(
                  short > 0
                      ? l10n.voiceBalanceShort(balance, short)
                      : l10n.voiceTokens(balance),
                  style: AppTypography.cardTitle(
                    color: short > 0 ? fox.primaryText : fox.ink,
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

/// Step 4: the request is in.
class _SentView extends ConsumerWidget {
  const _SentView({
    required this.card,
    required this.held,
    required this.length,
  });

  final VoiceCard card;
  final int held;
  final Duration length;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(authControllerProvider.select((s) => s.user));
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1 : 0.9, end: 1),
            duration: still ? Duration.zero : const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: SizedBox(
              width: 100,
              height: 56,
              child: Stack(
                children: [
                  FoxAvatar(name: me?.name, imageUrl: me?.imageUrl, size: 56),
                  Positioned(
                    left: 44,
                    child: FoxAvatar(
                      name: card.name,
                      imageUrl: card.imageUrl,
                      size: 56,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.voiceRequestSentBody(card.name, voicePillClock(length)),
          textAlign: TextAlign.center,
          style: AppTypography.bodyText(color: fox.muted, size: 15),
        ),
        const SizedBox(height: 16),
        if (held > 0) ...[
          _Fact(
            icon: Icons.toll_rounded,
            title: l10n.voiceTokensOnHold(held),
            body: l10n.voiceOnHoldBody,
          ),
          const SizedBox(height: 12),
        ],
        _Fact(
          icon: Icons.shield_rounded,
          title: l10n.voiceOnly,
          body: l10n.voiceOnlyBody,
        ),
        const SizedBox(height: 20),
        FoxButton(
          label: l10n.voiceSeeInMessages,
          expand: true,
          height: 52,
          onPressed: () => context.go(RouteNames.messages),
        ),
        const SizedBox(height: 8),
        FoxButton(
          label: l10n.voiceDone,
          variant: FoxButtonVariant.secondary,
          expand: true,
          height: 52,
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: fox.ground,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: fox.ink, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.cardTitle(color: fox.ink, size: 15),
              ),
              Text(
                body,
                style: AppTypography.bodyText(color: fox.muted, size: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The bottom row of idle and recording. The big button stays one widget
/// across both, so a hold keeps its gesture when the recording starts.
class _RecordControls extends StatefulWidget {
  const _RecordControls({
    required this.recording,
    required this.hold,
    required this.elapsed,
    required this.dx,
    required this.fingerDown,
    required this.level,
    required this.onDelete,
    required this.onTap,
    required this.onHoldStart,
    required this.onHoldMove,
    required this.onHoldEnd,
  });

  final bool recording;
  final bool hold;
  final Duration elapsed;
  final double dx;
  final bool fingerDown;
  final double level;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  final VoidCallback onHoldStart;
  final ValueChanged<double> onHoldMove;
  final VoidCallback onHoldEnd;

  @override
  State<_RecordControls> createState() => _RecordControlsState();
}

class _RecordControlsState extends State<_RecordControls> {
  static const _size = 96.0;
  static const _iconCurve = Cubic(0.2, 0, 0, 1);
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final still = MediaQuery.disableAnimationsOf(context);
    Duration motion(int ms) =>
        still ? Duration.zero : Duration(milliseconds: ms);
    final recording = widget.recording;
    final holding = recording && widget.hold;
    final progress =
        (widget.elapsed.inMilliseconds / voiceHelloMax.inMilliseconds)
            .clamp(0.0, 1.0);
    // While held, the button swells with the voice.
    final pulse = holding ? (still ? 6.0 : widget.level * 10) : 0.0;
    final holdable = !recording || holding;

    final button = Semantics(
      button: true,
      label: recording ? l10n.voiceStopRecording : l10n.voiceStartRecording,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onLongPressStart: holdable
            ? (_) {
                setState(() => _pressed = false);
                widget.onHoldStart();
              }
            : null,
        onLongPressMoveUpdate:
            holdable ? (d) => widget.onHoldMove(d.offsetFromOrigin.dx) : null,
        onLongPressEnd: holdable ? (_) => widget.onHoldEnd() : null,
        child: AnimatedContainer(
          // Follows the finger at once, eases back once let go.
          duration: widget.fingerDown ? Duration.zero : motion(200),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(widget.dx, 0, 0),
          child: AnimatedScale(
            scale: _pressed ? 0.96 : 1,
            duration: motion(150),
            curve: Curves.easeOut,
            child: SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: recording ? progress : 0),
                    duration: motion(200),
                    builder: (context, value, _) => CustomPaint(
                      size: const Size.square(_size),
                      painter: _RingPainter(
                        track: fox.primarySoftBorder,
                        arc: fox.primaryStrong,
                        progress: recording ? value : null,
                        halo: fox.primarySoft,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: motion(120),
                    width: 76 + pulse,
                    height: 76 + pulse,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fox.primaryStrong,
                    ),
                    child: AnimatedSwitcher(
                      duration: motion(300),
                      switchInCurve: _iconCurve,
                      switchOutCurve: _iconCurve,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.25, end: 1)
                              .animate(animation),
                          child: child,
                        ),
                      ),
                      child: Icon(
                        recording && !holding
                            ? Icons.stop_rounded
                            : Icons.mic_rounded,
                        key: ValueKey(recording && !holding),
                        color: fox.onPrimary,
                        size: 36,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Held, the finger is on the button; there is nothing to tap.
              SizedBox(
                width: 56,
                child: recording && !holding
                    ? _RoundAction(
                        icon: Icons.delete_outline_rounded,
                        tooltip: l10n.voiceDelete,
                        onPressed: widget.onDelete,
                      )
                    : null,
              ),
              button,
              SizedBox(
                width: 56,
                child: recording && !holding
                    ? _RoundAction(
                        icon: Icons.send_rounded,
                        tooltip: l10n.voiceSendRequest,
                        onPressed: null,
                      )
                    : null,
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: motion(150),
            child: recording
                ? holding
                    ? Padding(
                        key: const ValueKey('slide'),
                        padding: const EdgeInsets.only(top: 4),
                        child: Opacity(
                          opacity: (1 - widget.dx.abs() / 80).clamp(0.0, 1.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chevron_left_rounded,
                                size: 16,
                                color: fox.muted,
                              ),
                              Text(
                                l10n.voiceSlideToCancel,
                                style: AppTypography.caption(color: fox.muted),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox(key: ValueKey('none'), height: 4)
                : Column(
                    key: const ValueKey('caption'),
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        l10n.voiceTapToRecord,
                        style:
                            AppTypography.cardTitle(color: fox.ink, size: 16),
                      ),
                      Text(
                        l10n.voiceOrHold,
                        style:
                            AppTypography.bodyText(color: fox.muted, size: 13),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// The button's halo and, while recording, the arc that fills as the 30
/// seconds run out.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.track,
    required this.arc,
    required this.progress,
    required this.halo,
  });

  final Color track;
  final Color arc;
  final double? progress;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const stroke = 6.0;
    final progress = this.progress;
    if (progress == null) {
      canvas.drawCircle(center, size.width / 2, Paint()..color = halo);
      return;
    }
    final rect = Rect.fromCircle(
      center: center,
      radius: size.width / 2 - stroke / 2,
    );
    canvas
      ..drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track,
      )
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = arc,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.arc != arc ||
      old.halo != halo;
}

/// A 52 round button: Delete, and the disabled Send while recording.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final on = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: on,
        label: tooltip,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? fox.surface : fox.ground,
              border: Border.all(color: fox.line),
            ),
            child: Icon(
              icon,
              size: 22,
              color: on ? fox.primaryStrong : fox.faint,
            ),
          ),
        ),
      ),
    );
  }
}

class _RedoButton extends StatelessWidget {
  const _RedoButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.brPill,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brPill,
            color: fox.surface,
            border: Border.all(color: fox.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mic_rounded, size: 18, color: fox.primaryStrong),
              const SizedBox(width: 6),
              Text(label, style: AppTypography.button(color: fox.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
