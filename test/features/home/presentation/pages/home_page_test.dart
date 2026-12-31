import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_search_field.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/provider_cards_controller.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/provider_card.dart';
import 'package:flutter_template/features/republic/presentation/widgets/home_video_grid.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

/// A Republic feed that already has its posts, or fails.
class _FakeFeed extends FeedController {
  _FakeFeed(
    super.tab,
    this._posts, {
    this.fails = false,
    this.loadMoreFailed = false,
  });

  final List<Post> _posts;
  final bool fails;
  final bool loadMoreFailed;

  @override
  Future<FeedState> build() async {
    if (fails) throw Exception('offline');
    return FeedState(posts: _posts, loadMoreFailed: loadMoreFailed);
  }
}

/// Foxers without reels that are already loaded, by category key.
class _FakeCards extends ProviderCardsController {
  _FakeCards(super.categories, this._cards);

  final List<ProviderCard> _cards;

  @override
  Future<ProviderCardsState> build() async => ProviderCardsState(cards: _cards);
}

ProviderCard _foxer(String id, String listing, {String? city}) => ProviderCard(
      foxerId: id,
      foxerName: 'Foxer $id',
      kind: CatalogKind.services,
      listingId: 'l-$id',
      listingName: listing,
      category: 'photography',
      listingCity: city,
    );

Post _video(String id, String content, {String? occasion}) => Post(
      id: id,
      author: const PostAuthor(id: 'u1', name: 'Ada Lovelace'),
      content: content,
      createdAt: DateTime(2026, 12),
      // Not .mp4, so there is no poster to fetch in a test.
      mediaUrls: ['https://cdn.test/$id.mov'],
      listing: occasion == null
          ? null
          : CatalogItem(
              id: 'e-$id',
              kind: CatalogKind.events,
              title: 'Event',
              category: occasion,
            ),
    );

final List<Post> _posts = [
  _video('p1', 'Rooftop golden hour', occasion: 'social'),
  _video('p2', 'Garden vows', occasion: 'wedding'),
  _video('p3', 'Just a clip'),
  Post(
    id: 'p4',
    author: const PostAuthor(id: 'u2', name: 'Bo'),
    content: 'Words only, no video',
    createdAt: DateTime(2026, 12),
  ),
];

