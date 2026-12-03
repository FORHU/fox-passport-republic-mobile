import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/public_events/public_event_widgets.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Free events to join (screens 10 and 14 of the public-events design):
/// public events that are paid, upcoming and have a spot left, soonest first.
class PublicEventsPage extends ConsumerWidget {
  const PublicEventsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final events = ref.watch(publicEventsProvider);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        centerTitle: false,
        title: Text(
          l10n.publicEventsTitle,
          style: AppTypography.display(size: 20),
        ),
      ),
      body: SafeArea(
        child: events.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (_, __) => AppStateView(
            kind: AppStateKind.error,
            title: l10n.publicEventsLoadError,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(publicEventsProvider),
          ),
          data: (list) => list.isEmpty
              ? AppStateView(
                  kind: AppStateKind.empty,
                  icon: Icons.event_outlined,
                  title: l10n.publicEventsEmptyTitle,
                  message: l10n.publicEventsEmptyBody,
                )
              : RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => ref.refresh(publicEventsProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => PublicEventTile(
                      event: list[i],
                      onTap: () => unawaited(
                        context.push(RouteNames.publicEvent(list[i].id)),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
