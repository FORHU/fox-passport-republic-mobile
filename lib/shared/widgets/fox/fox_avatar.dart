import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A person (round) or a venue or event inbox (square, radius 14), 24 to 88
/// (`HANDOFF.md` §0.7). Shows [imageUrl], else the first letter of [name] in
/// Archivo 900, else a group icon.
class FoxAvatar extends StatelessWidget {
  const FoxAvatar({
    this.name,
    this.imageUrl,
    this.size = 44,
    this.square = false,
    this.online = false,
    this.ring = false,
    super.key,
  });

  final String? name;
  final String? imageUrl;
  final double size;
  final bool square;

  /// A 14 `success` dot with a 2.5 px ring in the page colour.
  final bool online;

  /// Your own Passport: 3 px page colour, then 3 px `primary`.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final radius =
        square ? BorderRadius.circular(14) : BorderRadius.circular(size);
    final url = imageUrl;
    final letter = name?.trim();
    final Widget face;
    if (url != null && url.isNotEmpty) {
      face = NetworkImageBox(url: url, width: size, height: size);
    } else if (letter != null && letter.isNotEmpty) {
      face = ColoredBox(
        color: fox.primarySoft,
        child: Center(
          child: Text(
            letter.characters.first.toUpperCase(),
            style: AppTypography.avatarInitial(
              color: fox.primaryText,
              avatarSize: size,
            ),
          ),
        ),
      );
    } else {
      face = ColoredBox(
        color: fox.chip,
        child: Icon(Icons.group_rounded, size: size * 0.5, color: fox.muted),
      );
    }

    Widget avatar = ClipRRect(
      borderRadius: radius,
      child: SizedBox.square(dimension: size, child: face),
    );
    if (ring) {
      avatar = Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: fox.primary,
          borderRadius: square ? BorderRadius.circular(20) : null,
          shape: square ? BoxShape.rectangle : BoxShape.circle,
        ),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: fox.ground,
            borderRadius: square ? BorderRadius.circular(17) : null,
            shape: square ? BoxShape.rectangle : BoxShape.circle,
          ),
          child: avatar,
        ),
      );
    }
    if (!online) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            key: const Key('fox-avatar-online'),
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: fox.success,
              shape: BoxShape.circle,
              border: Border.all(color: fox.ground, width: 2.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// The verified badge: a filled badge-check in `location`, 15 to 18.
class VerifiedTick extends StatelessWidget {
  const VerifiedTick({this.size = 16, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Icon(
        Icons.verified_rounded,
        size: size,
        color: context.fox.location,
        semanticLabel: context.l10n.verified,
      );
}
