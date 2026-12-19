import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';

/// The API's gear (asset) categories; every other Provider category is a
/// service. People see one list of Provider categories, but gear and services
/// are read from different endpoints.
const Set<String> gearCategories = {
  'furnitures',
  'sound_system',
  'decorations',
  'equipment',
  'lighting',
  'led_screens',
  'stage_truss',
  'special_effects',
  'tents',
  'linens_tableware',
  'generators_power',
  'backdrops_props',
  'gowns_suits',
};

/// Which listing kind holds [category].
CatalogKind providerKindFor(String category) =>
    gearCategories.contains(category) ? CatalogKind.gear : CatalogKind.services;

/// Provider categories with something listed, busiest first. Occasions and
/// venue-only categories are left out.
List<CategorySummary> providerCategories(List<CategorySummary> all) => [
      for (final c in all)
        if (Occasion.fromName(c.name) == null && c.services + c.assets > 0) c,
    ]..sort((a, b) {
        final byCount =
            (b.services + b.assets).compareTo(a.services + a.assets);
        return byCount != 0 ? byCount : a.name.compareTo(b.name);
      });

/// All, then one chip per Provider category. Shows only All while the list
/// loads or when it cannot, since All works without it.
class ProviderCategoryChips extends ConsumerWidget {
  const ProviderCategoryChips({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final list = providerCategories(
      ref.watch(categoriesProvider).asData?.value ?? const [],
    );
    // A category from a link that has nothing listed yet still shows, chosen.
    final names = [
      for (final c in list) c.name,
      if (value != null && !list.any((c) => c.name == value)) value!,
    ];
    return SizedBox(
      height: 52,
      child: ListView(
        key: const Key('provider-category-chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(l10n.homeGridAll),
              selected: value == null,
              onSelected: (_) => onChanged(null),
            ),
          ),
          for (final name in names)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                key: Key('provider-category-$name'),
                avatar: Icon(categoryIcon(name), size: 16),
                label: Text(categoryLabel(l10n, name)),
                selected: name == value,
                // Tap the chosen chip again to go back to All.
                onSelected: (on) => onChanged(on ? name : null),
              ),
            ),
        ],
      ),
    );
  }
}
