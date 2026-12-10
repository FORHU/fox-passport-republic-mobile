import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// `surface` fill, 1px `inputBorder` (3:1 or better against the field and the
/// page), radius 16, focused border `ink` 1.5px, error border `danger`, a
/// disabled field on the quiet `line`, placeholder in `faint`.
class AppInputTheme {
  AppInputTheme._();

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.brMd,
        borderSide: BorderSide(color: color, width: width),
      );

  static InputDecorationTheme inputDecorationFor(FoxColors c) =>
      InputDecorationTheme(
        fillColor: c.surface,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: _border(c.inputBorder),
        enabledBorder: _border(c.inputBorder),
        disabledBorder: _border(c.line),
        focusedBorder: _border(c.ink, 1.5),
        errorBorder: _border(c.danger),
        focusedErrorBorder: _border(c.danger, 2),
        hintStyle: AppTypography.body(size: 15, color: c.faint),
        errorStyle: AppTypography.body(size: 12, color: c.danger),
        prefixIconColor: c.muted,
        suffixIconColor: c.muted,
      );

  static InputDecorationTheme get inputDecoration =>
      inputDecorationFor(FoxColors.light);
}
