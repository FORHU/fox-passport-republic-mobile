import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';

/// A venue's or event's status word as the person reads it, or null for one
/// the app does not know.
String? listingStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'draft' => l10n.listingStatusDraft,
      'pending' => l10n.listingStatusPending,
      'available' || 'published' || 'reserved' => l10n.listingStatusLive,
      'rejected' => l10n.listingStatusRejected,
      'archived' || 'paused' => l10n.listingStatusArchived,
      _ => null,
    };

/// The chip colours of a status: live is green, waiting for review is gold,
/// rejected is red, anything else is quiet.
FoxPair listingStatusPair(FoxColors fox, String status) => switch (status) {
      'available' || 'published' || 'reserved' => fox.statusLive,
      'rejected' => FoxPair(fox.danger.withValues(alpha: 0.12), fox.danger),
      'pending' => fox.statusPending,
      _ => fox.statusDraft,
    };
