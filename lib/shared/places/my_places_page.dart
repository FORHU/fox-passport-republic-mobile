import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/add_place_sheet.dart';
import 'package:flutter_template/shared/places/delete_place.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The person's own Places: a home, a garden or a hall they can use for a
/// request or an event. Lists, adds and deletes them (api#641); editing
/// comes later.
class MyPlacesPage extends ConsumerWidget {
  const MyPlacesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(myPlacesProvider);
    final add = PrimaryButton(
      label: l10n.placeAdd,
      icon: Icons.add_rounded,
      onPressed: () => unawaited(showAddPlaceSheet(context)),
    );
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: Text(l10n.myPlacesTitle)),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.mrPlacesFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(myPlacesProvider),
        ),
        data: (places) => places.isEmpty
            ? AppStateView(
                kind: AppStateKind.empty,
                icon: Icons.place_outlined,
                title: l10n.myPlacesEmpty,
                message: l10n.placeAddressPrivate,
                actionLabel: l10n.placeAdd,
                onAction: () => unawaited(showAddPlaceSheet(context)),
              )
            : RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () => ref.refresh(myPlacesProvider.future),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final p in places)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: AppRadius.brMd,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: AppTypography.display(size: 15),
                                  ),
                                  if (p.city != null)
                                    Text(
                                      p.city!,
                                      style: AppTypography.body(
                                        size: 13,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              key: ValueKey('place-delete-${p.id}'),
                              tooltip: l10n.placeDeleteLabel(p.name),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () => unawaited(
                                confirmDeletePlace(context, ref, p),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: async.asData?.value.isNotEmpty ?? false
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: add,
              ),
            )
          : null,
    );
  }
}
