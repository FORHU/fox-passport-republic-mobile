import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A 9:16 video tile for the Home grid (`HANDOFF.md` §0.7, Phase 2): the
/// cover over `mediaBg`, a duration chip at the top right and the title at
/// the foot on a scrim, all in `onMedia`. No ratio chip.
class VideoTile extends StatelessWidget {
  const VideoTile({
    required this.title,
    required this.onTap,
    this.coverUrl,
    this.duration,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? coverUrl;
  final Duration? duration;
  final VoidCallback? onTap;

  /// "0:42", "1:05:09".
  static String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final url = coverUrl;
    final duration = this.duration;
    // One label for the tile, so the caption is not read twice.
    return Semantics(
      button: true,
      label: [title, if (subtitle != null) subtitle!].join('\n'),
      excludeSemantics: true,
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRRect(
          borderRadius: AppRadius.brTile,
          child: Material(
            color: fox.mediaBg,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Contain is the fit rule: 9:16 media fills the tile, and
                  // wider media shows whole on mediaBg instead of cropped.
                  if (url != null && url.isNotEmpty)
                    NetworkImageBox(
                      url: url,
                      fit: BoxFit.contain,
                      onMedia: true,
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.55, 1],
                        colors: [
                          fox.mediaScrim.withValues(alpha: 0),
                          fox.mediaScrim,
                        ],
                      ),
                    ),
                  ),
                  if (duration != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: fox.glassOnMedia,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Text(
                          formatDuration(duration),
                          style: AppTypography.display(
                            size: 11,
                            color: fox.onMedia,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(
                            color: fox.onMedia,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(color: fox.onMedia),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 9:16 photo tile for the Home grid, the same size as [VideoTile]: for a
/// Foxer with no reel yet (mobile#748). The photo fills the tile, a [badge]
/// at the top left says it is photos, and the title and [subtitle] sit at
/// the foot on a scrim. Without a photo, the title's first letter stands in.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.title,
    required this.badge,
    required this.onTap,
    this.photoUrl,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? photoUrl;

  /// What the tile is, such as "Photos".
  final String badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final url = photoUrl;
    final initial = title.trim().isEmpty ? '?' : title.trim()[0].toUpperCase();
    return Semantics(
      button: true,
      label: [title, if (subtitle != null) subtitle!, badge].join('\n'),
      excludeSemantics: true,
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRRect(
          borderRadius: AppRadius.brTile,
          child: Material(
            color: fox.mediaBg,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (url != null && url.isNotEmpty)
                    NetworkImageBox(url: url, onMedia: true)
                  else
                    Center(
                      child: Text(
                        initial,
                        style: AppTypography.display(
                          size: 56,
                          color: fox.onMedia.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.55, 1],
                        colors: [
                          fox.mediaScrim.withValues(alpha: 0),
                          fox.mediaScrim,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: fox.glassOnMedia,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_outlined,
                            size: 13,
                            color: fox.onMedia,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            badge,
                            style: AppTypography.display(
                              size: 11,
                              color: fox.onMedia,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(color: fox.onMedia),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(color: fox.onMedia),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A Passport stamp (`HANDOFF.md` §0.7): on a `surface` card with a
/// `goldLine` border, a `goldSoft` stamp with a dashed `gold` outline holding
/// the area code and date in `socialText`; the place and event below.
class StampTile extends StatelessWidget {
  const StampTile({
    required this.areaCode,
    required this.date,
    required this.place,
    this.event,
    this.onTap,
    super.key,
  });

  /// "BGC", "MKT".
  final String areaCode;

  /// "08.11.26".
  final String date;
  final String place;
  final String? event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brTile,
        side: BorderSide(color: fox.goldLine),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                foregroundPainter: _DashedOutline(fox.gold),
                child: Container(
                  height: 72,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: fox.goldSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        areaCode,
                        style: AppTypography.display(
                          size: 20,
                          color: fox.socialText,
                        ),
                      ),
                      Text(
                        date,
                        style: AppTypography.eyebrow(color: fox.socialText),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                place,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle(color: fox.ink, size: 13.5),
              ),
              if (event != null)
                Text(
                  event!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(color: fox.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 1.5 px dashed outline, 4 on and 3 off, around a radius 12 box.
class _DashedOutline extends CustomPainter {
  const _DashedOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(12),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutline old) => old.color != color;
}

/// A dark feature card (`HANDOFF.md` §0.7): `ink` fill, radius 18. Text in
/// it uses `onMedia`, secondary text `inkCardMuted`. Used for the chat
/// booking banner, the Foxer score card, the wallet balance and the turn
/// instruction.
class InkCard extends StatelessWidget {
  const InkCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.ink,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: fox.onMedia),
          child: IconTheme.merge(
            data: IconThemeData(color: fox.onMedia),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
