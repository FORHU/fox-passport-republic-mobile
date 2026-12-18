import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Home's "book directly" row: Venues, the busiest Provider categories, and
/// More. Round icons, so it reads as places to go rather than a filter on the
/// reels below. Until the categories arrive (or if they can't) it offers
/// Venues and More, so the row never jumps in from nothing.
class HomeShortcuts extends ConsumerWidget {
  const HomeShortcuts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Venues and the four busiest Provider categories, then More.
    final rows = singleBookings(ref.watch(categoriesProvider).asData?.value);
    final shown = rows.isEmpty
        ? const [
            SingleBooking(
              category: 'venues',
              kind: CatalogKind.venues,
              count: 0,
            ),
          ]
        : rows;
    return SingleChildScrollView(
      key: const Key('home-shortcuts'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in shown)
            _Shortcut(
              key: Key('home-shortcut-${r.category}'),
              icon: categoryIcon(r.category),
              label: categoryLabel(l10n, r.category),
              onTap: () => unawaited(
                context.push(
                  r.kind == CatalogKind.venues
                      ? RouteNames.searchFor(CatalogKind.venues.name)
                      : RouteNames.searchFor('providers', category: r.category),
                ),
              ),
            ),
          _Shortcut(
            key: const Key('home-shortcut-more'),
            icon: Icons.apps_rounded,
            label: l10n.homeShortcutMore,
            onTap: () => unawaited(context.push(RouteNames.allCategories)),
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
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: true,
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
                    color: fox.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: fox.line),
                  ),
                  child: SizedBox.square(
                    dimension: 52,
                    child: Icon(icon, color: fox.primaryStrong, size: 24),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption(color: fox.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
