import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/foxer/data/foxer_repository.dart';
import 'package:flutter_template/features/foxer/presentation/widgets/foxer_reputation_panel.dart';
import 'package:flutter_template/features/foxer/presentation/widgets/foxer_specialties.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/follow/follow_button.dart';
import 'package:flutter_template/shared/foxers/foxer_profile.dart';
import 'package:flutter_template/shared/foxers/foxer_roles.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_template/shared/widgets/paws.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// A Foxer's Passport as a visitor sees it (`HANDOFF.md` Phase 9, also the
/// poster profile of Phase 3): the centred header with role chips, Follow
/// and Message, a Match me strip, then role-first tabs (Venues, Services and
/// Gear, or Packages) and Reviews.
class FoxerProfilePage extends ConsumerWidget {
  const FoxerProfilePage({required this.item, this.reviewsOf, super.key});

  /// The row that was tapped; it names the Foxer while the rest loads.
  final CatalogItem item;

  /// The reviews of one listing, drawn by Reviews (passed in by the route,
  /// so this feature does not import it). Without it, Reviews shows only the
  /// rating.
  final Widget Function(String listingId)? reviewsOf;

  Future<void> _block(
    BuildContext context,
    WidgetRef ref,
    FoxerProfile profile,
  ) async {
    final blocked = await confirmBlock(
      context,
      ref,
      userId: profile.id,
      name: profile.name,
    );
    if (blocked && context.mounted) context.pop();
  }

  Future<void> _report(
    BuildContext context,
    WidgetRef ref,
    FoxerProfile profile,
  ) =>
      fileReport(
        context,
        ref,
        target: ReportTarget.user,
        id: profile.id,
        title: context.l10n.reportUserTitle,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final async = ref.watch(foxerProfileProvider(item));

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        surfaceTintColor: fox.ground,
        foregroundColor: fox.ink,
        title: Text(
          item.title,
          style: AppTypography.sheetTitle(color: fox.ink),
        ),
        centerTitle: true,
        actions: [
          // A sample row is not a real account, so there is no one to report or
          // block.
          if (async.value case final profile? when !profile.isSample)
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem<void>(
                  onTap: () => unawaited(_report(context, ref, profile)),
                  child: Text(l10n.foxerMenuReport),
                ),
                PopupMenuItem<void>(
                  onTap: () => unawaited(_block(context, ref, profile)),
                  child: Text(l10n.foxerMenuBlock),
                ),
              ],
            ),
        ],
      ),
      body: async.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.foxerLoadFailed,
                style: AppTypography.body(color: fox.muted),
              ),
              TextButton(
                onPressed: () => ref.invalidate(foxerProfileProvider(item)),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (profile) => _Loaded(
          item: item,
          profile: profile,
          reviewsOf: reviewsOf,
        ),
      ),
    );
  }
}

class _Loaded extends ConsumerStatefulWidget {
  const _Loaded({
    required this.item,
    required this.profile,
    required this.reviewsOf,
  });

  final CatalogItem item;
  final FoxerProfile profile;
  final Widget Function(String listingId)? reviewsOf;

  @override
  ConsumerState<_Loaded> createState() => _LoadedState();
}

class _LoadedState extends ConsumerState<_Loaded> {
  bool _opening = false;
  int _tab = 0;

