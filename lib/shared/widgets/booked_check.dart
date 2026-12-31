import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The check that ends a booking or a payment (mobile#782): the circle grows
/// in, the tick draws itself, a ring spreads once, and the phone gives one
/// short tap (the lightest there is) as the tick lands. With Reduce Motion on
/// it is shown finished, still, and the tap is kept. One booking taps once:
/// a screen right after another check passes [vibrate] false.
class BookedCheck extends StatefulWidget {
  const BookedCheck({
    required this.background,
    required this.tick,
    this.size = 72,
    this.vibrate = true,
    super.key,
  });

  /// The circle's fill.
  final Color background;

  /// The tick's colour.
  final Color tick;

  /// The circle's width and height.
  final double size;

  /// False when the moment already tapped, such as "You're booked" right
  /// after the payment dialog.
  final bool vibrate;

  /// How long the whole moment takes.
  static const duration = Duration(milliseconds: 900);

  /// Where in [duration] the tick starts to draw, and the tap comes.
  static const tickStart = 0.4;

  @override
  State<BookedCheck> createState() => _BookedCheckState();
}

class _BookedCheckState extends State<BookedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: BookedCheck.duration,
  );
  bool _tapped = false;

  late final Animation<double> _circle = CurvedAnimation(
    parent: _run,
    curve: const Interval(0, 0.45, curve: Curves.easeOutBack),
  );
  late final Animation<double> _tick = CurvedAnimation(
    parent: _run,
    curve: const Interval(BookedCheck.tickStart, 0.8, curve: Curves.easeOut),
  );
  late final Animation<double> _ring = CurvedAnimation(
    parent: _run,
    curve: const Interval(BookedCheck.tickStart, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _run.addListener(() {
      if (_run.value >= BookedCheck.tickStart) _tap();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_run.isAnimating || _run.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
      _tap();
    } else {
      _run.forward();
    }
  }

  /// Once, however it got to the end.
  void _tap() {
    if (_tapped) return;
    _tapped = true;
    if (widget.vibrate) unawaited(HapticFeedback.selectionClick());
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _run,
        builder: (context, _) => CustomPaint(
          painter: _CheckPainter(
            circle: _circle.value,
            tick: _tick.value,
            ring: _ring.value,
            background: widget.background,
            tickColor: widget.tick,
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.circle,
    required this.tick,
    required this.ring,
    required this.background,
    required this.tickColor,
  });

  final double circle;
  final double tick;
  final double ring;
  final Color background;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    // The ring spreads past the circle and fades, once.
    if (ring > 0 && ring < 1) {
      canvas.drawCircle(
        center,
        radius * (1 + 0.35 * ring),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, radius * 0.08 * (1 - ring))
          ..color = background.withValues(alpha: 0.5 * (1 - ring)),
      );
    }

    canvas.drawCircle(
      center,
      radius * circle.clamp(0, 1.2),
      Paint()..color = background,
    );

    if (tick <= 0) return;
    final s = size.shortestSide;
    final path = Path()
      ..moveTo(s * 0.29, s * 0.52)
      ..lineTo(s * 0.44, s * 0.66)
      ..lineTo(s * 0.72, s * 0.37);
    final drawn = Path();
    final total = path
        .computeMetrics()
        .fold<double>(0, (sum, metric) => sum + metric.length);
    var left = total * tick;
    for (final metric in path.computeMetrics()) {
      final part = math.min(left, metric.length);
      drawn.addPath(metric.extractPath(0, part), Offset.zero);
      left -= part;
      if (left <= 0) break;
    }
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = tickColor,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.circle != circle ||
      old.tick != tick ||
      old.ring != ring ||
      old.background != background ||
      old.tickColor != tickColor;
}
