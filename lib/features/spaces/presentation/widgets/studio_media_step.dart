import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/media_picker.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_chrome.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/photos/photo_picker.dart';
import 'package:flutter_template/shared/widgets/fox/fox_buttons.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The most photos any listing takes.
const maxStudioPhotos = 5;

/// Lets the person pick as many photos as there is [room] for, at once where
/// the device can (mobile#499), else one.
Future<List<PickedPhoto>> pickStudioPhotos(WidgetRef ref, int room) async {
  if (room <= 0) return const [];
  final picker = ref.read(photoPickerProvider);
  if (picker is MultiPhotoPicker) {
    return (picker as MultiPhotoPicker).pickMany(limit: room);
  }
  final one = await picker.pick();
  return [if (one != null) one];
}

/// Asks for one video and hands it to [onPicked]; one too big to send goes to
/// [onTooLarge] instead.
Future<void> pickStudioVideo(
  WidgetRef ref, {
  required VoidCallback onTooLarge,
  required Future<void> Function(PickedMedia video) onPicked,
}) async {
  final PickedMedia? video;
  try {
    video = await ref.read(mediaPickerProvider).pickVideo();
  } on MediaTooLarge {
    onTooLarge();
    return;
  }
  if (video != null) await onPicked(video);
}

/// What to say about the last video that did not go in, from a studio's
/// `videoError`: `large`, the server's words, or empty for no reason given.
String? studioVideoError(AppLocalizations l10n, String? error) =>
    switch (error) {
      null => null,
      'large' => l10n.studioVideoTooLarge,
      '' => l10n.studioVideoFailed,
      final why => l10n.studioVideoFailedWhy(why),
    };

/// The media step every studio shares: up to five photos, the first the
/// cover, and one optional video shown at the top of the listing's page.
class StudioMediaStep extends StatelessWidget {
  const StudioMediaStep({
    required this.photos,
    required this.onAddPhotos,
    required this.onRemovePhoto,
    required this.video,
    required this.onAddVideo,
    required this.onRemoveVideo,
    this.pendingPhotos = const [],
    this.photosBusy = false,
    this.photoError,
    this.photosHint,
    this.videoUploading = false,
    this.videoError,
    super.key,
  });

  final List<VenuePhoto> photos;

  /// Chosen and still uploading: shown as previews with a spinner.
  final List<Uint8List> pendingPhotos;

  /// An upload is running, so adding waits.
  final bool photosBusy;
  final VoidCallback onAddPhotos;
  final ValueChanged<String> onRemovePhoto;
  final String? photoError;

  /// Replaces the usual hint under the photo count.
  final String? photosHint;

  final DraftVideo? video;
  final bool videoUploading;
  final VoidCallback onAddVideo;
  final VoidCallback onRemoveVideo;
  final String? videoError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final room = maxStudioPhotos - photos.length - pendingPhotos.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioCard(
          title: l10n.studioPhotoCount(photos.length, maxStudioPhotos),
          hint: photosHint ?? l10n.studioPhotosHint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, box) {
                  // Three to a row, whatever the screen.
                  final size = (box.maxWidth - 16) / 3;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < photos.length; i++)
                        _PhotoTile(
                          key: ValueKey('studio-photo-${photos[i].fileId}'),
                          photo: photos[i],
                          size: size,
                          cover: i == 0,
                          onRemove: () => onRemovePhoto(photos[i].fileId),
                        ),
                      for (final bytes in pendingPhotos)
                        _PendingTile(bytes: bytes, size: size),
                      if (room > 0)
                        _AddTile(
                          size: size,
                          icon: Icons.add_a_photo_outlined,
                          label: l10n.studioAddPhotos,
                          busy: photosBusy,
                          onTap: onAddPhotos,
                        ),
                    ],
                  );
                },
              ),
              if (photoError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    photoError!,
                    style: AppTypography.body(size: 13, color: fox.danger),
                  ),
                ),
            ],
          ),
        ),
        StudioCard(
          title: l10n.studioVideoTitle,
          hint: l10n.studioVideoHint,
          child: _VideoRow(
            video: video,
            uploading: videoUploading,
            onAdd: onAddVideo,
            onRemove: onRemoveVideo,
            error: videoError,
          ),
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.size,
    required this.cover,
    required this.onRemove,
    super.key,
  });

  final VenuePhoto photo;
  final double size;
  final bool cover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          PhotoBox(url: photo.url, width: size, height: size, radius: 12),
          if (cover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: fox.primaryStrong,
                  borderRadius: AppRadius.brPill,
                ),
                child: Text(
                  l10n.studioCover,
                  style: AppTypography.label(color: fox.onPrimary),
                ),
              ),
            ),
          Positioned(
            top: 0,
            right: 0,
            child: FoxIconButton(
              icon: Icons.close_rounded,
              tooltip: l10n.studioPhotoRemove,
              onPressed: onRemove,
              variant: FoxIconButtonVariant.onMedia,
              size: 32,
              iconSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({required this.bytes, required this.size});

  final Uint8List bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      label: context.l10n.studioPhotoUploading,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) =>
                  Container(width: size, height: size, color: fox.sunken),
            ),
            Container(
              width: size,
              height: size,
              color: fox.surface.withValues(alpha: 0.5),
            ),
            CircularProgressIndicator(color: fox.primary, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}

