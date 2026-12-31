import 'package:flutter/material.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_media_step.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

const _video = DraftVideo(fileId: 'v1', url: 'https://x.test/v.mp4');

List<VenuePhoto> _photos(int n) => [
      for (var i = 0; i < n; i++)
        VenuePhoto(fileId: 'f$i', url: 'https://x.test/$i.png'),
    ];

void main() {
  Future<void> show(
    WidgetTester tester, {
    List<VenuePhoto> photos = const [],
    DraftVideo? video,
    bool videoUploading = false,
    String? videoError,
    ValueChanged<String>? onRemovePhoto,
    VoidCallback? onAddVideo,
    VoidCallback? onRemoveVideo,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StudioMediaStep(
              photos: photos,
              onAddPhotos: () {},
              onRemovePhoto: onRemovePhoto ?? (_) {},
              video: video,
              videoUploading: videoUploading,
              videoError: videoError,
              onAddVideo: onAddVideo ?? () {},
              onRemoveVideo: onRemoveVideo ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('offers photos and a video, the first photo the cover', (
    tester,
  ) async {
    var removed = '';
    var addVideo = 0;
    await show(
      tester,
      photos: _photos(2),
      onRemovePhoto: (id) => removed = id,
      onAddVideo: () => addVideo++,
    );

    expect(find.text('Cover'), findsOneWidget);
    expect(find.text('Add photos'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove photo').last);
    expect(removed, 'f1');
    await tester.tap(find.byKey(const ValueKey('studio-video-add')));
    expect(addVideo, 1);
  });

  testWidgets('five photos leave no way to add another', (tester) async {
    await show(tester, photos: _photos(maxStudioPhotos));
    expect(find.text('Add photos'), findsNothing);
  });

  testWidgets('a video shows with a way to remove it, not to add one', (
    tester,
  ) async {
    var removeVideo = 0;
    await show(tester, video: _video, onRemoveVideo: () => removeVideo++);

    expect(find.byKey(const ValueKey('studio-video-add')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('studio-video-remove')));
    expect(removeVideo, 1);
  });

  testWidgets('says when a video is uploading or too large', (tester) async {
    await show(tester, videoUploading: true);
    expect(
      find.text('Uploading your video. This can take a minute.'),
      findsOneWidget,
    );

    await show(tester, videoError: 'That video is over 100 MB.');
    expect(find.text('That video is over 100 MB.'), findsOneWidget);
  });
}
