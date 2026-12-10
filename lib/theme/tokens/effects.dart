import 'dart:ui';

import 'package:flutter/material.dart';

/// Design tokens — elevation and effects (`HANDOFF.md` §0.6).
///
/// Night out brings shadows back for floating things only: the bottom bar,
/// round buttons on maps, sheets over maps, menus and pills. Cards stay flat
/// with a 1px `line` border.
class AppEffects {
  AppEffects._();

  static const double glassBlur = 18;

  static ImageFilter get glassFilter =>
      ImageFilter.blur(sigmaX: glassBlur, sigmaY: glassBlur);

  /// The floating bottom bar.
  static const navShadow = [
    BoxShadow(
      color: Color(0x2E000000),
      offset: Offset(0, 10),
      blurRadius: 30,
    ),
  ];

  /// Round buttons on maps, the Map button, the from/to card.
  static const floatShadow = [
    BoxShadow(
      color: Color(0x2E1B1740),
      offset: Offset(0, 6),
      blurRadius: 16,
    ),
  ];

  /// Bottom sheets over maps.
  static const sheetShadow = [
    BoxShadow(
      color: Color(0x1F1B1740),
      offset: Offset(0, -10),
      blurRadius: 30,
    ),
  ];

  /// Menus and light popovers.
  static const popoverShadow = [
    BoxShadow(
      color: Color(0x4D110E2B),
      offset: Offset(0, 14),
      blurRadius: 34,
    ),
  ];

  /// Dark pills: the reaction picker.
  static const popoverShadowDark = [
    BoxShadow(
      color: Color(0x73110E2B),
      offset: Offset(0, 14),
      blurRadius: 34,
    ),
  ];

  /// The "↑ 4 new posts" pill.
  static const pillShadow = [
    BoxShadow(
      color: Color(0x401B1740),
      offset: Offset(0, 8),
      blurRadius: 20,
    ),
  ];
}
