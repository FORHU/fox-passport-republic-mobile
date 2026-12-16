import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';

/// Whether Nightfall moves. Off by default, so widget tests can settle;
/// `bootstrap.dart` turns it on for the app. Reduce motion keeps it still
/// either way.
final nightfallMotionProvider = Provider<bool>((ref) => false);

/// The "Nightfall" backdrop: deep coral fading into ink, with two coral
/// glows drifting slowly over it (launch, Welcome reel, sign-in screens).
abstract final class Nightfall {
  /// The gradient sheet slides over 8 s, the glows drift over 10 s and
  /// 12 s, each back and forth.
  static const _sheetPeriod = 8.0;
  static const _glowPeriod = 10.0;
  static const _glow2Period = 12.0;

  /// 0 → 1 → 0, eased, once every two [period]s.
  static double _swing(double seconds, double period) {
    final p = (seconds / period) % 2;
    return Curves.easeInOut.transform(p < 1 ? p : 2 - p);
  }

  /// Paints Nightfall over [size] at [seconds] into its loop.
  static void paint(Canvas canvas, Size size, double seconds, FoxColors c) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = c.ink);

    // A sheet 1.5 × the height, sliding up from -3 % to -20 % of itself.
    final sheetHeight = size.height * 1.5;
    final dy = -(0.03 + 0.17 * _swing(seconds, _sheetPeriod)) * sheetHeight;
    final sheet = Rect.fromLTWH(0, dy, size.width, sheetHeight);
    canvas.drawRect(
      sheet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.primaryStrong, c.primaryText, c.ink, c.ink],
          stops: const [0, 0.36, 0.7, 1],
        ).createShader(sheet),
    );

    // Coral glow from the left, drifting down and right as it grows.
    final e2 = _swing(seconds, _glowPeriod);
    _glow(
      canvas,
      Offset(145 + 150 * e2, 295 + 140 * e2),
      332 * (1 + 0.15 * e2),
      c.primary.withValues(alpha: 0.5),
      0.68,
    );

    // Deep-coral glow from the top right, drifting down and left.
    final e3 = _swing(seconds, _glow2Period);
    _glow(
      canvas,
      Offset(size.width - 50 - 120 * e3, 70 + 90 * e3),
      269,
      c.primaryStrong.withValues(alpha: 0.55),
      0.7,
    );
  }

  static void _glow(
    Canvas canvas,
    Offset centre,
    double radius,
    Color color,
    double fadeAt,
  ) {
    final bounds = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          stops: [0, fadeAt],
        ).createShader(bounds),
    );
  }
}

/// Nightfall as a widget, moving on its own clock unless motion is off.
class NightfallBackground extends ConsumerStatefulWidget {
  const NightfallBackground({this.child, super.key});

  final Widget? child;

  @override
  ConsumerState<NightfallBackground> createState() =>
      _NightfallBackgroundState();
}

class _NightfallBackgroundState extends ConsumerState<NightfallBackground>
    with SingleTickerProviderStateMixin {
  /// One clock for every Nightfall on screen, so it carries on where it was
  /// when the app moves from one screen to the next instead of restarting.
  static final Stopwatch _clock = Stopwatch();

  static double get _now => _clock.elapsedMicroseconds / 1e6;

  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker((_) => _seconds.value = _now);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final move = ref.read(nightfallMotionProvider) &&
        !MediaQuery.disableAnimationsOf(context);
    if (move && !_ticker.isActive) {
      if (!_clock.isRunning) _clock.start();
      _seconds.value = _now;
      _ticker.start();
    } else if (!move && _ticker.isActive) {
      _ticker.stop();
      _seconds.value = 0;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NightfallPainter(_seconds, context.fox),
      child: widget.child,
    );
  }
}

class _NightfallPainter extends CustomPainter {
  _NightfallPainter(this.seconds, this.colors) : super(repaint: seconds);

  final ValueListenable<double> seconds;
  final FoxColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    Nightfall.paint(canvas, size, seconds.value, colors);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NightfallPainter old) =>
      old.seconds != seconds || old.colors != colors;
}
