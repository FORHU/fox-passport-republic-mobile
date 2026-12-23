import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_status.dart';
import 'package:flutter_template/shared/widgets/fox/fox_chips.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A venue or event in a compact row: its photo, name, and its town and status
/// on one line, so many of them fit on the screen.
class ListingCard extends StatelessWidget {
  const ListingCard({
    required this.listing,
    required this.onTap,
    this.detail,
    this.detailColor,
    super.key,
  });

  final SpaceListing listing;
  final VoidCallback onTap;

  /// An extra line under the status, such as where an event's package stands
  /// (mobile#509).
  final String? detail;

  /// The colour of [detail]; the muted text colour when null.
  final Color? detailColor;

  @override
  Widget build(BuildContext context) {
    final label = listingStatusLabel(context.l10n, listing.status);
    final fox = context.fox;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: fox.line),
          ),
          child: Row(
            children: [
              PhotoBox(
                url: listing.imageUrl,
                width: 52,
                height: 52,
                radius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink, size: 15),
                    ),
                    const SizedBox(height: 4),
                    // A Wrap, so a large font moves the status to its own
                    // line instead of overflowing.
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (listing.city != null)
                          Text(
                            listing.city!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 12,
                              color: fox.muted,
                            ),
                          ),
                        if (label != null)
                          StatusChip(
                            label: label,
                            colors: listingStatusPair(fox, listing.status),
                          ),
                      ],
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        detail!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          color: detailColor ?? fox.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}
