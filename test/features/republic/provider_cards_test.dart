import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/provider_card.dart';
import 'package:flutter_template/features/republic/presentation/widgets/home_video_grid.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#748: Foxers with a listing and no reel show on Home among the
/// reels.
Post _video(String id) => Post(
      id: id,
      author: const PostAuthor(id: 'u', name: 'U'),
      content: id,
      createdAt: DateTime(2026, 12),
      mediaUrls: ['https://cdn.test/$id.mov'],
    );

ProviderCard _card(String id) => ProviderCard(
      foxerId: id,
      foxerName: id,
      kind: CatalogKind.services,
      listingId: 'l-$id',
      listingName: id,
      category: 'photography',
    );

List<String> _ids(List<Object> tiles) => [
      for (final t in tiles)
        if (t is Post) t.id else (t as ProviderCard).foxerId,
    ];

void main() {
  group('HomeVideoGrid.mix', () {
    final videos = [for (var i = 1; i <= 7; i++) _video('v$i')];
    final cards = [_card('a'), _card('b'), _card('c'), _card('d')];

    test('one Foxer after every three reels, the rest at the end', () {
      expect(_ids(HomeVideoGrid.mix(videos, cards, videosDone: true)), [
        'v1', 'v2', 'v3', 'a', //
        'v4', 'v5', 'v6', 'b', //
        'v7', 'c', 'd',
      ]);
    });

    test('keeps the rest back while more reels may come', () {
      expect(_ids(HomeVideoGrid.mix(videos, cards, videosDone: false)), [
        'v1', 'v2', 'v3', 'a', //
        'v4', 'v5', 'v6', 'b', //
        'v7',
      ]);
    });

    test('only Foxers when there are no reels', () {
      expect(
        _ids(HomeVideoGrid.mix(const [], cards, videosDone: true)),
        ['a', 'b', 'c', 'd'],
      );
    });

    test('only reels when there are no Foxers', () {
      final four = videos.take(4).toList();
      expect(
        _ids(HomeVideoGrid.mix(four, const [], videosDone: true)),
        ['v1', 'v2', 'v3', 'v4'],
      );
    });
  });

  group('ProviderCard.fromJson', () {
    test('reads a card from GET /feed/providers', () {
      final card = ProviderCard.fromJson({
        'foxer': {
          'id': 'u1',
          'name': 'Lens & Light',
          'image': 'https://cdn.test/me.jpg',
          'city': 'Makati',
        },
        'listing': {
          'kind': 'asset',
          'id': 'a1',
          'name': 'Par cans',
          'category': 'lighting',
          'city': null,
          'price': '500.00',
          'billingRate': 'daily',
          'imageUrl': null,
        },
      })!;
      expect(card.kind, CatalogKind.gear);
      expect(card.photoUrl, 'https://cdn.test/me.jpg');
      expect(card.city, 'Makati');
      expect(card.price, 500);

      final item = card.toCatalogItem();
      expect(item.id, 'a1');
      expect(item.kind, CatalogKind.gear);
      expect(item.title, 'Par cans');
      expect(item.billingRate, 'daily');
      expect(item.host, 'Lens & Light');
    });

    test('the listing photo comes first', () {
      final card = ProviderCard.fromJson({
        'foxer': {'id': 'u1', 'name': 'A', 'image': 'https://cdn.test/me.jpg'},
        'listing': {
          'kind': 'venue',
          'id': 'v1',
          'name': 'Hall',
          'category': 'venues',
          'imageUrl': 'https://cdn.test/hall.jpg',
        },
      })!;
      expect(card.kind, CatalogKind.venues);
      expect(card.photoUrl, 'https://cdn.test/hall.jpg');
    });

    test('is null for something it cannot read', () {
      expect(ProviderCard.fromJson({'foxer': 'x'}), isNull);
      expect(
        ProviderCard.fromJson({
          'foxer': {'id': 'u1'},
          'listing': {'kind': 'boat', 'id': 'b1'},
        }),
        isNull,
      );
    });
  });

  group('homeCardsKey', () {
    test('every category on the plain feed', () {
      expect(homeCardsKey(null), '');
    });

    test("a category's API names", () {
      expect(
        homeCardsKey(homeFeedTab(categories: ['photography', 'videography'])),
        'photography,videography',
      );
    });

    test('none while words are searched', () {
      expect(homeCardsKey(homeFeedTab(search: 'lights')), isNull);
      expect(
        homeCardsKey(homeFeedTab(categories: ['dj'], search: 'lights')),
        isNull,
      );
    });

    test('none for other feeds', () {
      expect(RepublicRepository.homeTabCategories('community'), isNull);
    });
  });
}
