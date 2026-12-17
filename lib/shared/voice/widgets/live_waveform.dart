import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The waveform while recording. Samples arrive every [sampleEvery]; a ticker
/// slides the bars left a little each frame in between, so the motion follows
/// the display rate and not the sample rate. Pass the whole list heard so far.
class LiveWaveform extends StatefulWidget {
  const LiveWaveform({
    required this.levels,
    required this.color,
    this.bars = 36,
    this.sampleEvery = const Duration(milliseconds: 60),
    this.height = 28,
    super.key,
  });

  final List<double> levels;
  final Color color;
  final int bars;
  final Duration sampleEvery;
  final double height;

  @override
  State<LiveWaveform> createState() => _LiveWaveformState();
}

class _LiveWaveformState extends State<LiveWaveform>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = Stopwatch()..start();
  final _phase = ValueNotifier<double>(0);
  Duration _lastSample = Duration.zero;

  /// The list is changed in place, so its length is kept here to spot a new
  /// sample.
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      final since = _clock.elapsed - _lastSample;
      _phase.value = (since.inMicroseconds / widget.sampleEvery.inMicroseconds)
          .clamp(0.0, 1.0);
    })
      ..start();
  }

  @override
  void didUpdateWidget(LiveWaveform old) {
    super.didUpdateWidget(old);
    if (_count != widget.levels.length) {
      _count = widget.levels.length;
      _lastSample = _clock.elapsed;
    }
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
              painter: _LivePainter(
                widget.levels,
                _count,
                widget.bars,
                widget.color,
                _phase,
              ),
            ),
          ),
        ),
      );
}

class _LivePainter extends CustomPainter {
  _LivePainter(this.levels, this.count, this.bars, this.color, this.phase)
      : super(repaint: phase);

  final List<double> levels;
  final int count;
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
      old.count != count || old.bars != bars || old.color != color;
}
