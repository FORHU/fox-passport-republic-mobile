import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_status.dart';
import 'package:flutter_template/shared/widgets/fox/fox_chips.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Whether the owner can switch [status] on and off: only a listing that has
/// been approved. A draft, one in review or a declined one has no switch.
bool canSwitchListing(String status) => const {
      'available',
      'reserved',
      'paused',
      'archived',
    }.contains(status);

/// A gear item or service in a row: its name and where it stands, and a switch
/// to pause it when it is approved. Tapping the row opens its actions.
class ProviderListingCard extends StatelessWidget {
  const ProviderListingCard({
    required this.listing,
    required this.kind,
    required this.onTap,
    required this.on,
    required this.onChanged,
    this.busy = false,
    super.key,
  });

  final SpaceListing listing;
  final ProviderKind kind;
  final VoidCallback onTap;

  /// Whether the switch is on; only read when the listing can be switched.
  final bool on;

  /// Called with the value the person asked for; null leaves the switch off
  /// the row (the listing is not approved).
  final ValueChanged<bool>? onChanged;

  /// A change is being saved: the switch waits.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final label = listingStatusLabel(l10n, listing.status);
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: fox.line),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: fox.roleProvider.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  kind.isGear
                      ? Icons.inventory_2_outlined
                      : Icons.work_outline_rounded,
                  color: fox.roleProvider.foreground,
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
                    if (label != null) ...[
                      const SizedBox(height: 4),
                      StatusChip(
                        label: label,
                        colors: listingStatusPair(fox, listing.status),
                      ),
                    ],
                  ],
                ),
              ),
              if (onChanged != null)
                Semantics(
                  label: l10n.providerSwitchLabel(listing.name),
                  child: Switch(
                    value: on,
                    activeTrackColor: fox.success,
                    onChanged: busy ? null : onChanged,
                  ),
                )
              else
                Icon(Icons.chevron_right_rounded, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}
