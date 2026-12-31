import 'package:flutter/material.dart';

/// Legacy colour tokens, re-pointed to the light palette
/// (`HANDOFF.md` §0.4).
///
/// The source of truth is now `FoxColors` (`fox_colors.dart`), read with
/// `context.fox`. These constants keep their old names so screens that have
/// not been redesigned yet render legibly in the light app without edits.
/// Do not add new call sites; redesigned code uses `context.fox` only.
/// Remove this class once nothing uses it.
class AppColors {
  AppColors._();

  // ── Surfaces ────────────────────────────────────────────────────────────

  /// App background (`ground`).
  static const canvas = Color(0xFFF7F6FF);

  /// Cards, inputs, bottom bar (`surface`).
  static const surface = Color(0xFFFFFFFF);

  /// Nested surfaces, image placeholders, neutral chips (`chip`).
  static const surfaceRaised = Color(0xFFEEEDF5);

  /// Hairline on cards and inputs (`line`).
  static const border = Color(0xFFE6E3F5);

  /// Outlined buttons, chips (`lineStrong`).
  static const borderStrong = Color(0xFFD5D2EA);

  /// The edge of a text field: 3:1 or better against the field and the page,
  /// so a field can be told from the page (`inputBorder`).
  static const inputBorder = Color(0xFF8C88A6);

  // ── Accent (coral) ──────────────────────────────────────────────────────

  /// Primary button, active tab, links (`primaryStrong`).
  static const accent = Color(0xFFD1323F);
  static const accentPressed = Color(0xFFB82935);

  // ── Passport stamp ──────────────────────────────────────────────────────

  /// The ink of the FoxPassport stamp (mobile#572), as in its design file.
  static const stampInk = Color(0xFFD6246E);

  /// Text and icons on [accent] (`onPrimary`).
  static const onAccent = Color(0xFFFFFFFF);

  /// Coral-tinted tiles and highlighted card borders (`primarySoft`).
  static const accentTintBg = Color(0xFFFFECEC);
  static const accentTintBorder = Color(0xFFF7C9CC);

  // ── Text ────────────────────────────────────────────────────────────────

  /// Main text (`ink`). Never on photos or video: use `context.fox.onMedia`.
  static const textPrimary = Color(0xFF1B1740);

  /// Secondary text (`muted`).
  static const textSecondary = Color(0xFF5E5A7A);

  /// Placeholders, captions, inactive icons (`muted`).
  static const textMuted = Color(0xFF5E5A7A);

  /// The "or" in dividers, disabled (`faint`).
  static const textFaint = Color(0xFF8C88A6);

  // ── Status ──────────────────────────────────────────────────────────────

  static const error = Color(0xFFB42318);
  static const success = Color(0xFF137A4A);
  static const warning = Color(0xFFB54708);

  // ── Foxer role colours: the text colour of each role chip (§0.3) ────────

  static const roleEvent = Color(0xFFA8222D);
  static const roleVenue = Color(0xFF1F4FBF);
  static const roleProvider = Color(0xFF137A4A);
  static const roleGear = Color(0xFFB54708);
  static const roleTalent = Color(0xFF0E6F86);
  static const rolePerformer = Color(0xFF7A5600);

  /// The "Foxer" label on Foxer cards.
  static const roleLabel = Color(0xFFA8222D);

  /// Organizer (Coordinator) and Investor (Partner) role labels.
  static const roleOrganizer = Color(0xFF5B47C9);
  static const roleInvestor = Color(0xFF7A5600);

  // ── Light surfaces ──────────────────────────────────────────────────────
  // White tiles that must stay white whatever the theme: a QR code (scanners
  // need contrast).

  /// A white tile or button.
  static const lightSurface = Color(0xFFFFFFFF);

  /// Text and icons on [lightSurface] (`ink`).
  static const onLightSurface = Color(0xFF1B1740);

  // ── Effects ─────────────────────────────────────────────────────────────

  /// Fully transparent, for surfaces that must show what is behind them.
  static const clear = Color(0x00000000);

  /// The canvas, fully clear: the start of a fade into [canvas].
  static const canvasClear = Color(0x00F7F6FF);

  /// A photo's faint edge: pure black at 10% on light, white on dark, never
  /// a tinted neutral, which shows as a coloured fringe.
  static const photoOutline = Color(0x1A000000);
  static const photoOutlineDark = Color(0x1AFFFFFF);

  /// Behind a sheet or over a photo (`scrim`, #110E2B at 55%).
  static const scrim = Color(0x8C110E2B);

  /// A floating control's shadow (#1B1740 at 18%).
  static const shadow = Color(0x2E1B1740);

  // ── Accent palette (onboarding intents, illustrations only) ─────────────
  static const violet = Color(0xFF7C3AED);
  static const pink = Color(0xFFEC4899);
  static const rose = Color(0xFFDB2777);
  static const orange = Color(0xFFFB923C);
  static const peach = Color(0xFFFDBA74);

  // ── Badge rarity: the text colour of each rarity chip (§0.3) ────────────
  static const rarityCommon = Color(0xFF5E5A7A);
  static const rarityUncommon = Color(0xFF137A4A);
  static const rarityRare = Color(0xFF1F4FBF);
  static const rarityEpic = Color(0xFFA8222D);
  static const rarityLegendary = Color(0xFF7A5600);

  // ── Legacy groups (same values, older names) ────────────────────────────

  static const ink = _Ink();
  static const ui = _UI();
  static const text = _Text();
  static const status = _Status();
  static const brand = _Brand();
}

class _Brand {
  const _Brand();

  Color get primary => AppColors.accent;
  Color get primaryBright => AppColors.accentPressed;
  Color get secondary => AppColors.textSecondary;
}

/// The old "ink" accent, now the coral accent.
class _Ink {
  const _Ink();

  Color get primary => AppColors.accent;
  Color get pressed => AppColors.accentPressed;
}

class _UI {
  const _UI();

  Color get background => AppColors.canvas;
  Color get surface => AppColors.surface;

  /// Nested cards and input fills.
  Color get surfaceMuted => AppColors.surfaceRaised;
  Color get borderHairline => AppColors.border;

  // Older dark-surface names, now mapped to the light palette.
  Color get surfaceDark => AppColors.surface;
  Color get backgroundDark => AppColors.canvas;
  Color get surfaceElevatedDark => AppColors.surfaceRaised;
  Color get borderDark => AppColors.border;
}

class _Text {
  const _Text();

  Color get primary => AppColors.textPrimary;
  Color get secondary => AppColors.textSecondary;
  Color get tertiary => AppColors.textMuted;

  /// Text on the accent fill: `onAccent`.
  Color get onInk => AppColors.onAccent;

  Color get primaryDark => AppColors.textPrimary;
  Color get secondaryDark => AppColors.textSecondary;
  Color get tertiaryDark => AppColors.textMuted;
}

class _Status {
  const _Status();

  Color get error => AppColors.error;
  Color get success => AppColors.success;
  Color get warning => AppColors.warning;
}
