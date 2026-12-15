import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// "Saved", the collection of your saved Republic posts.
class SavedRow extends StatelessWidget {
  const SavedRow({super.key});

  @override
  Widget build(BuildContext context) => _LinkRow(
        icon: Icons.bookmark_border_rounded,
        title: context.l10n.republicSaved,
        route: RouteNames.republicSaved,
      );
}

/// "My places", a row that opens the person's own Places.
class MyPlacesRow extends StatelessWidget {
  const MyPlacesRow({super.key});

  @override
  Widget build(BuildContext context) => _LinkRow(
        icon: Icons.place_outlined,
        title: context.l10n.myPlacesTitle,
        route: RouteNames.myPlaces,
      );
}

/// A collection row on the locked Saved tab (`FlowSaved`): a 56 tile with
/// the collection's icon, its name and a chevron.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String route;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: fox.sunken,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: fox.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 15,
                    color: fox.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}
