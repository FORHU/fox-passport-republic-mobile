import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/categories/provider_categories.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Home's category row: Venues, then every Provider category with something
/// listed, busiest first. Choosing one narrows the reels below to it, on Home;
/// choosing it again shows every reel. Until the categories arrive (or if
/// they can't) it offers Venues, so the row never jumps in from nothing.
class HomeShortcuts extends ConsumerWidget {
  const HomeShortcuts({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// The chosen category, or null for all the reels.
  final String? selected;

  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final providers = providerCategories(
      ref.watch(categoriesProvider).asData?.value ?? const [],
    );
    final shown = [
      'venues',
      for (final c in providers) c.name,
      // A chosen category that has since gone still shows, so it can be
      // cleared.
      if (selected != null &&
          selected != 'venues' &&
          !providers.any((c) => c.name == selected))
        selected!,
    ];
    return SingleChildScrollView(
      key: const Key('home-shortcuts'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final category in shown)
            _Shortcut(
              key: Key('home-shortcut-$category'),
              icon: categoryIcon(category),
              label: categoryLabel(l10n, category),
              selected: category == selected,
              onTap: () => onSelect(category == selected ? null : category),
            ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected ? fox.ink : fox.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? fox.ink : fox.line,
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: 52,
                    child: Icon(
                      icon,
                      color: selected ? fox.onMedia : fox.primaryStrong,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption(
                    color: fox.ink,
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
