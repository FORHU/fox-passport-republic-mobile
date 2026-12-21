import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/home_video_grid.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#748: Home's category row keeps the reels about that category.

Map<String, dynamic> _json({Object? event}) => {
      'id': 'p1',
      'author': {'id': 'u1', 'name': 'Ada'},
      'content': 'Rooftop golden hour',
      'mediaUrls': ['https://cdn.test/p1.mov'],
      if (event != null) 'event': event,
    };

Post _listing(CatalogKind kind, String? category) => Post(
      id: 'p2',
      author: const PostAuthor(id: 'u1', name: 'Ada'),
      content: 'Our booth',
      createdAt: DateTime(2026, 12),
      mediaUrls: const ['https://cdn.test/p2.mov'],
      listing: CatalogItem(
        id: 'l1',
        kind: kind,
        title: 'Listing',
        category: category,
      ),
    );

void main() {
  test("reads the categories of a reel's package (api#868)", () {
    final post = Post.fromJson(
      _json(
        event: {
          'id': 'e1',
          'templateId': 'pkg-1',
          'categories': ['venues', 'photography', '', 7, null],
        },
      ),
    );
    expect(post.packageCategories, ['venues', 'photography']);
    expect(Post.fromJson(_json()).packageCategories, isEmpty);
    expect(
      Post.fromJson(_json(event: {'id': 'e1'})).packageCategories,
      isEmpty,
    );
  });

  test('a reel is about what its package contains', () {
    final post = Post.fromJson(
      _json(
        event: {
          'id': 'e1',
          'categories': ['venues', 'photography'],
        },
      ),
    );
    expect(HomeVideoGrid.isAbout(post, 'venues'), isTrue);
    expect(HomeVideoGrid.isAbout(post, 'photography'), isTrue);
    expect(HomeVideoGrid.isAbout(post, 'dj'), isFalse);
  });

  test("a listing's reel is about that listing's category", () {
    expect(
      HomeVideoGrid.isAbout(_listing(CatalogKind.venues, 'hotel'), 'venues'),
      isTrue,
    );
    expect(
      HomeVideoGrid.isAbout(_listing(CatalogKind.gear, 'lighting'), 'lighting'),
      isTrue,
    );
    expect(
      HomeVideoGrid.isAbout(_listing(CatalogKind.services, 'dj'), 'dj'),
      isTrue,
    );
    expect(
      HomeVideoGrid.isAbout(_listing(CatalogKind.services, 'dj'), 'catering'),
      isFalse,
    );
    // An event's category is its occasion, not a Provider category.
    expect(
      HomeVideoGrid.isAbout(_listing(CatalogKind.events, 'dj'), 'dj'),
      isFalse,
    );
  });
}