Widget _app({
  List<Post>? posts,
  bool feedFails = false,
  bool loadMoreFailed = false,
  int unread = 0,
  String? city,
  List<String?>? tabs,
  List<Post>? narrowed,
  Map<String, List<ProviderCard>> cards = const {},
  List<String>? cardKeys,
  List<PublicEvent> freeEvents = const [],
}) {
  final storage = MockStorageService();
  when(storage.readUserModel).thenReturn(null);
  when(() => storage.getString(any())).thenReturn(null);
  when(() => storage.setString(any(), any())).thenAnswer((_) async {});

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(
          videoGrid: (feedTab, categoryLabel, search) => HomeVideoGrid(
            feedTab: feedTab,
            categoryLabel: categoryLabel,
            search: search,
            labelFor: (o) => occasionLabel(context.l10n, o),
            onOpen: (post) => context.push(RouteNames.videosAt(post.id)),
            onOpenFoxer: (card) => context.push('/listing/${card.listingId}'),
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.videos,
        builder: (context, state) =>
            Text('VIDEOS ${state.uri.queryParameters['post']}'),
      ),
      GoRoute(
        path: '/listing/:id',
        builder: (context, state) =>
            Text('LISTING ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: RouteNames.search,
        builder: (context, state) => const Text('SEARCH'),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) => const Text('NOTIFICATIONS'),
      ),
      GoRoute(
        path: RouteNames.homeMap,
        builder: (context, state) => const Text('MAP'),
      ),
      GoRoute(
        path: RouteNames.publicEvents,
        builder: (context, state) => const Text('FREE EVENTS LIST'),
      ),
    ],
  );

  return ProviderScope(
    retry: (_, __) => null,
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      categoriesProvider.overrideWith(
        (ref) async => const [
          CategorySummary(
            name: 'photography',
            count: 3,
            isEventCategory: false,
            services: 3,
          ),
          CategorySummary(
            name: 'sound_system',
            count: 2,
            isEventCategory: false,
            assets: 2,
          ),
          CategorySummary(
            name: 'catering',
            count: 1,
            isEventCategory: false,
            services: 1,
          ),
        ],
      ),
      publicEventsProvider.overrideWith((ref) async => freeEvents),
      notificationInboxProvider.overrideWith(
        (ref) async => NotificationInbox(
          notifications: const [],
          unreadCount: unread,
        ),
      ),
      if (city != null)
        areaFilterProvider
            .overrideWithValue(AreaFilter(city: city, label: city)),
      providerCardsProvider.overrideWith2((key) {
        cardKeys?.add(key);
        return _FakeCards(key, cards[key] ?? const []);
      }),
      feedControllerProvider.overrideWith2((tab) {
        tabs?.add(tab);
        return _FakeFeed(
          tab,
          tab == null ? posts ?? _posts : narrowed ?? const [],
          fails: feedFails,
          loadMoreFailed: loadMoreFailed,
        );
      }),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void _phone(WidgetTester tester, {Size size = const Size(400, 900)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder _chip(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(FoxChip));

void main() {
  setUp(TestWidgetsFlutterBinding.ensureInitialized);

  testWidgets('the header: area and notifications; Home is the search', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(city: 'Pasig'));
    await tester.pumpAndSettle();

    expect(find.text('Pasig'), findsOneWidget);
    // No way to the Search page: the field searches Home.
    expect(find.byTooltip('Search'), findsNothing);
    expect(find.byKey(const Key('home-search')), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(find.byKey(const Key('home-unread-dot')), findsNothing);
  });

  testWidgets('a dot on the bell when something is unread', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(unread: 3));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-unread-dot')), findsOneWidget);
  });

  testWidgets('the bell says how many are unread', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(unread: 3));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Notifications, 3 unread'), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsNothing);
  });

  testWidgets('a failed next page says what failed and offers retry', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(loadMoreFailed: true));
    await tester.pumpAndSettle();

    expect(find.text("We couldn't load this right now."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('the grid has the video posts only', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(VideoTile), findsNWidgets(3));
    expect(find.text('Rooftop golden hour'), findsOneWidget);
    expect(find.text('Words only, no video'), findsNothing);
    // The occasion under a title, or who posted it when there is none.
    expect(find.text('Social'), findsOneWidget); // on the tile
    expect(find.text('Ada Lovelace'), findsOneWidget);
  });

  testWidgets('no occasion chips: All, the event row, then More', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    for (final label in ['Social', 'Birthday', 'Wedding', 'Corporate']) {
      expect(_chip(label), findsNothing, reason: label);
    }
    expect(find.byKey(const Key('home-shortcut-all')), findsOneWidget);
    expect(find.byKey(const Key('home-shortcut-more')), findsOneWidget);
  });

  testWidgets("a category shows its Foxers' reels, from the server", (
    tester,
  ) async {
    _phone(tester);
    final tabs = <String?>[];
    await tester.pumpWidget(
      _app(tabs: tabs, narrowed: [_video('p9', 'Golden hour portraits')]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-photo_video')));
    await tester.pumpAndSettle();

    expect(tabs.last, 'home:categories=photography%2Cvideography');
    expect(find.text('SEARCH'), findsNothing);
    expect(find.text('Golden hour portraits'), findsOneWidget);
    expect(find.text('Rooftop golden hour'), findsNothing);

    // All: every reel again.
    await tester.tap(find.byKey(const Key('home-shortcut-all')));
    await tester.pumpAndSettle();
    expect(find.text('Rooftop golden hour'), findsOneWidget);
  });

  testWidgets('Foxers with no reel show as photo tiles among the reels', (
    tester,
  ) async {
    _phone(tester, size: const Size(400, 2000));
    final keys = <String>[];
    await tester.pumpWidget(
      _app(
        cardKeys: keys,
        cards: {
          '': [
            _foxer('a', 'Studio portraits', city: 'Makati'),
            _foxer('b', 'Event coverage'),
          ],
        },
      ),
    );
    await tester.pumpAndSettle();

    // Every category under All.
    expect(keys, contains(''));
    expect(find.byType(VideoTile), findsNWidgets(3));
    expect(find.byType(PhotoTile), findsNWidgets(2));
    expect(find.text('Photos'), findsNWidgets(2));
    expect(find.text('Studio portraits'), findsOneWidget);
    expect(find.text('Foxer a · Makati'), findsOneWidget);
    expect(find.text('Foxer b'), findsOneWidget);
  });

  testWidgets('a category with Foxers but no reels shows their photos', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        cards: {
          'photography,videography': [_foxer('a', 'Studio portraits')],
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-photo_video')));
    await tester.pumpAndSettle();

    expect(find.byType(VideoTile), findsNothing);
    expect(find.text('Studio portraits'), findsOneWidget);
    expect(find.textContaining('No videos for'), findsNothing);
  });

  testWidgets('a photo tile opens the listing', (tester) async {
    _phone(tester, size: const Size(400, 2000));
    await tester.pumpWidget(
      _app(
        cards: {
          '': [_foxer('a', 'Studio portraits')],
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Studio portraits'));
    await tester.pumpAndSettle();
    expect(find.text('LISTING l-a'), findsOneWidget);
  });

  testWidgets('no photo tiles while searching', (tester) async {
    _phone(tester);
    final keys = <String>[];
    await tester.pumpWidget(
      _app(
        cardKeys: keys,
        narrowed: [_video('p9', 'Lights reel')],
        cards: {
          '': [_foxer('a', 'Studio portraits')],
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('home-search')), 'lights');
    await tester.pump(HomeSearchField.debounce);
    await tester.pumpAndSettle();
    expect(find.text('Lights reel'), findsOneWidget);
    expect(find.byType(PhotoTile), findsNothing);
  });

  testWidgets('a category with no reels says so', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-catering')));
    await tester.pumpAndSettle();
    expect(find.byType(VideoTile), findsNothing);
    expect(find.text('No videos for Catering yet.'), findsOneWidget);
  });

  testWidgets('the search field narrows the reels on Home', (tester) async {
    _phone(tester);
    final tabs = <String?>[];
    await tester.pumpWidget(_app(tabs: tabs));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('home-search')), 'lights ');
    await tester.pump(HomeSearchField.debounce);
    await tester.pumpAndSettle();
    expect(tabs.last, 'home:search=lights');
    expect(find.text('No reels match \u201clights\u201d.'), findsOneWidget);

    // With a category too, both go to the server. Sound sits past the
    // screen's edge in the row, so it is scrolled to first.
    await tester.ensureVisible(find.byKey(const Key('home-shortcut-sound')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-shortcut-sound')));
    await tester.pumpAndSettle();
    expect(tabs.last, 'home:categories=sound_system&search=lights');

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(tabs.last, 'home:categories=sound_system');
  });

  testWidgets('no videos at all', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(posts: const []));
    await tester.pumpAndSettle();

    expect(find.text('No videos yet. Check back soon.'), findsOneWidget);
  });

  testWidgets('a failed feed offers to try again', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(feedFails: true));
    await tester.pumpAndSettle();

    expect(find.text("We couldn't load this right now."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a tile opens the videos at that post', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Garden vows'));
    await tester.pumpAndSettle();

    expect(find.text('VIDEOS p2'), findsOneWidget);
  });

  testWidgets('the Map button floats over the grid and opens the map', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();

    expect(find.text('MAP'), findsOneWidget);
  });

  group('Events (mobile#794)', () {
    final salsa = PublicEvent(
      id: 'pe1',
      name: 'Salsa Social',
      description: 'Dance',
      startAt: DateTime(2027, 1, 5, 20),
      endAt: DateTime(2027, 1, 6, 1),
      spotsLeft: 4,
      city: 'Baguio',
    );

    testWidgets('narrows the reels to events, with free events on top', (
      tester,
    ) async {
      _phone(tester);
      final tabs = <String?>[];
      await tester.pumpWidget(_app(tabs: tabs, freeEvents: [salsa]));
      await tester.pumpAndSettle();
      // Not with All.
      expect(find.byKey(const Key('home-free-events')), findsNothing);

      await tester.tap(find.byKey(const Key('home-shortcut-events')));
      await tester.pumpAndSettle();

      expect(tabs, contains(homeFeedTab(categories: const ['events'])));
      expect(find.byKey(const Key('home-free-events')), findsOneWidget);
      expect(find.text('Free events to join'), findsOneWidget);
      expect(find.text('Salsa Social'), findsOneWidget);

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      expect(find.text('FREE EVENTS LIST'), findsOneWidget);
    });

    testWidgets('no free events: no strip, just the reels', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-shortcut-events')));
      await tester.pumpAndSettle();

      expect(find.text('Free events to join'), findsNothing);
    });

    testWidgets('another category has no strip', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(freeEvents: [salsa]));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-shortcut-photo_video')));
      await tester.pumpAndSettle();

      expect(find.text('Salsa Social'), findsNothing);
    });
  });

  testWidgets('the old Home rows are gone', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Happening soon'), findsNothing);
    expect(find.textContaining('Getting started'), findsNothing);
  });

  testWidgets('lays out on a small phone without overflow', (tester) async {
    _phone(tester, size: const Size(320, 640));
    await tester.pumpWidget(_app(city: 'Quezon City, Metro Manila'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
