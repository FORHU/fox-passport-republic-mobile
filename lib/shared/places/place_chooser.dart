import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/add_place_sheet.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "Name, City", how a Place is shown to everyone. Its address stays private.
String placeLabel(String name, String? city) =>
    [name, if (city != null && city.isNotEmpty) city].join(', ');

/// The person's Places as chips, with one to add a Place. A new Place is
/// chosen as soon as it is saved.
class PlaceChooser extends ConsumerWidget {
  const PlaceChooser({required this.selected, required this.onPick, super.key});

  final String? selected;
  final ValueChanged<MyPlace> onPick;

  Future<void> _add(BuildContext context) async {
    final place = await showAddPlaceSheet(context);
    if (place != null && place.id.isNotEmpty) onPick(place);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(myPlacesProvider);
    Widget note(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(text, style: AppTypography.body(size: 13)),
        );
    final add = PlaceChip(
      label: l10n.placeAdd,
      icon: Icons.add_location_alt_outlined,
      selected: false,
      onTap: () => _add(context),
    );
    return async.when(
      loading: () => const LinearProgressIndicator(color: AppColors.accent),
      error: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          note(l10n.mrPlacesFailed),
          TextButton(
            onPressed: () => ref.invalidate(myPlacesProvider),
            child: Text(l10n.retry),
          ),
        ],
      ),
      data: (places) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (places.isEmpty) note(l10n.mrNoPlaces),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in places)
                PlaceChip(
                  label: placeLabel(p.name, p.city),
                  selected: selected == p.id,
                  onTap: () => onPick(p),
                ),
              add,
            ],
          ),
        ],
      ),
    );
  }
}

class PlaceChip extends StatelessWidget {
  const PlaceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brPill,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.accentTintBg : Colors.transparent,
            borderRadius: AppRadius.brPill,
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.borderStrong,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTypography.body(
                  size: 13,
                  color: color,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
