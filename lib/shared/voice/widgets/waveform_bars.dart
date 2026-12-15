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
    super.key,
  });

  final List<double> levels;
  final double progress;
  final Color played;
  final Color idle;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: CustomPaint(
            size: Size.infinite,
            painter: _Bars(levels, progress, played, idle),
          ),
        ),
      );
}

class _Bars extends CustomPainter {
  _Bars(this.levels, this.progress, this.played, this.idle);

  final List<double> levels;
  final double progress;
  final Color played;
  final Color idle;

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty || size.width <= 0) return;
    final step = size.width / levels.length;
    final width = (step * 0.55).clamp(1.5, 4.0);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    for (var i = 0; i < levels.length; i++) {
      final h = (levels[i].clamp(0.08, 1.0)) * size.height;
      final x = step * i + step / 2;
      paint.color = (i + 0.5) / levels.length <= progress ? played : idle;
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
      old.played != played ||
      old.idle != idle;
}
