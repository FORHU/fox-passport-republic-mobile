import 'package:flutter/material.dart';
import 'package:flutter_template/theme/components/button_theme.dart';
import 'package:flutter_template/theme/components/card_theme.dart';
import 'package:flutter_template/theme/components/input_theme.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The app's themes, built from the Night out tokens (`HANDOFF.md` Phase 0).
/// The app runs [light]; [dark] is defined for a later dark-mode toggle.
/// Both carry their [FoxColors], read with `context.fox`.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(FoxColors.light, Brightness.light);

  static ThemeData get dark => _build(FoxColors.dark, Brightness.dark);

  static ThemeData _build(FoxColors c, Brightness brightness) {
    final textTheme = AppTypography.textTheme.apply(
      bodyColor: c.ink,
      displayColor: c.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [c],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primaryStrong,
        onPrimary: c.onPrimary,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primaryText,
        secondary: c.primaryStrong,
        onSecondary: c.onPrimary,
        surface: c.surface,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        surfaceContainerHighest: c.chip,
        outline: c.lineStrong,
        outlineVariant: c.line,
        error: c.danger,
        onError: c.surface,
        inverseSurface: c.ink,
        onInverseSurface: c.surface,
        scrim: c.scrim,
      ),
      scaffoldBackgroundColor: c.ground,
      canvasColor: c.ground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: c.ground,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: c.ink),
        titleTextStyle: textTheme.titleLarge,
      ),
      elevatedButtonTheme: AppButtonTheme.elevatedFor(c),
      outlinedButtonTheme: AppButtonTheme.outlinedFor(c),
      textButtonTheme: AppButtonTheme.textFor(c),
      inputDecorationTheme: AppInputTheme.inputDecorationFor(c),
      cardTheme: AppCardTheme.cardThemeFor(c),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        showDragHandle: true,
        dragHandleColor: c.line,
        dragHandleSize: const Size(44, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.surface),
        actionTextColor: c.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
      // Same ink chip as the snackbar and toasts, not Material's grey.
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.ink,
          borderRadius: AppRadius.brMd,
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: c.surface),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primaryStrong,
        linearTrackColor: c.chip,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primaryStrong,
        selectionHandleColor: c.primaryStrong,
        selectionColor: c.primarySoft,
      ),
    );
  }
}
