import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/asset_url.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/media_viewer.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:url_launcher/url_launcher.dart';

const _videoExtensions = ['.mp4', '.mov', '.webm', '.m4v'];

/// Whether [url] is a video, by its file ending.
bool isVideoUrl(String url) {
  final clean = url.split('?').first.toLowerCase();
  return _videoExtensions.any(clean.endsWith);
}

/// A post's photos and videos as one block, laid out like a feed: one wide,
/// two side by side, three with a big one, four or more in a grid with "+N" on
/// the last. A photo opens full screen; a video opens in the player app.
class PostMedia extends StatelessWidget {
  const PostMedia({
    required this.urls,
    this.onVideo,
    this.singleVideoBuilder,
    super.key,
  });

  final List<String> urls;

  /// Draws the video, taller than a photo, when it is the post's only media,
  /// in place of the still tile; it handles its own tap.
  final Widget Function(String url)? singleVideoBuilder;

  /// A video was tapped. Without it the video opens in the player app.
  final ValueChanged<String>? onVideo;

  static const _gap = 2.0;

  Future<void> _open(BuildContext context, int index) async {
    final url = urls[index];
    if (isVideoUrl(url)) {
      if (onVideo != null) {
        onVideo!(url);
        return;
      }
      final uri = Uri.tryParse(resolveAssetUrl(url));
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }
    final photos = [
      for (final u in urls)
        if (!isVideoUrl(u)) u,
    ];
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MediaViewer(
          urls: photos,
          initialIndex: photos.indexOf(url),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, int i, {int more = 0}) {
    final url = urls[i];
    return GestureDetector(
      onTap: () => _open(context, i),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isVideoUrl(url))
            ColoredBox(color: context.fox.mediaBg)
          else
            NetworkImageBox(url: url),
          if (isVideoUrl(url))
            Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                size: 52,
                color: context.fox.onMedia,
              ),
            ),
          if (more > 0)
            ColoredBox(
              color: context.fox.scrim,
              child: Center(
                child: Text(
                  '+$more',
                  style: AppTypography.display(
                    size: 30,
                    color: context.fox.onMedia,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = urls.length;
    if (n == 0) return const SizedBox.shrink();

    if (n == 1 && isVideoUrl(urls[0]) && singleVideoBuilder != null) {
      return SizedBox(
        height: 360,
        width: double.infinity,
        child: singleVideoBuilder!(urls[0]),
      );
    }
    if (n == 1) {
      return SizedBox(
        height: 300,
        width: double.infinity,
        child: _tile(context, 0),
      );
    }
    if (n == 2) {
      return SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(child: _tile(context, 0)),
            const SizedBox(width: _gap),
            Expanded(child: _tile(context, 1)),
          ],
        ),
      );
    }
    if (n == 3) {
      return SizedBox(
        height: 280,
        child: Row(
          children: [
            Expanded(flex: 3, child: _tile(context, 0)),
            const SizedBox(width: _gap),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Expanded(child: _tile(context, 1)),
                  const SizedBox(height: _gap),
                  Expanded(child: _tile(context, 2)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 280,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _tile(context, 0)),
                const SizedBox(width: _gap),
                Expanded(child: _tile(context, 1)),
              ],
            ),
          ),
          const SizedBox(height: _gap),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _tile(context, 2)),
                const SizedBox(width: _gap),
                Expanded(child: _tile(context, 3, more: n - 4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
