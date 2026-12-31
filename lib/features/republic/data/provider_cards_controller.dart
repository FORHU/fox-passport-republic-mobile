import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/provider_card.dart';

/// The Foxers loaded so far, and whether there are more.
class ProviderCardsState extends Equatable {
  const ProviderCardsState({
    this.cards = const [],
    this.nextCursor,
    this.loadingMore = false,
  });

  final List<ProviderCard> cards;
  final String? nextCursor;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [cards, nextCursor, loadingMore];
}

/// Foxers with a listing and no reel yet, for Home's grid (mobile#748). The
/// key is the API categories joined by commas; empty is every category.
class ProviderCardsController extends AsyncNotifier<ProviderCardsState> {
  ProviderCardsController(this.categories);

  final String categories;

  List<String> get _list =>
      categories.isEmpty ? const [] : categories.split(',');

  @override
  Future<ProviderCardsState> build() async {
    final page = await ref
        .read(republicRepositoryProvider)
        .providerCards(categories: _list);
    return ProviderCardsState(cards: page.cards, nextCursor: page.nextCursor);
  }

  /// The next page. A failure keeps what is shown: these cards are extra,
  /// so the grid goes on with the reels alone.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(
      ProviderCardsState(
        cards: current.cards,
        nextCursor: current.nextCursor,
        loadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(republicRepositoryProvider)
          .providerCards(categories: _list, cursor: current.nextCursor);
      if (!ref.mounted) return;
      final known = {for (final c in current.cards) c.foxerId};
      state = AsyncData(
        ProviderCardsState(
          cards: [
            ...current.cards,
            for (final c in page.cards)
              if (!known.contains(c.foxerId)) c,
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } on Object {
      if (!ref.mounted) return;
      state = AsyncData(ProviderCardsState(cards: current.cards));
    }
  }
}

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final providerCardsProvider = AsyncNotifierProvider.autoDispose
    .family<ProviderCardsController, ProviderCardsState, String>(
  ProviderCardsController.new,
);
