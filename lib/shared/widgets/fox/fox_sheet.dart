import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Opens [builder]'s content in a [FoxSheet] over a `scrim` barrier. It opens
/// on the root navigator, so it is drawn above the floating bottom bar.
Future<T?> showFoxSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = true,
  bool showClose = false,
}) {
  final fox = context.fox;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: fox.scrim,
    showDragHandle: false,
    builder: (context) => FoxSheet(
      title: title,
      showClose: showClose,
      child: builder(context),
    ),
  );
}

/// The bottom sheet body (`HANDOFF.md` §0.7): `surface`, top radius 28,
/// a 44 × 5 `line` drag handle, padding 16 at the sides and 28 below.
class FoxSheet extends StatelessWidget {
  const FoxSheet({
    required this.child,
    this.title,
    this.showClose = false,
    super.key,
  });

  final Widget child;
  final String? title;

  /// A round close button at the right of the title.
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final title = this.title;
    return Container(
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        boxShadow: AppEffects.sheetShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: fox.line,
                    borderRadius: AppRadius.brPill,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (title != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.sheetTitle(color: fox.ink),
                      ),
                    ),
                    if (showClose)
                      Material(
                        color: fox.primarySoft,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          key: const Key('fox-sheet-close'),
                          icon: Icon(Icons.close_rounded, color: fox.ink),
                          tooltip: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of a [FoxPopoverMenu].
class FoxMenuItem {
  const FoxMenuItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.destructive = false,
  });

  final String label;

  /// A second, muted line, such as "Still shows in your inbox".
  final String? subtitle;
  final VoidCallback onTap;
  final IconData? icon;

  /// Drawn in `danger`: Delete, Report, Block.
  final bool destructive;
}

/// A floating menu card (`HANDOFF.md` §0.7): `surface`, radius 18,
/// `popoverShadow`, rows 52 high with an optional 36 icon circle in `ground`.
/// The caller places it (in an overlay or a stack).
class FoxPopoverMenu extends StatelessWidget {
  const FoxPopoverMenu({required this.items, this.width = 240, super.key});

  final List<FoxMenuItem> items;
  final double width;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppEffects.popoverShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) Divider(height: 1, color: fox.line),
              _MenuRow(item: items[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final FoxMenuItem item;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final color = item.destructive ? fox.danger : fox.ink;
    final icon = item.icon;
    return InkWell(
      onTap: item.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: fox.ground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      style: AppTypography.cardTitle(color: color, size: 14.5),
                    ),
                    if (item.subtitle != null)
                      Text(
                        item.subtitle!,
                        style: AppTypography.caption(color: fox.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
