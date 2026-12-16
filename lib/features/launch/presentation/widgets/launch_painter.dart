import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter_template/features/launch/domain/fox_mark_paths.dart';
import 'package:flutter_template/features/launch/domain/launch_timeline.dart';

/// Where the mark sits on the launch screen: [LaunchLayout.markSize] wide,
/// centred, as in the design (180 on a 390 × 844 screen).
class LaunchLayout {
  const LaunchLayout(this.size);

  static const markSize = 180.0;

  /// Space between the mark and the caption under it.
  static const captionGap = 36.0;

  final Size size;

  Rect get mark => Rect.fromCenter(
        center: size.center(Offset.zero),
        width: markSize,
        height: markSize,
      );

  double get _unit => markSize / FoxMarkPaths.grid;

  /// The keyhole's centre on screen: where the zoom is aimed.
  Offset get keyholeCentre => mark.topLeft + FoxMarkPaths.keyholeCentre * _unit;

  /// Top of the caption and of the "Can't reach" message.
  double get captionTop => mark.bottom + captionGap;

  /// Grid to screen, zoomed by [zoom] around the keyhole.
  Matrix4 transform(double zoom) {
    final k = keyholeCentre;
    return Matrix4.identity()
      ..translateByDouble(k.dx, k.dy, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1)
      ..translateByDouble(-k.dx, -k.dy, 0, 1)
      ..translateByDouble(mark.left, mark.top, 0, 1)
      ..scaleByDouble(_unit, _unit, 1, 1);
  }

  /// Outline width on screen at [zoom]: 7 on the 512 grid.
  double strokeWidth(double zoom) => 7 * _unit * zoom;
}

/// Paints one frame: the coral with the keyhole cut out of it, the coral
/// that closes the keyhole until it opens, the fox drawing itself and its
/// white fill, and the keyhole's rim.
class LaunchPainter extends CustomPainter {
  LaunchPainter({
    required this.frame,
    required this.coral,
    required this.white,
  });

  final LaunchFrame frame;
  final Color coral;
  final Color white;

  /// The rim keeps this width on screen however far the zoom has gone.
  static const rimWidth = 2.5;

  static final List<Path> _groups = FoxMarkPaths.drawGroups();
  static final Path _filled = FoxMarkPaths.filled();
  static final Path _keyhole = FoxMarkPaths.keyhole();
  static final List<List<PathMetric>> _groupMetrics = [
    for (final g in _groups) g.computeMetrics().toList(),
  ];

  /// The first [fraction] of [metrics], contour after contour, as one path.
  static Path _partial(List<PathMetric> metrics, double fraction) {
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var left = total * fraction;
    final out = Path();
    for (final m in metrics) {
      if (left <= 0) break;
      out.addPath(m.extractPath(0, left.clamp(0, m.length)), Offset.zero);
      left -= m.length;
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = LaunchLayout(size);
    final matrix = layout.transform(frame.zoom).storage;
    final keyhole = _keyhole.transform(matrix);

    // Solid coral everywhere but the keyhole.
    final screen = (Offset.zero & size).inflate(2);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(screen)
        ..addPath(keyhole, Offset.zero),
      Paint()..color = coral,
    );

    if (frame.plug > 0) {
      canvas.drawPath(
        keyhole,
        Paint()..color = coral.withValues(alpha: frame.plug),
      );
    }

    if (frame.fox > 0) {
      canvas.saveLayer(
        screen,
        Paint()..color = white.withValues(alpha: frame.fox),
      );
      final stroke = Paint()
        ..color = white
        ..style = PaintingStyle.stroke
        ..strokeWidth = layout.strokeWidth(frame.zoom)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < _groups.length; i++) {
        final drawn = LaunchTimeline.groupProgress(i, frame.draw);
        if (drawn <= 0) continue;
        final path =
            drawn >= 1 ? _groups[i] : _partial(_groupMetrics[i], drawn);
        canvas.drawPath(path.transform(matrix), stroke);
      }
      if (frame.fill > 0) {
        canvas.drawPath(
          _filled.transform(matrix),
          Paint()..color = white.withValues(alpha: frame.fill),
        );
      }
      canvas.restore();
    }

    if (frame.rim > 0) {
      canvas.drawPath(
        keyhole,
        Paint()
          ..color = white.withValues(alpha: frame.rim)
          ..style = PaintingStyle.stroke
          ..strokeWidth = rimWidth
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(LaunchPainter old) =>
      old.frame != frame || old.coral != coral || old.white != white;
}
