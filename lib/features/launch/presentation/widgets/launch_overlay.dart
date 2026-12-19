import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/launch/domain/launch_timeline.dart';
import 'package:flutter_template/features/launch/presentation/widgets/launch_painter.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/launch/launch_providers.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The launch animation (mobile#684), over the app's first screen.
///
/// The fox draws itself on the moving Nightfall while the saved session is
/// checked; a slow check slows the drawing down and, after 2.5 s, says so
/// in a pill near the bottom. Once
/// ready, the fox fills, the keyhole opens and the view zooms into it onto
/// [child]: whatever the router opened (Welcome, Log in or Home). With no
/// answer after 10 s, or no connection, it offers Try again.
///
/// It plays once per cold start: it lives above the router, so signing in
/// or out, or coming back from the background, never shows it again.
class LaunchOverlay extends ConsumerStatefulWidget {
  const LaunchOverlay({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LaunchOverlay> createState() => _LaunchOverlayState();
}

class _LaunchOverlayState extends ConsumerState<LaunchOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  late LaunchClock _clock;
  bool? _reduceMotion;

  /// Read once: the animation is either part of this launch or not.
  late final bool _on = ref.read(launchAnimationEnabledProvider);

  /// Whether Nightfall moves behind the fox (still under reduce motion).
  late final bool _nightfallMoves = ref.read(nightfallMotionProvider);

  /// Seconds since the current attempt started.
  double _t = 0;
  Duration _attemptStart = Duration.zero;
  Duration _elapsed = Duration.zero;

  /// Ignores an answer from an attempt that Try again replaced.
  int _attempt = 0;

  /// When "Can't reach FoxPassport" appeared, if it has.
  double? _errorAt;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (!_on) return;
    _clock = LaunchClock();
    _startAttempt(
      ref.read(authControllerProvider.notifier).startupCheck,
      Duration.zero,
    );
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_on) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion == null) {
      _reduceMotion = reduce;
      _clock = LaunchClock(reduceMotion: reduce);
    }
  }

  @override
  void dispose() {
    if (_on) _ticker.dispose();
    super.dispose();
  }

  void _startAttempt(Future<Failure?> check, Duration at) {
    final attempt = ++_attempt;
    _attemptStart = at;
    _t = 0;
    _errorAt = null;
    _clock = LaunchClock(reduceMotion: _reduceMotion ?? false);
    unawaited(
      check.then<Failure?>((f) => f, onError: (Object _) => null).then((f) {
        if (!mounted || attempt != _attempt || _errorAt != null) return;
        if (f is NetworkFailure) {
          setState(() => _errorAt = _t);
        } else {
          _clock.ready(_t);
        }
      }),
    );
  }

  void _tryAgain() {
    // A stopped ticker counts from zero again when it restarts.
    final restart = !_ticker.isActive;
    setState(() {
      _startAttempt(
        ref.read(authControllerProvider.notifier).retryStartupCheck(),
        restart ? Duration.zero : _elapsed,
      );
    });
    if (restart) _ticker.start();
  }

  /// Seconds into Nightfall's loop. While it moves the ticker never stops
  /// before the end, so Try again does not restart it.
  double _nightfall = 0;

  void _onTick(Duration elapsed) {
    _elapsed = elapsed;
    final t = (elapsed - _attemptStart).inMicroseconds / 1e6;
    if (_clock.readyAt == null &&
        _errorAt == null &&
        t >= LaunchTimeline.timeout) {
      _errorAt = LaunchTimeline.timeout;
    }
    final frame = _clock.frameAt(t);
    if (frame.revealed && !ref.read(launchRevealedProvider)) {
      ref.read(launchRevealedProvider.notifier).reveal();
    }
    setState(() {
      _t = t;
      if (_nightfallMoves && !(_reduceMotion ?? false)) {
        _nightfall = elapsed.inMicroseconds / 1e6;
      }
      if (frame.finished) _done = true;
    });
    if (_done) _ticker.stop();
    // With Nightfall still, nothing is left to move until Try again: the
    // caption and message have settled.
    final err = _errorAt;
    if (!_nightfallMoves &&
        err != null &&
        t > err + LaunchTimeline.errorFadeIn) {
      _ticker.stop();
    }
  }

  double _captionOpacity() {
    final ready = _clock.readyAt;
    final end = ready ?? _errorAt;
    final fadeIn =
        ((_t - LaunchTimeline.captionAt) / LaunchTimeline.captionFadeIn)
            .clamp(0.0, 1.0);
    final fadeOut = end == null
        ? 0.0
        : ((_t - end) / LaunchTimeline.captionFadeOut).clamp(0.0, 1.0);
    // A caption that never showed stays hidden after the answer.
    if (end != null && end < LaunchTimeline.captionAt) return 0;
    return LaunchTimeline.captionOpacity * fadeIn * (1 - fadeOut);
  }

  @override
  Widget build(BuildContext context) {
    // Without the animation the app is just the child. With it, the tree
    // keeps the same shape when the animation ends, so the router below is
    // never rebuilt from scratch.
    if (!_on) return widget.child;
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = LaunchLayout(constraints.biggest);
        final frame = _clock.frameAt(_t);
        final origin =
            layout.keyholeCentre - constraints.biggest.center(Offset.zero);
        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: frame.nextScale,
              origin: origin,
              child: widget.child,
            ),
            if (!_done && !frame.revealed)
              Opacity(
                opacity: frame.overlay,
                child: _Curtain(
                  layout: layout,
                  frame: frame,
                  caption: _captionOpacity(),
                  nightfall: _nightfall,
                  errorAt: _errorAt,
                  t: _t,
                  onTryAgain: _tryAgain,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The Nightfall screen with the fox, the caption and the error, which takes
/// every touch until the keyhole has opened.
class _Curtain extends StatelessWidget {
  const _Curtain({
    required this.layout,
    required this.frame,
    required this.caption,
    required this.nightfall,
    required this.errorAt,
    required this.t,
    required this.onTryAgain,
  });

  final LaunchLayout layout;
  final LaunchFrame frame;
  final double caption;
  final double nightfall;
  final double? errorAt;
  final double t;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = AppLocalizations.of(context);
    final err = errorAt;
    final shown = err == null
        ? 0.0
        : ((t - err) / LaunchTimeline.errorFadeIn).clamp(0.0, 1.0);
    final white = fox.onPrimary;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Semantics(
        label: l10n?.launchSemantics,
        liveRegion: true,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Takes the touches meant for the screen behind.
              const ModalBarrier(dismissible: false),
              CustomPaint(
                painter: LaunchPainter(
                  frame: frame,
                  colors: fox,
                  nightfall: nightfall,
                ),
              ),
              if (caption > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: LaunchLayout.captionBottom,
                  child: Opacity(
                    opacity: caption,
                    child: Center(
                      // An ink pill keeps the caption readable wherever
                      // Nightfall's glows have drifted.
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: fox.ink.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            (l10n?.launchStillLoading ?? '').toUpperCase(),
                            textAlign: TextAlign.center,
                            style: AppTypography.eyebrow(color: white)
                                .copyWith(fontSize: 12, letterSpacing: 1.44),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (err != null)
                Positioned(
                  left: 32,
                  right: 32,
                  top: layout.captionTop,
                  child: Opacity(
                    opacity: shown,
                    child: Transform.translate(
                      offset: Offset(0, LaunchTimeline.errorRise * (1 - shown)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n?.launchOfflineTitle ?? '',
                            textAlign: TextAlign.center,
                            style: AppTypography.sheetTitle(
                              color: white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n?.launchOfflineBody ?? '',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyText(
                              color: white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 180,
                            height: 52,
                            child: FilledButton(
                              onPressed: shown > 0 ? onTryAgain : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: white,
                                foregroundColor: fox.primaryStrong,
                                disabledBackgroundColor: white,
                                disabledForegroundColor: fox.primaryStrong,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                                textStyle: AppTypography.button(size: 15),
                              ),
                              child: Text(l10n?.launchTryAgain ?? ''),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
