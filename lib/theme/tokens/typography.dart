import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens — typography. Source of truth: `HANDOFF.md` §0.5 (the
/// Night out scale below) and `docs/mobile-design.md` §2.
///
/// | Role | Font |
/// |---|---|
/// | Display / titles / buttons | Space Grotesk 700 |
/// | Body | Plus Jakarta Sans 500 |
/// | Label | Space Mono 700, 11px, uppercase, 1.3px |
/// | Hero | Archivo 900, uppercase, −0.03em, line-height 0.95 |
///
/// Scale: hero 30–34 · title 20–24 · card title 16 · body 14 · caption 12 ·
/// label 11. Nothing below 11.
class AppTypography {
  AppTypography._();

  /// Plus Jakarta Sans body text with Space Grotesk titles, for `ThemeData`.
  static TextTheme get textTheme {
    final body = GoogleFonts.plusJakartaSansTextTheme(_base);
    TextStyle? display(TextStyle? s) => s == null
        ? null
        : GoogleFonts.spaceGrotesk(textStyle: s, fontWeight: FontWeight.w700);

    return body.copyWith(
      displayLarge: display(body.displayLarge),
      displayMedium: display(body.displayMedium),
      displaySmall: display(body.displaySmall),
      headlineLarge: display(body.headlineLarge),
      headlineMedium: display(body.headlineMedium),
      headlineSmall: display(body.headlineSmall),
      titleLarge: display(body.titleLarge),
      titleMedium: display(body.titleMedium),
      titleSmall: display(body.titleSmall),
      labelLarge: display(body.labelLarge),
    );
  }

  /// Archivo 900 uppercase headline. At most one per screen.
  static TextStyle hero({
    double size = 34,
    Color color = AppColors.textPrimary,
  }) =>
      GoogleFonts.archivo(
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: 0.95,
        letterSpacing: -0.03 * size,
        color: color,
      );

  /// Space Mono 700 11px uppercase label: eyebrows, counters, meta. The
  /// caller is responsible for upper-casing the text it passes in.
  // `color` is nullable (not a const default) because `textMuted` and
  // `textSecondary` now share one value; a const default would flag every
  // caller that passes the other name as redundant.
  static TextStyle label({Color? color}) => GoogleFonts.spaceMono(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        color: color ?? AppColors.textMuted,
      );

  /// Space Grotesk 700 — button labels and card titles.
  static TextStyle display({
    double size = 16,
    Color color = AppColors.textPrimary,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
      );

  /// Cormorant Garamond 600 italic: the script on a printed invitation. Only
  /// for illustrations (the welcome reel's wedding invitation), never for UI.
  static TextStyle script({
    double size = 27,
    Color color = AppColors.textPrimary,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.italic,
        height: 0.92,
        color: color,
      );

  /// Plus Jakarta Sans 500 body.
  static TextStyle body({
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        // Semibold and bolder is a name or a title, so it defaults to ink;
        // regular body text stays the quieter secondary colour.
        color: color ??
            (weight.value >= FontWeight.w600.value
                ? AppColors.textPrimary
                : AppColors.textSecondary),
      );

  // ── Night out scale (`HANDOFF.md` §0.5) ─────────────────────────────────
  // Pass a `context.fox` colour. Nothing below 11.

  static TextStyle _grotesk(double size, Color? color, {double? height}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: height,
        color: color ?? AppColors.textPrimary,
      );

  /// "Messages", "Republic", "Bookings": Space Grotesk 24/700.
  static TextStyle screenTitle({Color? color}) => _grotesk(24, color);

  /// "New message", "Switch space": Space Grotesk 18–19/700.
  static TextStyle sheetTitle({Color? color, double size = 18}) =>
      _grotesk(size, color);

  /// "Getting there", "Reels": Space Grotesk 15–17/700.
  static TextStyle sectionTitle({Color? color, double size = 16}) =>
      _grotesk(size, color);

  /// Names, event titles, list rows: Space Grotesk 14/700.
  static TextStyle cardTitle({Color? color, double size = 14}) =>
      _grotesk(size, color);

  /// Buttons and chips: Space Grotesk 14/700 (chips may use 13).
  static TextStyle button({Color? color, double size = 14}) =>
      _grotesk(size, color);

  /// ETA, token balance, rating: Space Grotesk 26/700, height 1.1.
  static TextStyle bigNumber({Color? color, double size = 26}) =>
      _grotesk(size, color, height: 1.1);

  /// Body, bubbles, post text (14.5): Plus Jakarta Sans 14/500, height 1.45.
  static TextStyle bodyText({Color? color, double size = 14}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: color ?? AppColors.textPrimary,
      );

  /// Meta lines, subtitles: Plus Jakarta Sans 12–12.5/500.
  static TextStyle caption({Color? color, double size = 12}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary,
      );

  /// "PINNED", "ABOUT THIS BOOKING", "02": Space Mono 11/700, letter-spacing
  /// 1.3. The mockups draw it at 10; it ships at 11. The caller upper-cases.
  static TextStyle eyebrow({Color? color}) => GoogleFonts.spaceMono(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        color: color ?? AppColors.textMuted,
      );

  /// Avatar letters: Archivo 900 at 40% of the avatar size.
  static TextStyle avatarInitial({
    required Color color,
    required double avatarSize,
  }) =>
      GoogleFonts.archivo(
        fontSize: avatarSize * 0.4,
        fontWeight: FontWeight.w900,
        height: 1,
        color: color,
      );

  static const TextTheme _base = TextTheme(
    displayLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 1.1,
    ),
    displayMedium: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      height: 1.1,
    ),
    displaySmall: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.1,
    ),
    headlineLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.45,
    ),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    ),
  );
}
