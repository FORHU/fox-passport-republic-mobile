import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/republic/data/reel_player.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/video/listing_video.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';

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
  // The real one tells the platform to let go of a texture there is not.
  // ignore: must_call_super
  Future<void> dispose() async {}
}

void main() {
  testWidgets('shows the poster, plays on a tap and pauses on the next', (
    tester,
  ) async {
    final made = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reelPlayerFactoryProvider.overrideWithValue((url) {
            made.add(url);
            return _FakePlayer(url);
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: ListingVideo(url: 'https://x.test/v.mp4'),
          ),
        ),
      ),
    );

    // Nothing loads until it is asked for.
    expect(made, isEmpty);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byType(VideoPlayer), findsNothing);

    await tester.tap(find.byKey(const ValueKey('listing-video')));
    await tester.pump();
    expect(made, ['https://x.test/v.mp4']);
    expect(find.byType(VideoPlayer), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    await tester.tap(find.byKey(const ValueKey('listing-video')));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(made, hasLength(1));
  });
}