/// An empty square that adds media.
class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.size,
    required this.icon,
    required this.label,
    required this.busy,
    required this.onTap,
  });

  final double size;
  final IconData icon;
  final String label;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.sunken,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: fox.lineStrong),
      ),
      child: InkWell(
        onTap: busy ? null : onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox.square(
          dimension: size,
          // The previews carry the spinners; this waits dimmed.
          child: AnimatedOpacity(
            opacity: busy ? 0.4 : 1,
            duration: const Duration(milliseconds: 150),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: fox.primaryStrong),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.label(color: fox.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The video: a poster with a play mark and a remove button once there is
/// one, a spinner while it uploads, else a button to add one.
class _VideoRow extends StatelessWidget {
  const _VideoRow({
    required this.video,
    required this.uploading,
    required this.onAdd,
    required this.onRemove,
    required this.error,
  });

  final DraftVideo? video;
  final bool uploading;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final String? error;

  // The server makes every video 9:16.
  static const double _width = 72;
  static const double _height = 128;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final v = video;
    final Widget thumb;
    if (uploading) {
      thumb = Container(
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: fox.sunken,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: CircularProgressIndicator(color: fox.primary, strokeWidth: 2),
      );
    } else if (v != null) {
      thumb = Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: _width,
            height: _height,
            decoration: BoxDecoration(
              color: fox.mediaBg,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: v.posterUrl == null
                ? null
                : PhotoBox(
                    url: v.posterUrl,
                    width: _width,
                    height: _height,
                    radius: 12,
                  ),
          ),
          Icon(Icons.play_circle_fill_rounded, size: 32, color: fox.onMedia),
        ],
      );
    } else {
      thumb = const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (uploading || v != null) ...[
              thumb,
              const SizedBox(width: 16),
            ],
            Expanded(
              child: uploading
                  ? Text(
                      l10n.studioVideoUploading,
                      style: AppTypography.body(color: fox.muted),
                    )
                  : v != null
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: FoxButton(
                            key: const ValueKey('studio-video-remove'),
                            label: l10n.studioVideoRemove,
                            icon: Icons.delete_outline_rounded,
                            variant: FoxButtonVariant.dangerOutline,
                            height: 44,
                            onPressed: onRemove,
                          ),
                        )
                      : FoxButton(
                          key: const ValueKey('studio-video-add'),
                          label: l10n.studioAddVideo,
                          icon: Icons.videocam_outlined,
                          variant: FoxButtonVariant.secondary,
                          expand: true,
                          onPressed: onAdd,
                        ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              error!,
              style: AppTypography.body(size: 13, color: fox.danger),
            ),
          ),
      ],
    );
  }
}
