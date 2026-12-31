import 'package:flutter/material.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/skeleton.dart';
import 'package:flutter_template/theme/tokens/radius.dart';

/// A page that is still loading (mobile#785): the listing's photo straight
/// away when it is known, so a photo carried over from a card lands on it,
/// then grey outlines of the title, the facts and the text below.
class DetailLoading extends StatelessWidget {
  const DetailLoading({
    this.item,
    this.photoHeight = 280,
    this.showPhoto = true,
    this.showBack = false,
    super.key,
  });

  /// The listing being opened; its photo is shown at once.
  final CatalogItem? item;
  final double photoHeight;

  /// False for a page with no photo at the top, such as a booking's pass.
  final bool showPhoto;

  /// A back button over the photo, for a page with no app bar.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    final list = ListView(
      key: const Key('detail-loading'),
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        if (showPhoto)
          if (item != null && item.imageUrl != null)
            ListingHero(
              item: item,
              child: PhotoBox(
                url: item.imageUrl,
                height: photoHeight,
                radius: 0,
              ),
            )
          else
            SkeletonPulse(
              child: SkeletonBox(
                height: photoHeight,
                radius: BorderRadius.zero,
              ),
            ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: SkeletonPulse(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(height: 12, width: 90),
                const SizedBox(height: 10),
                const SkeletonBox(height: 24, width: 240),
                const SizedBox(height: 8),
                const SkeletonBox(height: 14, width: 170),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      SkeletonBox(
                        height: 32,
                        width: 84,
                        radius: AppRadius.brPill,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                for (final width in const [null, null, 220.0]) ...[
                  SkeletonBox(height: 12, width: width),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                const SkeletonBox(height: 120),
              ],
            ),
          ),
        ),
      ],
    );
    if (!showBack) return list;
    return Stack(
      children: [
        list,
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                key: const Key('detail-loading-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A list that is still loading (mobile#785): rows of a picture and two lines
/// of text, as a list of chats, payments or results looks.
class ListLoading extends StatelessWidget {
  const ListLoading({
    this.rows = 6,
    this.round = false,
    this.leadingSize = 56,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
    super.key,
  });

  final int rows;

  /// Round pictures (people) rather than rounded squares (listings).
  final bool round;
  final double leadingSize;

  /// An outline above the rows, such as a balance card.
  final double? header;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: ListView(
        key: const Key('list-loading'),
        padding: padding,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          if (header case final height?) ...[
            SkeletonBox(height: height, radius: AppRadius.brCard),
            const SizedBox(height: 20),
          ],
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SkeletonBox(
                    height: leadingSize,
                    width: leadingSize,
                    radius: round
                        ? BorderRadius.circular(leadingSize / 2)
                        : AppRadius.brMd,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SkeletonBox(height: 14, width: 160),
                        const SizedBox(height: 8),
                        SkeletonBox(height: 12, width: i.isEven ? 220 : 120),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Search results still loading: photo cards, as the results look.
class CardsLoading extends StatelessWidget {
  const CardsLoading({this.cards = 3, super.key});

  final int cards;

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: ListView(
        key: const Key('cards-loading'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < cards; i++) ...[
            if (i > 0) const SizedBox(height: 20),
            const SkeletonBox(height: 160),
            const SizedBox(height: 10),
            const SkeletonBox(height: 16, width: 200),
            const SizedBox(height: 8),
            const SkeletonBox(height: 12, width: 140),
          ],
        ],
      ),
    );
  }
}
