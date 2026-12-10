import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';

/// `surface` fill, 1px `line`, radius 20, no elevation.
class AppCardTheme {
  AppCardTheme._();

  static CardThemeData cardThemeFor(FoxColors c) => CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brCard,
          side: BorderSide(color: c.line),
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      );

  static CardThemeData get cardTheme => cardThemeFor(FoxColors.light);
}
