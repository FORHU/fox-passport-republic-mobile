import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/public_events/public_event_widgets.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The days the list can be narrowed to.
enum _When { any, week, month }

/// Free events to join (screens 10 and 14 of the public-events design):
/// public events that are paid, upcoming and have a spot left, soonest first,
/// with search, a city and a range of days (mobile#577).
class PublicEventsPage extends ConsumerStatefulWidget {
  const PublicEventsPage({super.key});

  @override
  ConsumerState<PublicEventsPage> createState() => _PublicEventsPageState();
}

class _PublicEventsPageState extends ConsumerState<PublicEventsPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  PublicEventFilters _filters = const PublicEventFilters();
  _When _when = _When.any;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Searches once typing pauses, not on every letter.
  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _filters = _filters.copyWith(query: text));
    });
  }

  void _pickWhen(_When when) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    setState(() {
      _when = when;
      _filters = switch (when) {
        _When.any => _filters.copyWith(from: () => null, to: () => null),
        _When.week => _filters.copyWith(
            from: () => start,
            to: () => start.add(const Duration(days: 6)),
          ),
        _When.month => _filters.copyWith(
            from: () => start,
            to: () => start.add(const Duration(days: 30)),
          ),
      };
    });
  }

  Future<void> _pickCity() async {
    final city = await showDialog<String>(
      context: context,
      builder: (_) => _CityDialog(initial: _filters.city),
    );
    if (city == null || !mounted) return;
    setState(() => _filters = _filters.copyWith(city: city.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = publicEventSearchProvider(_filters);
    final events = ref.watch(provider);
    final city = _filters.city.trim();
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                key: const Key('public-events-search'),
                controller: _search,
                onChanged: _onSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.publicEventsSearchHint,
                  prefixIcon: const Icon(Icons.search, semanticLabel: ''),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _Chip(
                    key: const Key('public-events-city-chip'),
                    label: city.isEmpty ? l10n.publicEventsAnyCity : city,
                    icon: Icons.place_outlined,
                    selected: city.isNotEmpty,
                    onTap: _pickCity,
                  ),
                  for (final when in _When.values) ...[
                    const SizedBox(width: 8),
                    _Chip(
                      key: Key('public-events-when-${when.name}'),
                      label: switch (when) {
                        _When.any => l10n.publicEventsAnyTime,
                        _When.week => l10n.publicEventsThisWeek,
                        _When.month => l10n.publicEventsThisMonth,
                      },
                      selected: _when == when,
                      onTap: () => _pickWhen(when),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: events.when(
                skipLoadingOnReload: true,
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
                error: (_, __) => AppStateView(
                  kind: AppStateKind.error,
                  title: l10n.publicEventsLoadError,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(provider),
                ),
                data: (list) => list.isEmpty
                    ? AppStateView(
                        kind: AppStateKind.empty,
                        icon: Icons.event_outlined,
                        title: _filters.isEmpty
                            ? l10n.publicEventsEmptyTitle
                            : l10n.publicEventsNoMatchTitle,
                        message: _filters.isEmpty
                            ? l10n.publicEventsEmptyBody
                            : l10n.publicEventsNoMatchBody,
                      )
                    : RefreshIndicator(
                        color: AppColors.accent,
                        onRefresh: () => ref.refresh(provider.future),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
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
          ],
        ),
      ),
    );
  }
}

/// Which city to show events in. Owns its text box, so the box lives as
/// long as the dialog does, closing animation included.
class _CityDialog extends StatefulWidget {
  const _CityDialog({required this.initial});

  final String initial;

  @override
  State<_CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<_CityDialog> {
  late final _city = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        l10n.publicEventsCityTitle,
        style: AppTypography.display(size: 18),
      ),
      content: TextField(
        key: const Key('public-events-city'),
        controller: _city,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: l10n.publicEventsCityHint),
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text(
            l10n.publicEventsCityAny,
            style: AppTypography.display(size: 14),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_city.text),
          child: Text(
            l10n.publicEventsCityApply,
            style: AppTypography.display(size: 14),
          ),
        ),
      ],
    );
  }
}

/// A filter chip: white when picked, outlined otherwise.
class _Chip extends StatelessWidget {
  const _Chip({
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
    final fg = selected ? AppColors.onLightSurface : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.lightSurface : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brPill,
          side: BorderSide(
            color: selected ? AppColors.lightSurface : AppColors.borderStrong,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: AppRadius.brPill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: fg, semanticLabel: ''),
                  const SizedBox(width: 6),
                ],
                Text(label, style: AppTypography.body(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
