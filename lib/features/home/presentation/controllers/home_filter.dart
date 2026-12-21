import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// A row category's id, an API category picked under More, or null for
  /// All.
  // A method, like FeedSearchNotifier.set: choosing is an action.
  // ignore: use_setters_to_change_properties
  void select(String? id) => state = id;
}

/// The category Home and its map are narrowed to (mobile#748); null is All.
/// Shared, so the map opens on what Home showed.
final homeCategoryProvider =
    NotifierProvider<HomeCategoryNotifier, String?>(HomeCategoryNotifier.new);

class HomeSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  // Trims the words as they are set, so it is a method, not a setter.
  // ignore: use_setters_to_change_properties
  void set(String words) => state = words.trim();
}

/// The words Home's search field narrows the reels to; empty for none. Home
/// is the search now: it never opens the Search page.
final homeSearchProvider =
    NotifierProvider<HomeSearchNotifier, String>(HomeSearchNotifier.new);
