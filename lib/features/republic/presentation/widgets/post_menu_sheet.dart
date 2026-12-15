import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// What the ⋯ menu of a post offers.
enum PostMenuAction { copyLink, save, share, edit, delete, hide, report, block }

/// The post's menu (`FlowRepublicMenu`): three quick buttons (Save, Copy
/// link, Share), then Edit and Delete on your own post, or Hide, Report and
/// Block on someone else's. Resolves what was chosen, or null.
Future<PostMenuAction?> showPostMenu(
  BuildContext context, {
  required bool isOwner,
  required bool saved,
  required bool canCopyLink,
  required String authorName,
}) {
  return showFoxSheet<PostMenuAction>(
    context: context,
    builder: (sheet) {
      final l10n = sheet.l10n;
      final fox = sheet.fox;
      void pick(PostMenuAction action) => Navigator.pop(sheet, action);
      Widget row(
        IconData icon,
        String label,
        PostMenuAction action, {
        bool danger = false,
      }) {
        final color = danger ? fox.danger : fox.ink;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => pick(action),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.body(
                      color: color,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Its own Material, so the rows' ink shows over the sheet's colour.
      return Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Quick(
                  icon: saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  iconColor: fox.primaryStrong,
                  label:
                      saved ? l10n.republicMenuUnsave : l10n.republicMenuSave,
                  onTap: () => pick(PostMenuAction.save),
                ),
                if (canCopyLink) ...[
                  const SizedBox(width: 8),
                  _Quick(
                    icon: Icons.link_rounded,
                    label: l10n.republicMenuCopyLink,
                    onTap: () => pick(PostMenuAction.copyLink),
                  ),
                ],
                const SizedBox(width: 8),
                _Quick(
                  icon: Icons.ios_share_rounded,
                  label: l10n.republicShare,
                  onTap: () => pick(PostMenuAction.share),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isOwner) ...[
              row(
                Icons.edit_outlined,
                l10n.republicMenuEdit,
                PostMenuAction.edit,
              ),
              row(
                Icons.delete_outline_rounded,
                l10n.republicMenuDelete,
                PostMenuAction.delete,
                danger: true,
              ),
            ] else ...[
              row(
                Icons.visibility_off_outlined,
                l10n.republicMenuHide,
                PostMenuAction.hide,
              ),
              row(
                Icons.flag_outlined,
                l10n.republicMenuReport,
                PostMenuAction.report,
                danger: true,
              ),
              row(
                Icons.block_rounded,
                l10n.republicMenuBlock(authorName),
                PostMenuAction.block,
                danger: true,
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// A quick button: icon over a short label, on `sunken`.
class _Quick extends StatelessWidget {
  const _Quick({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Expanded(
      child: Material(
        color: fox.sunken,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              children: [
                Icon(icon, color: iconColor ?? fox.ink),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 12,
                    color: fox.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
