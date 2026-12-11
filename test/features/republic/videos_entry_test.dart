import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/presentation/pages/republic_page.dart';
import 'package:flutter_template/features/republic/presentation/widgets/feed_video.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:video_player/video_player.dart';

class _MockApi extends Mock implements ApiService {}

/// A player that plays nothing: it is ready at once.
class _FakePlayer extends VideoPlayerController {
  _FakePlayer(this.url) : super.networkUrl(Uri.parse(url));

  final String url;
  bool disposed = false;

  @override
  Future<void> initialize() async {
    value = value.copyWith(
      isInitialized: true,
      size: const Size(720, 1280),
      duration: const Duration(seconds: 30),
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> setLooping(bool looping) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  // The real one tells the platform to let go of a texture there is not.
  // ignore: must_call_super
  Future<void> dispose() async => disposed = true;
}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'me',
          email: 'a@b.co',
          name: 'Ada',
          roleType: ['venueFoxer'],
        ),
      );
}

Map<String, dynamic> _post(String id, String name, {String? media}) => {
      'id': id,
      'author': {'id': 'u$id', 'name': name},
      'content': 'Post $id',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'tab': 'community',
      'mediaUrls': [if (media != null) media],
      'likesCount': 0,
      'commentsCount': 0,
    };

void main() {
  // HANDOFF Phase 5: no Reels in the Republic; videos play in the feed and
  // open in the Home player.
  group('videos in the Republic', () {
    late _MockApi api;
    final created = <_FakePlayer>[];
    String? opened;

    Future<void> open(
      WidgetTester tester,
      List<Map<String, dynamic>> posts,
    ) async {
      api = _MockApi();
      created.clear();
      opened = null;
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {'data': posts, 'nextCursor': null},
      );
      tester.view
        ..physicalSize = const Size(900, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const RepublicPage()),
          GoRoute(
            path: RouteNames.videos,
            builder: (_, state) {
              opened = state.uri.queryParameters['post'];
              return const Scaffold(body: Text('PLAYER'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
            reelPlayerFactoryProvider.overrideWithValue((url) {
              final player = _FakePlayer(url);
              created.add(player);
              return player;
            }),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final posts = [
      _post('1', 'Ada', media: 'https://cdn.test/1.mp4'),
      _post('2', 'Ben'),
      _post('3', 'Cy', media: 'https://cdn.test/3.mp4'),
    ];

    testWidgets('there is no Reels switch or shelf', (tester) async {
      await open(tester, posts);

      expect(find.text('Reels'), findsNothing);
      expect(find.text('See all'), findsNothing);
      expect(find.byType(PostCard), findsWidgets);
    });

    testWidgets('a video in the feed plays by itself, one at a time', (
      tester,
    ) async {
      await open(tester, posts);

      final live = created.where((p) => !p.disposed).toList();
      expect(live, hasLength(1));
      expect(live.single.url, 'https://cdn.test/1.mp4');
      expect(live.single.value.isPlaying, isTrue);
    });

    testWidgets('tapping a video in the feed opens the player at it', (
      tester,
    ) async {
      await open(tester, posts);

      await tester.tap(find.byType(FeedVideo).last);
      await tester.pumpAndSettle();

      expect(find.text('PLAYER'), findsOneWidget);
      expect(opened, '3');
    });
  });
}
