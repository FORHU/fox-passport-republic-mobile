import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/commission_tile.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_filters.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/package_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The Event space's Events tab: every event the person runs, with a search
/// and status filters for finding one among many. Tapping an event opens its
/// page. [initialGroup] opens it on one status group (the Overview links
/// "2 events are in review" here).
class EventsPage extends ConsumerStatefulWidget {
  const EventsPage({this.initialGroup, super.key});

  final String? initialGroup;

  @override
  ConsumerState<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends ConsumerState<EventsPage> {
  final _search = TextEditingController();
  String _query = '';

  /// The status group being shown; null shows them all.
  late String? _group = widget.initialGroup;

  @override
  void didUpdateWidget(EventsPage old) {
    super.didUpdateWidget(old);
    // Opened again on another group, from the Overview.
    if (old.initialGroup != widget.initialGroup) {
      _group = widget.initialGroup;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// What can be done with an event: edit it, or see the page guests see.
  Future<void> _openEvent(BuildContext context, SpaceListing event) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.fox.surface,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                event.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: Text(l10n.pkgSeeStatus),
              onTap: () {
                Navigator.of(sheet).pop();
                unawaited(context.push(RouteNames.packageStatus(event.id)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.esEditEvent),
              onTap: () {
                Navigator.of(sheet).pop();
                unawaited(
                  context.push(RouteNames.spaceEventStudioEdit(event.id)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.open_in_new_rounded),
              title: Text(l10n.esViewPublic),
              onTap: () {
                Navigator.of(sheet).pop();
                unawaited(
                  context.push(
                    RouteNames.eventDetail,
                    extra: CatalogItem(
                      id: event.id,
                      kind: CatalogKind.events,
                      title: event.name,
                      city: event.city,
                      imageUrl: event.imageUrl,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final events = ref.watch(myEventsProvider);
    final commission = ref.watch(commissionPctProvider).asData?.value;

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: const SpaceHeaderBar(),
      body: events.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(myEventsProvider),
        ),
        data: (all) {
          // A filter for a group that has since emptied must not hide
          // everything.
          final counts = <String, int>{};
          for (final e in all) {
            counts[e.group] = (counts[e.group] ?? 0) + 1;
          }
          final group = counts.containsKey(_group) ? _group : null;
          final shown = [
            for (final e in all)
              if ((group == null || e.group == group) && e.matches(_query)) e,
          ];

          return RefreshIndicator(
            color: fox.primaryStrong,
            backgroundColor: fox.surface,
            onRefresh: () async {
              ref.invalidate(myEventsProvider);
              try {
                await ref.read(myEventsProvider.future);
              } on Object {
                // The page shows its own error state with a retry.
              }
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        l10n.spaceTabEvents,
                        style: AppTypography.screenTitle(color: fox.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.eventsSubtitle,
                        style: AppTypography.body(size: 13, color: fox.muted),
                      ),
                    ]),
                  ),
                ),
                if (commission != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: CommissionTile(pct: commission),
                    ),
                  ),
                if (all.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ListingFilterBar(
                        counts: counts,
                        total: all.length,
                        selected: group,
                        onSelected: (g) => setState(() => _group = g),
                      ),
                    ),
                  ),
                // Search is for finding one among many, so a short list has
                // none.
                if (all.length > 5)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: ListingSearchField(
                        controller: _search,
                        hint: l10n.eventsSearchHint,
                        onChanged: (v) => setState(() => _query = v),
                        onClear: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                    ),
                  ),
                if (shown.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 32,
                        horizontal: 16,
                      ),
                      child: Text(
                        all.isEmpty
                            ? l10n.listingsEventsEmpty
                            : l10n.eventsNoMatch,
                        textAlign: TextAlign.center,
                        style: AppTypography.body(color: fox.muted),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverList.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        return PackageCard(
                          listing: shown[i],
                          commissionPct: commission,
                          onTap: () => _openEvent(context, shown[i]),
                        );
                      },
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                  sliver: SliverToBoxAdapter(
                    child: FoxButton(
                      label: l10n.eventsNewPackage,
                      icon: Icons.add_rounded,
                      expand: true,
                      onPressed: () =>
                          context.push(RouteNames.spaceEventStudio),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
