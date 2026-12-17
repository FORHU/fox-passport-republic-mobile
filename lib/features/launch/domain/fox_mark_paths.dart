import 'dart:ui';

/// The FoxPassport fox-keyhole mark as vector paths, on a 512 × 512 grid: the
/// same shapes as the app icon (mobile#682), so the launch animation can
/// draw them line by line.
class FoxMarkPaths {
  const FoxMarkPaths._();

  /// Size of the grid the points are on.
  static const grid = 512.0;

  /// Centre of the keyhole's round top, where the zoom is aimed.
  static const keyholeCentre = Offset(256, 268);

  static const _outline = [
    Offset(58, 38),
    Offset(182, 140),
    Offset(331, 140),
    Offset(455, 39),
    Offset(437, 227),
    Offset(488, 313),
    Offset(489, 321),
    Offset(372, 367),
    Offset(257, 465),
    Offset(248, 460),
    Offset(139, 366),
    Offset(23, 322),
    Offset(25, 314),
    Offset(76, 225),
  ];
  static const _earLeft = [
    Offset(85, 87),
    Offset(93, 192),
    Offset(96, 208),
    Offset(152, 164),
    Offset(163, 152),
  ];
  static const _earRight = [
    Offset(428, 86),
    Offset(350, 152),
    Offset(353, 157),
    Offset(414, 209),
    Offset(418, 206),
    Offset(428, 107),
  ];
  static const _cheekLeft = [
    Offset(92, 242),
    Offset(52, 311),
    Offset(152, 350),
    Offset(206, 395),
    Offset(207, 391),
    Offset(200, 371),
    Offset(177, 311),
  ];
  static const _cheekRight = [
    Offset(420, 242),
    Offset(336, 310),
    Offset(310, 379),
    Offset(307, 393),
    Offset(317, 388),
    Offset(358, 352),
    Offset(461, 311),
  ];

  static void _addPolygon(Path path, List<Offset> points) {
    path.moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
  }

  static Path _polygons(List<List<Offset>> shapes) {
    final path = Path();
    for (final s in shapes) {
      _addPolygon(path, s);
    }
    return path;
  }

  /// The keyhole: a round top and a flared foot.
  static Path keyhole() => Path()
    ..moveTo(243, 290)
    ..arcToPoint(
      const Offset(269, 290),
      radius: const Radius.circular(25.5),
      largeArc: true,
    )
    ..lineTo(278, 339)
    ..lineTo(234, 339)
    ..close();

  /// The four groups the outline draws in, in order: the head, the ears,
  /// the cheeks, the keyhole.
  static List<Path> drawGroups() => [
        _polygons([_outline]),
        _polygons([_earLeft, _earRight]),
        _polygons([_cheekLeft, _cheekRight]),
        keyhole(),
      ];

  /// The filled mark: the head with the ears, cheeks and keyhole cut out.
  static Path filled() {
    final path = _polygons(
      [_outline, _earLeft, _earRight, _cheekLeft, _cheekRight],
    )..addPath(keyhole(), Offset.zero);
    return path..fillType = PathFillType.evenOdd;
  }
}