  Future<void> _message() async {
    final l10n = context.l10n;
    final profile = widget.profile;
    if (profile.isSample) {
      showTopToast(context, l10n.messageSampleFoxer);
      return;
    }
    setState(() => _opening = true);
    try {
      final id =
          await ref.read(messagesRepositoryProvider).startWithUser(profile.id);
      ref.invalidate(conversationsProvider);
      if (mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.messageStartFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _openOffer(CatalogItem offer) {
    switch (offer.kind) {
      case CatalogKind.events:
        unawaited(context.push(RouteNames.eventDetail, extra: offer));
      case CatalogKind.venues:
        unawaited(context.push(RouteNames.venueDetail, extra: offer));
      case CatalogKind.gear:
      case CatalogKind.services:
        // A sample row has no real item behind it to book.
        if (offer.isSample) {
          showTopToast(context, context.l10n.comingSoonDetails);
        } else {
          unawaited(context.push(RouteNames.itemBooking, extra: offer));
        }
      case CatalogKind.foxers:
        // An offer is something to book, never a person.
        showTopToast(context, context.l10n.comingSoonDetails);
    }
  }

  /// The tabs, role first: what each role offers, then Reviews.
  List<(String, List<CatalogItem>)> _tabs(AppLocalizations l10n) {
    final offers = widget.profile.offers;
    List<CatalogItem> of(CatalogKind kind) => [
          for (final o in offers)
            if (o.kind == kind) o,
        ];
    final kinds = <CatalogKind>[
      for (final role in FoxerRole.of(widget.profile.roles))
        ...switch (role) {
          FoxerRole.venue => [CatalogKind.venues],
          FoxerRole.provider => [CatalogKind.services, CatalogKind.gear],
          FoxerRole.event => [CatalogKind.events],
          FoxerRole.coordinator => const <CatalogKind>[],
        },
      // Anything offered under a role the list above does not name.
      for (final o in offers) o.kind,
    ];
    final seen = <CatalogKind>{};
    return [
      for (final kind in kinds)
        if (kind != CatalogKind.foxers && seen.add(kind) && of(kind).isNotEmpty)
          (_tabLabel(l10n, kind), of(kind)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final profile = widget.profile;
    final roles = FoxerRole.of(profile.roles);
    final tabs = _tabs(l10n);
    final tab = _tab.clamp(0, tabs.length);
    final first = profile.name.split(' ').first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Center(
          child: FoxAvatar(
            name: profile.name,
            imageUrl: profile.imageUrl,
            size: 88,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                profile.name,
                textAlign: TextAlign.center,
                style: AppTypography.display(size: 20, color: fox.ink),
              ),
            ),
            if (profile.verified) ...[
              const SizedBox(width: 6),
              const VerifiedTick(),
            ],
          ],
        ),
        if (roles.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final role in roles)
                RoleChip(
                  label: role.label(l10n),
                  colors: role.colors(fox),
                  foxer: role.isFoxer,
                ),
            ],
          ),
        ],
        if (profile.place.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            profile.place,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (profile.rating != null) ...[
              PawsRow(paws: profile.rating!, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                profile.rating == null
                    ? l10n.searchNew
                    : '${profile.rating!.toStringAsFixed(1)} · '
                        '${l10n.foxerReviews(profile.reviewCount)}',
                style: AppTypography.body(color: fox.ink),
              ),
            ),
          ],
        ),
        // A sample row is not a real account, so there is no one to follow
        // and nothing to say about how they are doing.
        if (!profile.isSample) ...[
          FoxerReputationPanel(userId: profile.id),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            if (!profile.isSample) ...[
              Expanded(child: FollowButton(userId: profile.id)),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: FoxButton(
                label: l10n.foxerMessage,
                icon: Icons.chat_bubble_outline_rounded,
                variant: FoxButtonVariant.secondary,
                expand: true,
                onPressed: _opening ? null : _message,
              ),
            ),
          ],
        ),
        if (profile.isSample) ...[
          const SizedBox(height: 8),
          Text(
            l10n.foxerSampleNote.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTypography.eyebrow(color: fox.muted),
          ),
        ],
        FoxerSpecialties(specialties: profile.specialties),
        const SizedBox(height: 16),
        _CtaStrip(
          line: _ctaLine(l10n, roles, first),
          action: l10n.foxerMatchMe,
          onAction: () => context.push(RouteNames.match, extra: widget.item),
        ),
        const SizedBox(height: 16),
        UnderlineTabBar(
          labels: [for (final (label, _) in tabs) label, l10n.foxerTabReviews],
          selected: tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 16),
        if (tab < tabs.length)
          _OfferList(
            kind: tabs[tab].$2.first.kind,
            offers: tabs[tab].$2,
            onOpen: _openOffer,
          )
        else
          _ReviewsTab(
            profile: profile,
            reviewsOf: widget.reviewsOf,
          ),
      ],
    );
  }

  String _ctaLine(AppLocalizations l10n, List<FoxerRole> roles, String first) {
    final venues = [
      for (final o in widget.profile.offers)
        if (o.kind == CatalogKind.venues) o,
    ];
    if (roles.contains(FoxerRole.event)) return l10n.foxerCtaEvent(first);
    if (roles.contains(FoxerRole.venue) && venues.isNotEmpty) {
      return l10n.foxerCtaVenues(venues.length);
    }
    if (roles.contains(FoxerRole.provider)) return l10n.foxerCtaPackages(first);
    return l10n.foxerCtaEvent(first);
  }

  static String _tabLabel(AppLocalizations l10n, CatalogKind kind) =>
      switch (kind) {
        CatalogKind.events => l10n.foxerTabPackages,
        CatalogKind.venues => l10n.foxerTabVenues,
        CatalogKind.gear => l10n.foxerTabGear,
        CatalogKind.services => l10n.foxerTabServices,
        CatalogKind.foxers => l10n.searchFoxers,
      };
}

/// The visitor's way in: one line for the role, and Match me.
class _CtaStrip extends StatelessWidget {
  const _CtaStrip({
    required this.line,
    required this.action,
    required this.onAction,
  });

  final String line;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fox.primarySoftBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              line,
              style: AppTypography.body(
                size: 13,
                color: fox.primaryText,
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FoxButton(label: action, height: 44, onPressed: onAction),
          ),
        ],
      ),
    );
  }
}

