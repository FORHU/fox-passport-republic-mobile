import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/home_video_grid.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/location/area.dart';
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

Post _video(
  String id,
  String content, {
  String? occasion,
  List<String> packageCategories = const [],
}) =>
    Post(
      id: id,
      author: const PostAuthor(id: 'u1', name: 'Ada Lovelace'),
      content: content,
      createdAt: DateTime(2026, 12),
      // Not .mp4, so there is no poster to fetch in a test.
      mediaUrls: ['https://cdn.test/$id.mov'],
      packageCategories: packageCategories,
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
  _video(
    'p1',
    'Rooftop golden hour',
    occasion: 'social',
    packageCategories: const ['venues', 'photography'],
  ),
  _video(
    'p2',
    'Garden vows',
    occasion: 'wedding',
    packageCategories: const ['photography', 'sound_system'],
  ),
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
          videoGrid: (occasion, category) => HomeVideoGrid(
            occasion: occasion,
            category: category,
            categoryLabel:
                category == null ? null : categoryLabel(context.l10n, category),
            labelFor: (o) => occasionLabel(context.l10n, o),
            onOpen: (post) => context.push(RouteNames.videosAt(post.id)),
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.videos,
        builder: (context, state) =>
            Text('VIDEOS ${state.uri.queryParameters['post']}'),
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
      notificationInboxProvider.overrideWith(
        (ref) async => NotificationInbox(
          notifications: const [],
          unreadCount: unread,
        ),
      ),
      if (city != null)
        areaFilterProvider
            .overrideWithValue(AreaFilter(city: city, label: city)),
      feedControllerProvider.overrideWith2(
        (tab) => _FakeFeed(
          tab,
          posts ?? _posts,
          fails: feedFails,
          loadMoreFailed: loadMoreFailed,
        ),
      ),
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

  testWidgets('the header: area, Search and notifications', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(city: 'Pasig'));
    await tester.pumpAndSettle();

    expect(find.text('Pasig'), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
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

  testWidgets('All, then the five occasions, with All chosen', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    for (final label in [
      'All',
      'Social',
      'Birthday',
      'Wedding',
      'Corporate',
      'Other',
    ]) {
      expect(_chip(label), findsOneWidget, reason: label);
    }
    expect(tester.widget<FoxChip>(_chip('All')).selected, isTrue);
  });

  testWidgets('the grid has the video posts only', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(VideoTile), findsNWidgets(3));
    expect(find.text('Rooftop golden hour'), findsOneWidget);
    expect(find.text('Words only, no video'), findsNothing);
    // The occasion under a title, or who posted it when there is none.
    expect(find.text('Social'), findsNWidgets(2)); // chip and tile
    expect(find.text('Ada Lovelace'), findsOneWidget);
  });

  testWidgets('a chip keeps the videos of that occasion', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.ensureVisible(_chip('Wedding'));
    await tester.pumpAndSettle();
    await tester.tap(_chip('Wedding'));
    await tester.pumpAndSettle();

    expect(tester.widget<FoxChip>(_chip('Wedding')).selected, isTrue);
    expect(find.byType(VideoTile), findsOneWidget);
    expect(find.text('Garden vows'), findsOneWidget);
    expect(find.text('Rooftop golden hour'), findsNothing);
  });

  testWidgets('an occasion with no videos says so', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.ensureVisible(_chip('Corporate'));
    await tester.pumpAndSettle();
    await tester.tap(_chip('Corporate'));
    await tester.pumpAndSettle();

    expect(find.byType(VideoTile), findsNothing);
    expect(find.text('No videos for Corporate yet.'), findsOneWidget);
  });

  testWidgets('a category keeps its reels on Home, not Search (mobile#748)', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Venues, then every Provider category, busiest first.
    final keys = tester
        .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String>))
        .map((w) => (w.key! as ValueKey<String>).value)
        .where((k) => k.startsWith('home-shortcut-'))
        .toList();
    expect(keys, [
      'home-shortcut-venues',
      'home-shortcut-photography',
      'home-shortcut-sound_system',
      'home-shortcut-catering',
    ]);

    await tester.tap(find.byKey(const Key('home-shortcut-sound_system')));
    await tester.pumpAndSettle();
    expect(find.text('SEARCH'), findsNothing);
    expect(find.text('Garden vows'), findsOneWidget);
    expect(find.text('Rooftop golden hour'), findsNothing);

    // With an occasion too, both apply.
    await tester.tap(find.byKey(const Key('home-shortcut-photography')));
    await tester.pumpAndSettle();
    expect(find.byType(VideoTile), findsNWidgets(2));
    await tester.ensureVisible(_chip('Social'));
    await tester.pumpAndSettle();
    await tester.tap(_chip('Social'));
    await tester.pumpAndSettle();
    expect(find.text('Rooftop golden hour'), findsOneWidget);
    expect(find.text('Garden vows'), findsNothing);
  });

  testWidgets('Venues keeps reels whose package has a venue', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-venues')));
    await tester.pumpAndSettle();
    expect(find.text('Rooftop golden hour'), findsOneWidget);
    expect(find.text('Garden vows'), findsNothing);

    // Chosen again: every reel.
    await tester.tap(find.byKey(const Key('home-shortcut-venues')));
    await tester.pumpAndSettle();
    expect(find.text('Garden vows'), findsOneWidget);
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
