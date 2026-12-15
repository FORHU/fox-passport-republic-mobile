import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';

/// Asks whether to delete [place] and, if the person agrees, deletes it
/// (api#641). An unused place goes with its address; one that something uses
/// is only archived, and the toast says which. Resolves to true when it left
/// the list.
Future<bool> confirmDeletePlace(
  BuildContext context,
  WidgetRef ref,
  MyPlace place,
) async {
  final l10n = context.l10n;
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.placeDeleteTitle(place.name)),
      content: Text(l10n.placeDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.placeDeleteKeep),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            l10n.placeDelete,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return false;

  try {
    final removed = await ref.read(placesRepositoryProvider).delete(place.id);
    ref.invalidate(myPlacesProvider);
    if (context.mounted) {
      showTopToast(
        context,
        removed
            ? l10n.placeDeleted(place.name)
            : l10n.placeArchived(place.name),
      );
    }
    return true;
  } on Object catch (e) {
    if (context.mounted) {
      showTopToast(
        context,
        e is AppException ? e.message : l10n.placeDeleteFailed,
      );
    }
    return false;
  }
}
