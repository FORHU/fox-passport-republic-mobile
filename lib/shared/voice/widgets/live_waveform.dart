import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The waveform while recording. It scrolls left at a constant speed, one bar
/// per [barEvery], timed by the clock and not by when the microphone reports.
/// Each new bar takes the latest level in [levels], so a late or early
/// sample never makes the motion skip.
class LiveWaveform extends StatefulWidget {
  const LiveWaveform({
    required this.levels,
    required this.color,
    this.bars = 36,
    this.barEvery = const Duration(milliseconds: 60),
    this.height = 28,
    super.key,
  });

  /// Everything heard so far; only the last value is read.
  final List<double> levels;
  final Color color;
  final int bars;
  final Duration barEvery;
  final double height;

  @override
  State<LiveWaveform> createState() => _LiveWaveformState();
}

class _LiveWaveformState extends State<LiveWaveform>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _phase = ValueNotifier<double>(0);
  final _shown = <double>[];
  int _slots = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onFrame)..start();
  }

  void _onFrame(Duration elapsed) {
    final every = widget.barEvery.inMicroseconds;
    final slot = elapsed.inMicroseconds ~/ every;
    while (_slots < slot) {
      _slots++;
      final heard = widget.levels.isEmpty ? 0.0 : widget.levels.last;
      final before = _shown.isEmpty ? 0.0 : _shown.last;
      // Rises at once, falls over a few bars, so peaks read and do not flicker.
      _shown.add(heard >= before ? heard : before * 0.6 + heard * 0.4);
      if (_shown.length > widget.bars + 2) _shown.removeAt(0);
    }
    _phase.value = (elapsed.inMicroseconds % every) / every;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            height: widget.height,
            child: CustomPaint(
              size: Size.infinite,
              painter: _LivePainter(_shown, widget.bars, widget.color, _phase),
            ),
          ),
        ),
      );
}

class _LivePainter extends CustomPainter {
  _LivePainter(this.levels, this.bars, this.color, this.phase)
      : super(repaint: phase);

  final List<double> levels;
  final int bars;
  final Color color;
  final ValueNotifier<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final step = size.width / bars;
    final width = (step * 0.55).clamp(1.5, 4.0);
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas.clipRect(Offset.zero & size);
    // bars + 1 slots; the newest sits just past the right edge and slides in
    // as the phase runs from 0 to 1.
    final shown = bars + 1;
    final from = levels.length - shown;
    for (var i = 0; i < shown; i++) {
      final at = from + i;
      final level = at < 0 ? 0.0 : levels[at];
      final h = level.clamp(0.08, 1.0) * size.height;
      final x = step * (i - phase.value) + step / 2;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2 + width / 2),
        Offset(x, (size.height + h) / 2 - width / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LivePainter old) =>
      old.bars != bars || old.color != color;
}
