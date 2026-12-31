import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One search the person ran, or one we suggest.
@immutable
class SearchSuggestion {
  const SearchSuggestion({
    required this.query,
    required this.kind,
    this.reason,
    this.route,
  });

  final String query;
  final CatalogKind kind;

  /// Why we suggest it ("Popular near you"); null on a recent search.
  final String? reason;

  /// A page opened instead of a search (the free events list), or null.
  final String? route;

  @override
  bool operator ==(Object other) =>
      other is SearchSuggestion && other.query == query && other.kind == kind;

  @override
  int get hashCode => Object.hash(query, kind);
}

/// The signed-in account's last searches on this phone, newest first. They
/// are cleared at sign-out (`StorageService.clearSession`), and the list is
/// read again when the account changes, so the next person never sees them
/// (mobile#804).
class RecentSearches extends Notifier<List<SearchSuggestion>> {
  static const _key = 'search_recent_v1';
  static const max = 6;

  SharedPreferences? get _prefs {
    try {
      return ref.read(sharedPreferencesProvider);
    } on Object {
      // Widget tests that don't set up storage keep recents in memory.
      return null;
    }
  }

  @override
  List<SearchSuggestion> build() {
    try {
      ref.watch(currentUserIdProvider);
    } on Object {
      // Widget tests without storage have no account either.
    }
    return [
      for (final entry in _prefs?.getStringList(_key) ?? const <String>[])
        if (entry.indexOf('|') case final i when i > 0)
          SearchSuggestion(
            kind: CatalogKind.fromParam(entry.substring(0, i)),
            query: entry.substring(i + 1),
          ),
    ];
  }

  void add(SearchSuggestion search) {
    if (search.query.trim().isEmpty) return;
    final next = [
      SearchSuggestion(query: search.query.trim(), kind: search.kind),
      ...state.where((s) => s != search),
    ].take(max).toList();
    state = next;
    if (_prefs case final prefs?) {
      unawaited(
        prefs.setStringList(_key, [
          for (final s in next) '${s.kind.name}|${s.query}',
        ]),
      );
    }
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearches, List<SearchSuggestion>>(
  RecentSearches.new,
);

/// What we suggest under Recent. [freeEvents] adds the row that opens the
/// free events list (mobile#792), while public events are on.
// TODO(api): replace with a search-suggestions endpoint
// (GET /api/v1/search/suggestions?area=); none exists yet, so the list is
// static and localised.
List<SearchSuggestion> searchRecommendations(
  AppLocalizations l10n, {
  bool freeEvents = false,
}) =>
    [
      SearchSuggestion(
        query: l10n.searchSuggestRooftop,
        reason: l10n.searchSuggestPopular,
        kind: CatalogKind.events,
      ),
      SearchSuggestion(
        query: l10n.searchSuggestAcoustic,
        reason: l10n.searchSuggestTonight,
        kind: CatalogKind.events,
      ),
      SearchSuggestion(
        query: l10n.searchSuggestGardenVenues,
        reason: l10n.searchSuggestGroups,
        kind: CatalogKind.venues,
      ),
      if (freeEvents)
        SearchSuggestion(
          query: l10n.searchSuggestFreeEvents,
          reason: l10n.searchSuggestFreeEntry,
          kind: CatalogKind.events,
          route: RouteNames.publicEvents,
        ),
    ];
