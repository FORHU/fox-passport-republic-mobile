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
  const PackageCard({
    required this.listing,
    required this.onTap,
    this.commissionPct,
    super.key,
  });

  final SpaceListing listing;
  final VoidCallback onTap;

  /// The host's commission in percent, added to the line under the bar.
  final num? commissionPct;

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
          padding: const EdgeInsets.all(16),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final (i, l) in required.indexed) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 6,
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
                  commissionPct == null
                      ? line.text
                      : l10n.pkgWithCommission(line.text, '$commissionPct'),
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

/// An event (a package) as one row of the Dashboard: a ticket tile in the
/// Event colours, its name, where it stands, and its status as a chip.
class PackageRow extends StatelessWidget {
  const PackageRow({required this.listing, required this.onTap, super.key});

  final SpaceListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final label = listingStatusLabel(l10n, listing.status);
    final package = listing.package;
    final line = package == null ? null : packageStatusLine(l10n, package);
    final subtitle = line?.text ?? listing.city;
    return Material(
      color: fox.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: fox.line),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: fox.roleEvent.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.confirmation_number_rounded,
                  size: 28,
                  color: fox.roleEvent.foreground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink, size: 15),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                    ],
                  ],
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
        ),
      ),
    );
  }
}