/// One role tab: venue cards, service rows, gear cards or package cards.
class _OfferList extends ConsumerWidget {
  const _OfferList({
    required this.kind,
    required this.offers,
    required this.onOpen,
  });

  final CatalogKind kind;
  final List<CatalogItem> offers;
  final ValueChanged<CatalogItem> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    String? price(CatalogItem o) =>
        catalogPriceLabel(l10n, o, locale: locale, formatter: money);

    if (kind == CatalogKind.gear) {
      return LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final o in offers)
                SizedBox(
                  width: width,
                  child: _GearCard(
                    offer: o,
                    price: price(o),
                    onTap: () => onOpen(o),
                  ),
                ),
            ],
          );
        },
      );
    }
    return Column(
      children: [
        for (final o in offers)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: switch (kind) {
              CatalogKind.events =>
                _PackageCard(offer: o, price: price(o), onTap: () => onOpen(o)),
              CatalogKind.venues =>
                _VenueCard(offer: o, price: price(o), onTap: () => onOpen(o)),
              _ =>
                _ServiceRow(offer: o, price: price(o), onTap: () => onOpen(o)),
            },
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.onTap, required this.child, this.padding});

  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}

/// A venue: 96 thumbnail, name, area, guests and rating, the price.
class _VenueCard extends StatelessWidget {
  const _VenueCard({
    required this.offer,
    required this.price,
    required this.onTap,
  });

  final CatalogItem offer;
  final String? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final facts = [
      if (offer.capacity != null) l10n.foxerUpToGuests(offer.capacity!),
      if (offer.rating != null) '★ ${offer.rating!.toStringAsFixed(1)}',
    ].join(' · ');
    return _Card(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ListingHero(
            item: offer,
            child: PhotoBox(
              url: offer.imageUrl,
              width: 96,
              height: 96,
              radius: 12,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                if (offer.city != null)
                  Text(
                    offer.city!,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
                if (facts.isNotEmpty)
                  Text(
                    facts,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
                if (price != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    price!,
                    style: AppTypography.body(
                      size: 13,
                      color: fox.ink,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A service: its name and price, as a row.
class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.offer,
    required this.price,
    required this.onTap,
  });

  final CatalogItem offer;
  final String? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return _Card(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                if (offer.category != null)
                  Text(
                    categoryLabel(offer.category!),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
          if (price != null) ...[
            const SizedBox(width: 8),
            Text(
              price!,
              style: AppTypography.body(
                size: 13,
                color: fox.ink,
                weight: FontWeight.w700,
              ),
            ),
          ],
          Icon(Icons.chevron_right_rounded, color: fox.muted),
        ],
      ),
    );
  }
}

/// Gear, two to a row: image, name, price.
class _GearCard extends StatelessWidget {
  const _GearCard({
    required this.offer,
    required this.price,
    required this.onTap,
  });

  final CatalogItem offer;
  final String? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return _Card(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ListingHero(
              item: offer,
              child: PhotoBox(url: offer.imageUrl, radius: 0),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                if (price != null)
                  Text(
                    price!,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A package: 16:9 image, title, where, the price and Book.
class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.offer,
    required this.price,
    required this.onTap,
  });

  final CatalogItem offer;
  final String? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return _Card(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ListingHero(
              item: offer,
              child: PhotoBox(url: offer.imageUrl, radius: 0),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                if (offer.venueName != null)
                  Text(
                    offer.venueName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        price ?? '',
                        style: AppTypography.body(
                          size: 13,
                          color: fox.ink,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FoxButton(
                      label: l10n.foxerBook,
                      height: 40,
                      onPressed: onTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reviews: the rating over every review, then reviews of what they list.
class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({required this.profile, required this.reviewsOf});

  final FoxerProfile profile;
  final Widget Function(String listingId)? reviewsOf;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final rating = profile.rating;
    // shortcut: reviews are per venue listing (no per-Foxer endpoint), so
    // this reads the first three venues; switch to one call when the API
    // has it.
    final listings = [
      for (final o in profile.offers)
        if (!o.isSample && o.kind == CatalogKind.venues) o,
    ].take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: fox.line),
          ),
          child: rating == null
              ? Text(
                  l10n.foxerReviewsNone,
                  style: AppTypography.body(color: fox.muted),
                )
              : Row(
                  children: [
                    Text(
                      rating.toStringAsFixed(1),
                      style: AppTypography.bigNumber(color: fox.ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PawsRow(paws: rating),
                          Text(
                            l10n.foxerReviewsFrom(profile.reviewCount),
                            style: AppTypography.body(
                              size: 12,
                              color: fox.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        if (reviewsOf != null)
          for (final o in listings) ...[
            const SizedBox(height: 20),
            Text(o.title, style: AppTypography.cardTitle(color: fox.ink)),
            reviewsOf!(o.id),
          ],
      ],
    );
  }
}
