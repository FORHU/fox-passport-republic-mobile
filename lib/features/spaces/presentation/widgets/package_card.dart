import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_status.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/package_status_line.dart';
import 'package:flutter_template/shared/widgets/fox/fox_chips.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// An event (a package) as a card: its name and status, where it is, one bar
/// segment per required Supplier (green once they said yes, red when they said
/// no) and a line saying where the package stands.
class PackageCard extends StatelessWidget {
  const PackageCard({required this.listing, required this.onTap, super.key});

  final SpaceListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final label = listingStatusLabel(l10n, listing.status);
    final package = listing.package;
    final line = package == null ? null : packageStatusLine(l10n, package);
    final required = [
      if (package != null)
        for (final l in package.lines)
          if (l.required) l,
    ];
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: fox.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      listing.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink, size: 16),
                    ),
                  ),
                  if (label != null) ...[
                    const SizedBox(width: 8),
                    StatusChip(
                      label: label,
                      colors: listingStatusPair(fox, listing.status),
                    ),
                  ],
                ],
              ),
              if (listing.city != null) ...[
                const SizedBox(height: 4),
                Text(
                  listing.city!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
              ],
              if (required.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final (i, l) in required.indexed) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: l.accepted
                                ? fox.success
                                : l.needsAction
                                    ? fox.danger
                                    : fox.line,
                            borderRadius: AppRadius.brPill,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (line != null) ...[
                const SizedBox(height: 8),
                Text(
                  line.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 12, color: line.color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
