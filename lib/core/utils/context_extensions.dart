import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';

extension L10nExtension on BuildContext {
  /// Provides clean, non-nullable access to AppLocalizations.
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension FoxColorsExtension on BuildContext {
  /// The Night out colour tokens of the current theme (`HANDOFF.md` Phase 0).
  /// Falls back to the light set under a theme built without them (tests).
  FoxColors get fox => Theme.of(this).extension<FoxColors>() ?? FoxColors.light;
}
