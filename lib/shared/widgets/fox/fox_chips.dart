import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// How a selected [FoxChip] is drawn.
enum FoxChipStyle {
  /// Ink fill, white text: Messages filters, Republic sort.
  ink,

  /// `primarySoft` fill, `primaryText`, `primarySoftBorder`: Republic
  /// sections, mode tabs.
  soft,
}

/// A pill filter chip, 36 high, with an optional count (`HANDOFF.md` §0.7).
class FoxChip extends StatelessWidget {
  const FoxChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.style = FoxChipStyle.ink,
    this.count,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final FoxChipStyle style;

  /// Drawn as a small `primaryStrong` badge after the label when above zero.
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final (fill, text, border) = !selected
        ? (fox.surface, fox.ink, fox.line)
        : style == FoxChipStyle.ink
            ? (fox.ink, fox.surface, fox.ink)
            : (fox.primarySoft, fox.primaryText, fox.primarySoftBorder);
    final count = this.count;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: fill,
        shape: StadiumBorder(side: BorderSide(color: border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: text),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: AppTypography.button(color: text, size: 13.5),
                  ),
                  if (count != null && count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      constraints:
                          const BoxConstraints(minWidth: 18, minHeight: 18),
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fox.primaryStrong,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: AppTypography.display(
                          size: 11,
                          color: fox.onPrimary,
                        ).copyWith(height: 1),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small pill in a [FoxPair]'s colours: padding 3 × 9, Space Grotesk 700 11.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.colors, this.icon});

  final String label;
  final FoxPair colors;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: colors.foreground),
            const SizedBox(width: 3),
          ],
          // Shrinks with an ellipsis in a narrow row or at large text.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.display(size: 11, color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// A role label, such as "Venue Foxer", in its role's colours from
/// `FoxColors` (for example `context.fox.roleVenue`). Foxer roles carry a
/// small star.
class RoleChip extends StatelessWidget {
  const RoleChip({
    required this.label,
    required this.colors,
    this.foxer = true,
    super.key,
  });

  final String label;
  final FoxPair colors;

  /// Shows the star: every role but Citizen.
  final bool foxer;

  @override
  Widget build(BuildContext context) => _Pill(
        label: label,
        colors: colors,
        icon: foxer ? Icons.star_rounded : null,
      );
}

/// A status label, such as "Live" or "Pending", in a status pair from
/// `FoxColors` (for example `context.fox.statusLive`).
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    required this.colors,
    this.icon,
    super.key,
  });

  final String label;
  final FoxPair colors;
  final IconData? icon;

  @override
  Widget build(BuildContext context) =>
      _Pill(label: label, colors: colors, icon: icon);
}
