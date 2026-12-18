import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/pages/videos_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:video_player/video_player.dart';

/// mobile#708: a reel's I'm in opens the package its event was made from,
/// where I'm in leads to the dates; without one, the event's read-only page.

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

class _FakePlayer extends VideoPlayerController {
  _FakePlayer(String url) : super.networkUrl(Uri.parse(url));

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
  Future<void> dispose() async {}
}

Map<String, dynamic> _reel({String? templateId, bool withKey = true}) => {
      'id': '1',
      'type': 'event_announcement',
      'author': {'id': 'u1', 'name': 'Ada'},
      'content': '',
      'createdAt': '2026-11-04T10:00:00.000Z',
      'tab': 'community',
      'mediaUrls': ['https://cdn.test/a.mp4'],
      'likesCount': 0,
      'commentsCount': 0,
      'event': {
        'id': 'e1',
        'name': 'Golden Hour Rooftop',
        'startAt': '2099-01-01T10:00:00.000Z',
        if (withKey) 'templateId': templateId,
      },
    };

void main() {
  group('Post.packageId', () {
    test('reads the package an event post was made from', () {
      expect(Post.fromJson(_reel(templateId: 'pkg-1')).packageId, 'pkg-1');
    });

    test('is null for a private package, an older server or no event', () {
      expect(Post.fromJson(_reel()).packageId, isNull);
      expect(Post.fromJson(_reel(withKey: false)).packageId, isNull);
      expect(
        Post.fromJson({..._reel(templateId: 'pkg-1'), 'event': null}).packageId,
        isNull,
      );
    });

    test('takes part in equality', () {
      expect(
        Post.fromJson(_reel(templateId: 'a')),
        isNot(Post.fromJson(_reel(templateId: 'b'))),
      );
    });
  });

  group("a reel's I'm in", () {
    Future<void> open(WidgetTester tester, Map<String, dynamic> post) async {
      final api = _MockApi();
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [post],
          'nextCursor': null,
        },
      );
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => VideosPage(onBack: () {}),
          ),
          GoRoute(
            path: '${RouteNames.eventDetail}/:id',
            builder: (_, state) =>
                Text('package ${state.pathParameters['id']}'),
          ),
          GoRoute(
            path: RouteNames.scheduledEventDetail,
            builder: (_, __) => const Text('read-only event'),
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
            reelPlayerFactoryProvider.overrideWithValue(_FakePlayer.new),
          ],
          child: MaterialApp.router(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      // Newer Flutter sends a system-fonts message while the first test runs;
      // let it land and draw its frame now, not after the test has ended.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      await tester.tap(find.text("I'm in"));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }

    testWidgets('opens the package when the event has one', (tester) async {
      await open(tester, _reel(templateId: 'pkg-1'));

      expect(find.text('package pkg-1'), findsOneWidget);
      expect(find.text('read-only event'), findsNothing);
    });

    testWidgets("opens the event's own page without one", (tester) async {
      await open(tester, _reel());

      expect(find.text('read-only event'), findsOneWidget);
    });
  });
}
