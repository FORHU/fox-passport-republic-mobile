import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/colors.dart';

/// The colours a map pin is drawn in, from the theme.
class HomeMapPinColors {
  const HomeMapPinColors({
    required this.ring,
    required this.selectedRing,
    required this.ink,
    required this.onMedia,
    required this.primary,
    required this.placeholder,
    required this.muted,
  });

  final Color ring;
  final Color selectedRing;
  final Color ink;
  final Color onMedia;
  final Color primary;
  final Color placeholder;
  final Color muted;
}

/// Size of a pin's drawing; its tail's tip is the bottom middle.
const homeMapPinSize = Size(72, 80);

/// Size of a cluster's drawing; its middle sits on the place.
const homeMapClusterSize = Size(64, 64);

/// A photo pin as the native map draws it, so it stays on its spot while
/// the map moves: the photo in a ring with a tail, and the badges for what
/// it is, a video, and how many share the spot. Mirrors the widget pin the
/// flat map lays out.
class HomeMapPinPainter extends CustomPainter {
  const HomeMapPinPainter({
    required this.colors,
    required this.kindIcon,
    required this.selected,
    required this.hasReel,
    required this.count,
    this.photo,
  });

  final HomeMapPinColors colors;
  final IconData kindIcon;
  final bool selected;
  final bool hasReel;
  final int count;
  final ui.Image? photo;

  @override
  void paint(Canvas canvas, Size size) {
    final d = selected ? 60.0 : 48.0;
    final ring = selected ? colors.selectedRing : colors.ring;
    const tail = 7.0;
    final top = size.height - tail - d;
    final left = (size.width - d) / 2;
    final circle = Rect.fromLTWH(left, top, d, d);
    final centre = circle.center;

    // Shadow, ring, and the tail under it.
    canvas
      ..drawCircle(
        centre.translate(0, 2),
        d / 2,
        Paint()
          ..color = AppColors.shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        Path()
          ..moveTo(centre.dx - 6, circle.bottom - 1)
          ..lineTo(centre.dx + 6, circle.bottom - 1)
          ..lineTo(centre.dx, size.height)
          ..close(),
        Paint()..color = ring,
      )
      ..drawCircle(centre, d / 2, Paint()..color = ring);

    // The photo, cropped to fill the circle; a plain disc until it loads.
    final inner = circle.deflate(3);
    canvas
      ..save()
      ..clipPath(Path()..addOval(inner));
    final image = photo;
    if (image == null) {
      canvas.drawRect(inner, Paint()..color = colors.placeholder);
      _icon(canvas, Icons.image_outlined, centre, d * 0.4, colors.muted);
    } else {
      final w = image.width.toDouble();
      final h = image.height.toDouble();
      final side = math.min(w, h);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH((w - side) / 2, (h - side) / 2, side, side),
        inner,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    canvas.restore();

    // What it is, bottom right.
    _badge(canvas, Offset(circle.right - 6, circle.bottom - 8), colors.ring);
    _icon(
      canvas,
      kindIcon,
      Offset(circle.right - 6, circle.bottom - 8),
      11,
      colors.ink,
    );
    // A video, top left.
    if (hasReel) {
      final at = Offset(circle.left + 6, circle.top + 8);
      _badge(canvas, at, colors.primary);
      _icon(canvas, Icons.play_arrow_rounded, at, 12, colors.onMedia);
    }
    // How many share the spot, top right.
    if (count > 1) {
      final text = _text('$count', 11, colors.onMedia);
      final w = math.max(20, text.width + 10).toDouble();
      final at = Offset(circle.right - 4, circle.top + 6);
      _pill(canvas, Rect.fromCenter(center: at, width: w, height: 20), colors);
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
    }
  }

  void _badge(Canvas canvas, Offset at, Color fill) {
    canvas
      ..drawCircle(at, 10, Paint()..color = colors.ring)
      ..drawCircle(at, 8.5, Paint()..color = fill);
  }

  void _pill(Canvas canvas, Rect r, HomeMapPinColors c) {
    final outer = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
    canvas
      ..drawRRect(outer, Paint()..color = c.ring)
      ..drawRRect(outer.deflate(1.5), Paint()..color = c.ink);
  }

  @override
  bool shouldRepaint(HomeMapPinPainter old) =>
      old.selected != selected ||
      old.hasReel != hasReel ||
      old.count != count ||
      old.photo != photo ||
      old.kindIcon != kindIcon;
}

/// A cluster as the native map draws it: a round bubble with how many pins
/// it holds; ringed in ink when it holds the chosen one.
class HomeMapClusterPainter extends CustomPainter {
  const HomeMapClusterPainter({
    required this.colors,
    required this.count,
    required this.selected,
  });

  final HomeMapPinColors colors;
  final int count;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    // Bigger for more, within the drawing.
    final r = math.min(size.shortestSide / 2 - 4, 18 + math.log(count) * 4);
    canvas
      ..drawCircle(
        centre,
        r + 6,
        Paint()..color = colors.primary.withValues(alpha: 0.25),
      )
      ..drawCircle(
        centre.translate(0, 2),
        r,
        Paint()
          ..color = AppColors.shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawCircle(
        centre,
        r,
        Paint()..color = selected ? colors.ink : colors.ring,
      )
      ..drawCircle(centre, r - 3, Paint()..color = colors.primary);
    final text = _text('$count', 15, colors.onMedia);
    text.paint(canvas, centre - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(HomeMapClusterPainter old) =>
      old.count != count || old.selected != selected;
}

TextPainter _text(String text, double size, Color color) => TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

void _icon(Canvas canvas, IconData icon, Offset at, double size, Color color) {
  final painter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size,
        color: color,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
}
