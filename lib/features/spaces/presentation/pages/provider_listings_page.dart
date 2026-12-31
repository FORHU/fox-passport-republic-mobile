import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_filters.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/provider_listing_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// What a provider lists: gear in the Gear space, services (and performances)
/// in the Services space.
class ProviderListingsPage extends ConsumerStatefulWidget {
  const ProviderListingsPage({required this.kind, super.key});

  final ProviderKind kind;

  @override
  ConsumerState<ProviderListingsPage> createState() =>
      _ProviderListingsPageState();
}

class _ProviderListingsPageState extends ConsumerState<ProviderListingsPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _group;

  /// What the person just asked each switch to be, until the API answers.
  final _asked = <String, bool>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Turns an approved listing on or off. Turning off asks first, because
  /// Event Foxers who use it in a package are told. A failed call puts the
  /// switch back and says so.
  Future<void> _switch(SpaceListing listing, {required bool on}) async {
    final l10n = context.l10n;
    final fox = context.fox;
    if (!on) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: fox.surface,
          title: Text(l10n.providerPauseTitle(listing.name)),
          content: Text(l10n.providerPauseBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l10n.providerPauseKeep),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              style: TextButton.styleFrom(foregroundColor: fox.danger),
              child: Text(l10n.providerPauseConfirm),
            ),
          ],
        ),
      );
      if (!(ok ?? false) || !mounted) return;
    }
    setState(() => _asked[listing.id] = on);
    try {
      await ref
          .read(spacesRepositoryProvider)
          .setListingStatus(widget.kind, listing.id, on: on);
      ref.invalidate(
        widget.kind.isGear ? myAssetsProvider : myServicesProvider,
      );
    } on Object {
      if (mounted) showTopToast(context, l10n.providerSwitchFailed);
    } finally {
      if (mounted) setState(() => _asked.remove(listing.id));
    }
  }

  Future<void> _showActions(SpaceListing listing) async {
    final l10n = context.l10n;
    final edit = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.fox.surface,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(listing.name, style: AppTypography.display(size: 18)),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.providerListingEdit),
                onTap: () => Navigator.of(sheet).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if ((edit ?? false) && mounted) {
      unawaited(context.push(widget.kind.studioFor(listing.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final roles = ref.watch(heldRolesProvider);
    final gear = widget.kind.isGear;
    final provider = gear ? myAssetsProvider : myServicesProvider;
    final items = ref.watch(provider);

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: SpaceHeaderBar(
        title: listingsLabel(l10n, widget.kind, roles: roles),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Spaces keep their tabs alive side by side (mobile#581).
        heroTag: 'fab-${widget.kind.name}-listings',
        onPressed: () => unawaited(context.push(widget.kind.studio)),
        backgroundColor: fox.primaryStrong,
        foregroundColor: fox.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.providerAdd),
      ),
      body: Column(
        children: [
          Expanded(
            child: items.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: fox.primaryStrong),
              ),
              error: (_, __) => AppStateView(
                kind: AppStateKind.error,
                title: l10n.apiLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(provider),
              ),
              data: (all) {
                final counts = <String, int>{};
                for (final v in all) {
                  counts[v.group] = (counts[v.group] ?? 0) + 1;
                }
                final group = counts.containsKey(_group) ? _group : null;
                final shown = [
                  for (final v in all)
                    if ((group == null || v.group == group) &&
                        v.matches(_query))
                      v,
                ];
                return Column(
                  children: [
                    if (all.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: ListingSearchField(
                          controller: _search,
                          hint: l10n.providerSearchHint,
                          onChanged: (v) => setState(() => _query = v),
                          onClear: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ),
                      ListingFilterBar(
                        counts: counts,
                        total: all.length,
                        selected: group,
                        onSelected: (g) => setState(() => _group = g),
                      ),
                    ],
                    Expanded(
                      child: RefreshIndicator(
                        color: fox.primaryStrong,
                        backgroundColor: fox.surface,
                        onRefresh: () => ref.refresh(provider.future),
                        child: shown.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 40,
                                      horizontal: 16,
                                    ),
                                    child: Text(
                                      all.isEmpty
                                          ? (gear
                                              ? l10n.providerEmptyGear
                                              : l10n.providerEmptyServices)
                                          : l10n.venuesNoMatch,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(
                                        color: fox.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 96),
                                itemCount: shown.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final item = shown[i];
                                  final switchable =
                                      canSwitchListing(item.status);
                                  final asked = _asked[item.id];
                                  return ProviderListingCard(
                                    listing: item,
                                    kind: widget.kind,
                                    onTap: () => unawaited(_showActions(item)),
                                    on: asked ??
                                        (item.status == 'available' ||
                                            item.status == 'reserved'),
                                    busy: asked != null,
                                    onChanged: switchable
                                        ? (v) => unawaited(
                                              _switch(item, on: v),
                                            )
                                        : null,
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
