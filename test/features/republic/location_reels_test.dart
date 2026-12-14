import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/media_picker.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/new_post.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/pages/compose_post_page.dart';
import 'package:flutter_template/features/republic/presentation/pages/videos_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:video_player/video_player.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

class _Locator implements DeviceLocator {
  _Locator(this.result, [this.place = const DevicePlace()]);

  final LocateResult result;
  final DevicePlace place;

  @override
  Future<LocateResult> locate({bool prompt = true}) async =>
      prompt || result.outcome == LocateOutcome.ok
          ? result
          : const LocateResult(LocateOutcome.denied);

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async => place;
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

class _VideoPicker implements MediaPicker {
  @override
  Future<List<PickedMedia>> pickMany(int limit) async => const [];

  @override
  Future<PickedMedia?> pickVideo() async =>
      PickedMedia(bytes: Uint8List(1), name: 'clip.mp4');
}

Map<String, dynamic> _video(String id, {Map<String, dynamic>? location}) => {
      'id': id,
      'author': {'id': 'u$id', 'name': 'Ada'},
      'content': 'clip $id',
      'createdAt': '2026-12-01T10:00:00.000Z',
      'tab': 'community',
      'mediaUrls': ['https://cdn.test/$id.mp4'],
      if (location != null) 'location': location,
    };

const _cebu =
    DevicePlace(city: 'Cebu City', province: 'Cebu', countryCode: 'PH');
const _here = LocateResult(LocateOutcome.ok, lat: 10.3, lng: 123.9);

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    registerFallbackValue(<String, Object?>{});
    registerFallbackValue(FormData());
  });

  group('the place of a post', () {
    test('is read from the post, and is null when there is no city', () {
      final post = Post.fromJson(
        _video('1', location: {'city': 'Cebu City', 'province': 'Cebu'}),
      );
      expect(post.location?.city, 'Cebu City');
      expect(post.location?.province, 'Cebu');
      expect(Post.fromJson(_video('2')).location, isNull);
      expect(
        Post.fromJson(_video('3', location: {'city': null, 'country': 'PH'}))
            .location,
        isNull,
      );
    });

    test('is sent with a new video only when there is one', () {
      const withPlace = NewPost(
        type: ComposeType.story,
        content: 'x',
        location: NewPostPlace(city: 'Cebu City', country: 'PH'),
      );
      const without = NewPost(type: ComposeType.story, content: 'x');

      expect(withPlace.toJson()['location'], {
        'city': 'Cebu City',
        'country': 'PH',
      });
      expect(without.toJson().containsKey('location'), isFalse);
    });

    test('reels are asked for by the place, nearest first', () async {
      when(() => api.get(ApiEndpoints.feedReels, query: any(named: 'query')))
          .thenAnswer(
        (_) async => {
          'data': [_video('1')],
          'nextCursor': 'next',
        },
      );

      final page = await RepublicRepository(api).reels(
        country: 'PH',
        city: 'Cebu City',
        province: 'Cebu',
      );

      expect(page.posts.single.id, '1');
      expect(page.nextCursor, 'next');
      expect(
        verify(
          () => api.get(
            ApiEndpoints.feedReels,
            query: captureAny(named: 'query'),
          ),
        ).captured.single,
        {'country': 'PH', 'city': 'Cebu City', 'province': 'Cebu', 'limit': 10},
      );
    });
  });

  group('Reels, near you', () {
    Future<void> open(WidgetTester tester, DeviceLocator locator) async {
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [_video('1')],
        },
      );
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
            deviceLocatorProvider.overrideWithValue(locator),
            reelPlayerFactoryProvider.overrideWithValue(_FakePlayer.new),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: VideosPage(onBack: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('starts as before and asks nothing of the phone', (
      tester,
    ) async {
      await open(tester, _Locator(_here, _cebu));

      verifyNever(
        () => api.get(ApiEndpoints.feedReels, query: any(named: 'query')),
      );
      expect(find.byTooltip('Reels near you'), findsOneWidget);
    });

    testWidgets('the button lists reels from where the phone is', (
      tester,
    ) async {
      await open(tester, _Locator(_here, _cebu));

      await tester.tap(find.byTooltip('Reels near you'));
      await tester.pumpAndSettle();

      final query = verify(
        () =>
            api.get(ApiEndpoints.feedReels, query: captureAny(named: 'query')),
      ).captured.first as Map<String, Object?>;
      expect(query['country'], 'PH');
      expect(query['city'], 'Cebu City');
      expect(query['province'], 'Cebu');
      expect(find.byTooltip('Show all reels'), findsOneWidget);

      // Tapping again goes back to the whole feed.
      await tester.tap(find.byTooltip('Show all reels'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Reels near you'), findsOneWidget);
    });

    testWidgets('without location access it says so and keeps the list', (
      tester,
    ) async {
      await open(tester, _Locator(const LocateResult(LocateOutcome.denied)));

      await tester.tap(find.byTooltip('Reels near you'));
      await tester.pumpAndSettle();

      expect(
        find.text('Allow location access to see reels near you.'),
        findsOneWidget,
      );
      verifyNever(
        () => api.get(ApiEndpoints.feedReels, query: any(named: 'query')),
      );
      expect(find.byTooltip('Reels near you'), findsOneWidget);
    });

    testWidgets('a reel shows its city', (tester) async {
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [
            _video('1', location: {'city': 'Cebu City'}),
          ],
        },
      );
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
            reelPlayerFactoryProvider.overrideWithValue(_FakePlayer.new),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VideosPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cebu City'), findsOneWidget);
    });
  });

  group('posting a reel', () {
    Future<void> open(WidgetTester tester, DeviceLocator locator) async {
      // The province and city lists a Place uses.
      when(() => api.get(ApiEndpoints.locationStates('PH'))).thenAnswer(
        (_) async => {
          'data': [
            {'code': 'CEB', 'name': 'Cebu'},
            {'code': 'BOH', 'name': 'Bohol'},
          ],
        },
      );
      when(
        () => api.get(
          ApiEndpoints.locationCities('PH'),
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': ['Cebu City', 'Mandaue'],
        },
      );
      when(() => api.post(ApiEndpoints.feed, any()))
          .thenAnswer((_) async => {});
      when(
        () => api.upload(
          ApiEndpoints.uploadFile,
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => {
          'file': {'url': 'https://x.test/clip.mp4'},
        },
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            placesRepositoryProvider.overrideWithValue(PlacesRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
            mediaPickerProvider.overrideWithValue(_VideoPicker()),
            deviceLocatorProvider.overrideWithValue(locator),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ComposePostPage(),
          ),
        ),
      );
      await tester.pump();
    }

    FoxButton postButton(WidgetTester tester) =>
        tester.widget<FoxButton>(find.byKey(const Key('compose-post')));

    testWidgets('starts from the phone and sends the province and city', (
      tester,
    ) async {
      await open(tester, _Locator(_here, _cebu));
      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();

      expect(find.text('Where was this reel taken?'), findsOneWidget);
      expect(postButton(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(const Key('compose-post')));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final sent = verify(() => api.post(ApiEndpoints.feed, captureAny()))
          .captured
          .single as Map<String, Object?>;
      expect(sent['location'], {
        'city': 'Cebu City',
        'province': 'Cebu',
        'country': 'PH',
      });
    });

    testWidgets('waits until a province and a city are picked', (tester) async {
      await open(tester, _Locator(const LocateResult(LocateOutcome.denied)));
      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();

      expect(postButton(tester).onPressed, isNull);
      // No city to pick before the province.
      expect(find.text('City or town'), findsNothing);

      await tester.tap(find.widgetWithText(DropdownMenu<String>, 'Province'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bohol').last);
      await tester.pumpAndSettle();

      expect(find.text('City or town'), findsOneWidget);
      expect(postButton(tester).onPressed, isNull);

      await tester
          .tap(find.widgetWithText(DropdownMenu<String>, 'City or town'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mandaue').last);
      await tester.pumpAndSettle();

      expect(postButton(tester).onPressed, isNotNull);
    });
  });
}
