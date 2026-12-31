import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// One row of a space's More tab: an icon, a name, an optional count, and a
/// chevron. [compact] drops the chevron and the height, for two to a row.
class MoreRow extends StatelessWidget {
  const MoreRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badge,
    this.subtitle,
    this.compact = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? badge;

  /// A line under the title, such as the rank and level on the Passport row.
  final Widget? subtitle;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Container(
        constraints: BoxConstraints(minHeight: compact ? 52 : 56),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: fox.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: fox.line),
        ),
        child: Row(
          children: [
            Icon(icon, size: compact ? 20 : 22, color: fox.muted),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle(
                      color: fox.ink,
                      size: compact ? 14 : 15,
                    ),
                  ),
                  if (subtitle != null) subtitle!,
                ],
              ),
            ),
            if (badge != null)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: fox.primaryStrong,
                  borderRadius: AppRadius.brPill,
                ),
                child: Text(
                  badge!,
                  style: AppTypography.button(color: fox.onPrimary, size: 11),
                ),
              ),
            if (!compact) Icon(Icons.chevron_right_rounded, color: fox.muted),
          ],
        ),
      ),
    );
  }
}
