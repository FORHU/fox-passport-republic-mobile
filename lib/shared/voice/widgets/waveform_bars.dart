import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bars from a stored amplitude list (0 to 1). Bars before [progress] (0 to
/// 1) take [played]; the rest take [idle]. Never decodes audio.
class WaveformBars extends StatelessWidget {
  const WaveformBars({
    required this.levels,
    required this.played,
    required this.idle,
    this.progress = 0,
    this.height = 32,
    this.pitch,
    super.key,
  });

  final List<double> levels;
  final double progress;
  final Color played;
  final Color idle;
  final double height;

  /// Bar-to-bar distance in dp. When set, the levels are resampled to fill the
  /// width at this spacing, so a wide player is full, not sparse.
  final double? pitch;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: CustomPaint(
            size: Size.infinite,
            painter: _Bars(levels, progress, played, idle, pitch),
          ),
        ),
      );
}

class _Bars extends CustomPainter {
  _Bars(this.levels, this.progress, this.played, this.idle, this.pitch);

  final List<double> levels;
  final double progress;
  final Color played;
  final Color idle;
  final double? pitch;

  /// [levels] as [count] bars, each the loudest of its slice.
  static List<double> _fit(List<double> levels, int count) => [
        for (var i = 0; i < count; i++)
          levels
              .sublist(
                i * levels.length ~/ count,
                math.max(
                  i * levels.length ~/ count + 1,
                  (i + 1) * levels.length ~/ count,
                ),
              )
              .reduce(math.max),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty || size.width <= 0) return;
    final pitch = this.pitch;
    final bars =
        pitch == null ? levels : _fit(levels, math.max(1, size.width ~/ pitch));
    final step = size.width / bars.length;
    final width = (step * 0.55).clamp(1.5, 4.0);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    for (var i = 0; i < bars.length; i++) {
      final h = (bars[i].clamp(0.08, 1.0)) * size.height;
      final x = step * i + step / 2;
      paint.color = (i + 0.5) / bars.length <= progress ? played : idle;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2 + width / 2),
        Offset(x, (size.height + h) / 2 - width / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Bars old) =>
      old.progress != progress ||
      old.levels != levels ||
      old.pitch != pitch ||
      old.played != played ||
      old.idle != idle;
}
