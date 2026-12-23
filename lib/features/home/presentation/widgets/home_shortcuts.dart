import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The words for a category in Home's row: a row category's own, or the
/// API category's.
String homeCategoryLabel(AppLocalizations l10n, String id) => switch (id) {
      'events' => l10n.homeCategoryEvents,
      'photo_video' => l10n.homeCategoryPhotoVideo,
      'sound' => l10n.homeCategorySound,
      'lights' => l10n.homeCategoryLights,
      'host_dj' => l10n.homeCategoryHostDj,
      'decor' => l10n.homeCategoryDecor,
      _ => categoryLabel(l10n, id),
    };

IconData homeCategoryIcon(String id) => switch (id) {
      'events' => Icons.celebration_outlined,
      'photo_video' => Icons.photo_camera_outlined,
      'sound' => Icons.speaker_outlined,
      'lights' => Icons.lightbulb_outline_rounded,
      'host_dj' => Icons.mic_none_rounded,
      'decor' => Icons.local_florist_outlined,
      _ => categoryIcon(id),
    };

/// Home's category row (mobile#748): All, what an event needs most, and
/// More for the rest. Choosing one narrows Home's reels, and its map's pins,
/// to that category's Foxers; it never opens Search. Home and the map share
/// the choice.
class HomeShortcuts extends ConsumerWidget {
  const HomeShortcuts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(homeCategoryProvider);
    final select = ref.read(homeCategoryProvider.notifier).select;
    final inRow = {for (final c in homeCategories) c.id};
    final ids = [
      for (final c in homeCategories) c.id,
      // One picked under More joins the row, chosen.
      if (selected != null && !inRow.contains(selected)) selected,
    ];
    return SingleChildScrollView(
      key: const Key('home-shortcuts'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Shortcut(
            key: const Key('home-shortcut-all'),
            icon: Icons.grid_view_rounded,
            label: l10n.homeCategoryAll,
            selected: selected == null,
            onTap: () => select(null),
          ),
          for (final id in ids)
            _Shortcut(
              key: Key('home-shortcut-$id'),
              icon: homeCategoryIcon(id),
              label: homeCategoryLabel(l10n, id),
              selected: id == selected,
              onTap: () => select(id),
            ),
          _Shortcut(
            key: const Key('home-shortcut-more'),
            icon: Icons.more_horiz_rounded,
            label: l10n.homeShortcutMore,
            selected: false,
            onTap: () => unawaited(
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                backgroundColor: context.fox.surface,
                builder: (_) => const HomeMoreSheet(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every other Provider category with something listed. Picking one narrows
/// Home to it and closes the sheet.
/// The words over a group in the More sheet.
String homeMoreGroupLabel(AppLocalizations l10n, String id) => switch (id) {
      'food' => l10n.homeMoreGroupFood,
      'look' => l10n.homeMoreGroupLook,
      'stage' => l10n.homeMoreGroupStage,
      'talent' => l10n.homeMoreGroupTalent,
      'coverage' => l10n.homeMoreGroupCoverage,
      'team' => l10n.homeMoreGroupTeam,
      _ => l10n.homeMoreGroupOther,
    };

/// Every category the row does not cover, under headings, listed or not
/// (mobile#748). Picking one narrows Home to it and closes the sheet.
///
/// With [withTop] (the map's Category button), it is every category: All
/// and the row's own first, then the rest under their headings.
class HomeMoreSheet extends ConsumerWidget {
  const HomeMoreSheet({this.withTop = false, super.key});

  final bool withTop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final groups = homeMoreSheetGroups(
      ref.watch(categoriesProvider).asData?.value ?? const [],
    );
    final selected = ref.watch(homeCategoryProvider);
    void pick(String? id) {
      ref.read(homeCategoryProvider.notifier).select(id);
      Navigator.of(context).pop();
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      withTop
                          ? l10n.homeMapCategoriesTitle
                          : l10n.homeMoreTitle,
                      style: AppTypography.display(size: 20),
                    ),
                  ),
                  IconButton(
                    key: const Key('home-more-close'),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      side: BorderSide(color: fox.line),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, size: 18, color: fox.ink),
                  ),
                ],
              ),
              if (withTop) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Text(
                    l10n.homeMapCategoriesTop.toUpperCase(),
                    style: AppTypography.eyebrow(color: fox.muted),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FoxChip(
                      key: const Key('home-category-all'),
                      icon: Icons.grid_view_rounded,
                      label: l10n.homeCategoryAll,
                      selected: selected == null,
                      onTap: () => pick(null),
                    ),
                    for (final c in homeCategories)
                      FoxChip(
                        key: Key('home-category-${c.id}'),
                        icon: homeCategoryIcon(c.id),
                        label: homeCategoryLabel(l10n, c.id),
                        selected: c.id == selected,
                        onTap: () => pick(c.id),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 4),
                Text(
                  l10n.homeMoreHint,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
              ],
              for (final g in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(
                    homeMoreGroupLabel(l10n, g.id).toUpperCase(),
                    key: Key('home-more-group-${g.id}'),
                    style: AppTypography.eyebrow(color: fox.muted),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in g.categories)
                      FoxChip(
                        key: Key('home-more-$name'),
                        label: categoryLabel(l10n, name),
                        selected: name == selected,
                        onTap: () => pick(name),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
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
                  style: AppTypography.caption(color: fox.ink).copyWith(
                    fontWeight: selected ? FontWeight.w700 : null,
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
