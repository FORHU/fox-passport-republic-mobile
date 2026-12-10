import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Material button themes (`HANDOFF.md` §0.7 `FoxButton`): 52 tall, pill
/// shape for main page actions, Space Grotesk 700, no shadow.
class AppButtonTheme {
  AppButtonTheme._();

  static const double height = 52;

  static final _shape = RoundedRectangleBorder(borderRadius: AppRadius.brPill);

  /// Primary: `primaryStrong` fill, `onPrimary` text.
  static ElevatedButtonThemeData elevatedFor(FoxColors c) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primaryStrong,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.primaryStrong.withValues(alpha: 0.4),
          disabledForegroundColor: c.onPrimary.withValues(alpha: 0.7),
          minimumSize: const Size.fromHeight(height),
          shape: _shape,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: AppTypography.button(color: c.onPrimary),
        ),
      );

  /// Secondary: `surface` fill, 1px `line`, `ink` text.
  static OutlinedButtonThemeData outlinedFor(FoxColors c) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          backgroundColor: c.surface,
          minimumSize: const Size.fromHeight(height),
          shape: _shape,
          side: BorderSide(color: c.line),
          textStyle: AppTypography.button(color: c.ink, size: 14),
        ),
      );

  /// Text link: `primaryStrong`, bold, no underline.
  static TextButtonThemeData textFor(FoxColors c) => TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primaryStrong,
          textStyle: AppTypography.body(
            weight: FontWeight.w700,
            color: c.primaryStrong,
          ),
        ),
      );

  static ElevatedButtonThemeData get elevated => elevatedFor(FoxColors.light);
  static OutlinedButtonThemeData get outlined => outlinedFor(FoxColors.light);
  static TextButtonThemeData get text => textFor(FoxColors.light);
}
