import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The look of a [FoxIconButton] (`HANDOFF.md` §0.7).
enum FoxIconButtonVariant {
  /// `surface` fill, 1 px `line` border, `ink` icon.
  standard,

  /// `primaryStrong` fill, white icon: the red **+** / compose button.
  filledPrimary,

  /// Glass over photos and video: `glassOnMedia`, white icon.
  onMedia,

  /// No border, `floatShadow`: round buttons on maps.
  floating,
}

/// A round icon button, drawn at [size] (40 in headers, else 44) with a tap
/// area of at least 44 × 44. [tooltip] is also its screen-reader label.
class FoxIconButton extends StatelessWidget {
  const FoxIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = FoxIconButtonVariant.standard,
    this.size = 44,
    this.iconSize = 20,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final FoxIconButtonVariant variant;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final (fill, iconColor, border, shadow) = switch (variant) {
      FoxIconButtonVariant.standard => (fox.surface, fox.ink, fox.line, null),
      FoxIconButtonVariant.filledPrimary => (
          fox.primaryStrong,
          fox.onPrimary,
          null,
          null,
        ),
      FoxIconButtonVariant.onMedia => (
          fox.glassOnMedia,
          fox.onMedia,
          fox.glassOnMediaBorder,
          null,
        ),
      FoxIconButtonVariant.floating => (
          fox.surface,
          fox.ink,
          null,
          AppEffects.floatShadow,
        ),
    };
    final target = size < 44 ? 44.0 : size;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        excludeSemantics: true,
        onTap: onPressed,
        child: InkResponse(
          onTap: onPressed,
          radius: target / 2,
          child: SizedBox.square(
            dimension: target,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: border == null ? null : Border.all(color: border),
                  boxShadow: shadow,
                ),
                child: Icon(icon, size: iconSize, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The look of a [FoxButton].
enum FoxButtonVariant {
  /// `primaryStrong` fill, white text.
  primary,

  /// `surface` fill, 1 px `line` border, `ink` text.
  secondary,

  /// `danger` fill, white text.
  danger,

  /// `danger` text on a `line` outline: Decline.
  dangerOutline,
}

/// A text button, optionally with a leading icon (`HANDOFF.md` §0.7).
///
/// [height] is 40, 44, 48 or 52. [pill] is the shape of main page actions;
/// turn it off for paired buttons inside cards (radius 12).
class FoxButton extends StatelessWidget {
  const FoxButton({
    required this.label,
    required this.onPressed,
    this.variant = FoxButtonVariant.primary,
    this.icon,
    this.height = 48,
    this.pill = true,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final FoxButtonVariant variant;
  final IconData? icon;
  final double height;
  final bool pill;

  /// Fills the width it is given.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final (fill, text, border) = switch (variant) {
      FoxButtonVariant.primary => (fox.primaryStrong, fox.onPrimary, null),
      FoxButtonVariant.secondary => (fox.surface, fox.ink, fox.line),
      FoxButtonVariant.danger => (fox.danger, fox.onPrimary, null),
      FoxButtonVariant.dangerOutline => (fox.surface, fox.danger, fox.line),
    };
    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(fill),
      foregroundColor: WidgetStatePropertyAll(text),
      overlayColor: WidgetStatePropertyAll(text.withValues(alpha: 0.08)),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: pill ? AppRadius.brPill : AppRadius.brSm,
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        AppTypography.button(color: text, size: height >= 52 ? 16 : 15),
      ),
    );
    final button = Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: TextButton(
        onPressed: onPressed,
        style: style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
