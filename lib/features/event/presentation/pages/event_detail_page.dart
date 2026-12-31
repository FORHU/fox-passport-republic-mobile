import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/event/data/event_repository.dart';
import 'package:flutter_template/features/event/data/waitlist_repository.dart';
import 'package:flutter_template/features/event/domain/waitlist_status.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/favorites/favorites_repository.dart';
import 'package:flutter_template/shared/video/listing_video.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/shared/widgets/location_card.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One event package. The citizen sees what it is made of, switches off the
/// optional parts they do not want (the price follows), then picks a date.
class EventDetailPage extends ConsumerStatefulWidget {
  const EventDetailPage({required this.item, super.key});

  /// The row the citizen tapped; it names the event while the rest loads.
  final CatalogItem item;

  @override
  ConsumerState<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends ConsumerState<EventDetailPage> {
  /// Optional items switched off.
  final Set<String> _excluded = {};

  /// Joining or leaving the waitlist is on its way.
  bool _waitlistBusy = false;

  // Mock mode has no favorites endpoint, so the toggle only lives here.
  bool _mockSaved = false;

  Future<void> _toggleSaved(bool saved) async {
    if (AppConfig.instance.useMock) {
      setState(() => _mockSaved = !_mockSaved);
      return;
    }
    if (ref.read(authControllerProvider).user == null) {
      showTopToast(context, context.l10n.signInToContinue);
      return;
    }
    try {
      final repository = ref.read(favoritesRepositoryProvider);
      if (saved) {
        await repository.remove(widget.item);
      } else {
        await repository.add(widget.item);
      }
      ref.invalidate(favoriteIdsProvider);
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    }
  }

  /// Copies the event's link; it opens this page in the app.
  Future<void> _share() async {
    final l10n = context.l10n;
    await Clipboard.setData(
      ClipboardData(
        text: '${AppConfig.instance.webAppUrl}'
            '${RouteNames.eventById(widget.item.id)}',
      ),
    );
    if (mounted) showTopToast(context, l10n.publicEventLinkCopied);
  }

  /// Joins the waitlist, or leaves it when already on it.
  Future<void> _toggleWaitlist(WaitlistStatus status) async {
    final l10n = context.l10n;
    if (ref.read(authControllerProvider).user == null) {
      showTopToast(context, l10n.signInToContinue);
      return;
    }
    setState(() => _waitlistBusy = true);
    final controller = ref.read(waitlistProvider(widget.item.id).notifier);
    try {
      if (status.isOnWaitlist) {
        await controller.leave();
        if (mounted) showTopToast(context, l10n.eventWaitlistLeft);
      } else {
        await controller.join();
        if (mounted) showTopToast(context, l10n.eventWaitlistJoined);
      }
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.eventWaitlistFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _waitlistBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(eventPackageProvider(widget.item));
    final saved = AppConfig.instance.useMock
        ? _mockSaved
        : ref
                .watch(favoriteIdsProvider)
                .asData
                ?.value
                .contains(widget.item.id) ??
            false;

    return Scaffold(
      backgroundColor: context.fox.ground,
      body: async.when(
        // The photo at once, so one carried over from a card lands on it.
        loading: () => DetailLoading(
          item: widget.item,
          photoHeight: _Header.photoHeight,
          showBack: true,
        ),
        error: (_, __) => _Failed(
          title: widget.item.title,
          message: l10n.eventLoadFailed,
          retry: l10n.retry,
          onRetry: () => ref.invalidate(eventPackageProvider(widget.item)),
        ),
        data: (package) => _Loaded(
          item: widget.item,
          package: package,
          excluded: _excluded,
          waitlistBusy: _waitlistBusy,
          onWaitlist: _toggleWaitlist,
          saved: saved,
          // A sample row has no server-side event to save or link to.
          onSave: package.isSample ? null : () => _toggleSaved(saved),
          onShare: package.isSample || AppConfig.instance.webAppUrl.isEmpty
              ? null
              : _share,
          onToggle: (id, {required included}) => setState(() {
            if (included) {
              _excluded.remove(id);
            } else {
              _excluded.add(id);
            }
          }),
        ),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({
    required this.title,
    required this.message,
    required this.retry,
    required this.onRetry,
  });

  final String title;
  final String message;
  final String retry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.display(size: 18)),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: AppTypography.body(color: context.fox.muted),
                  ),
                  TextButton(onPressed: onRetry, child: Text(retry)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.item,
    required this.package,
    required this.excluded,
    required this.onToggle,
    required this.waitlistBusy,
    required this.onWaitlist,
    required this.saved,
    required this.onSave,
    required this.onShare,
  });

  final CatalogItem item;
  final EventPackage package;
  final Set<String> excluded;
  final bool waitlistBusy;

  /// Joins or leaves the waitlist, whichever applies to the given status.
  final void Function(WaitlistStatus status) onWaitlist;
  final void Function(String id, {required bool included}) onToggle;

  /// The event is in the citizen's saved list.
  final bool saved;

  /// Saves or unsaves the event; null hides the button.
  final VoidCallback? onSave;

  /// Copies the event's link; null hides the button.
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final quote = package.quote(excluded);
    // A sample row has no server-side event, so no waitlist.
    final waitlist = package.isSample
        ? const WaitlistStatus()
        : ref.watch(waitlistProvider(item.id)).value ?? const WaitlistStatus();
    // The package's booking window (api#675), for this viewer. Display only:
    // the API decides, and the booking flow shows its refusal if this is
    // stale. A sample row has no window.
    final opening = package.isSample
        ? const BookingOpening.open()
        : package.bookingOpening(
            identityVerified:
                ref.watch(authControllerProvider).user?.isIdentityVerified ??
                    false,
            now: DateTime.now(),
          );
    final openingNotice = _openingNotice(context, package, opening);
    // A spot held for you (api#865) is counted as taken, but it's yours.
    final held = waitlist.isHeld;
    final bookable =
        package.isPriced && (!package.isFull || held) && opening.isOpen;
    // The only thing left to do on a full event is to wait for a place.
    final waiting = package.isFull && !package.isSample && !held;
    // Every event has a venue (api#477) or the host's own Place: name it
    // wherever the place shows.
    final venueName = package.items
            .where((i) => i.kind == PackageItemKind.venue && i.name.isNotEmpty)
            .firstOrNull
            ?.name ??
        package.placeName;
    final city = [
      package.city,
      package.state,
    ].whereType<String>().where((p) => p.isNotEmpty).join(', ');
    final place = [
      venueName,
      city,
    ].whereType<String>().where((p) => p.isNotEmpty).join(' · ');
    final category = package.category;
    final required = package.items.where((i) => !i.isOptional).toList();
    final optional = package.optionalItems;
    final startAt = item.eventStartAt;
    final includedCount = package.items.length -
        optional.where((i) => excluded.contains(i.id)).length;

    String format(num amount) =>
        money.format(amount, package.currency, locale: locale);

    // The board's eyebrow: what kind of night it is, then where.
    final eyebrow = [
      if (category != null && category.isNotEmpty) categoryLabel(category),
      if (package.city != null && package.city!.isNotEmpty) package.city!,
    ].join(' · ');

    // When / Price / Where / Spots. A fact the event does not have is left
    // out rather than guessed.
    final facts = [
      _Fact(
        icon: Icons.schedule_rounded,
        label: l10n.joinFactWhen,
        value: startAt == null
            ? l10n.joinWhenYouPick
            : '${DateFormat.MMMEd(locale).format(startAt)} · '
                '${DateFormat.jm(locale).format(startAt)}',
        // The booking flow's first step lists the free days.
        sub: startAt == null ? l10n.eventWhenSub : null,
      ),
      if (package.isPriced)
        _Fact(
          icon: Icons.payments_outlined,
          label: l10n.joinFactPrice,
          value: format(quote.total),
          // Per day or per event (api#858).
          sub: package.billing == 'per_event'
              ? l10n.packagePerEvent
              : l10n.packagePerDay,
        ),
      if (place.isNotEmpty)
        _Fact(
          icon: Icons.place_outlined,
          label: l10n.joinFactWhere,
          value: venueName ?? city,
          // The city under the venue's name; alone, the city is the value.
          sub: venueName != null && city.isNotEmpty ? city : null,
        ),
      if (package.spotsLeft != null)
        _Fact(
          icon: Icons.event_seat_outlined,
          label: l10n.joinFactSpots,
          value: package.isFull
              ? l10n.joinFull
              : l10n.eventSpotsLeft(package.spotsLeft!),
        ),
    ];

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              _Header(
                item: item,
                title: package.name.isEmpty ? item.title : package.name,
                photoUrl: package.imageUrl ?? item.imageUrl,
                actions: [
                  if (onShare case final share?)
                    FoxIconButton(
                      key: const Key('event-share'),
                      icon: Icons.ios_share_rounded,
                      tooltip: l10n.publicEventShare,
                      variant: FoxIconButtonVariant.onMedia,
                      onPressed: share,
                    ),
                  if (onSave case final save?)
                    FoxIconButton(
                      key: const Key('event-save'),
                      icon: saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: saved
                          ? l10n.searchRemoveSavedItem
                          : l10n.searchSaveItem,
                      variant: FoxIconButtonVariant.onMedia,
                      onPressed: save,
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow.isNotEmpty) ...[
                        EyebrowLabel(eyebrow, color: fox.primaryStrong),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        package.name.isEmpty ? item.title : package.name,
                        style: AppTypography.display(size: 26, color: fox.ink),
                      ),
                      if (package.description != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          package.description!,
                          style: AppTypography.body(color: fox.muted),
                        ),
                      ],
                      if (package.hostName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.eventHostedBy(package.hostName!),
                          style: AppTypography.body(size: 13, color: fox.muted),
                        ),
                      ],
                      if (package.isSample) ...[
                        const SizedBox(height: 10),
                        EyebrowLabel(l10n.eventSampleNote),
                      ],
                      if (package.videoUrl != null) ...[
                        const SizedBox(height: 16),
                        ListingVideo(url: package.videoUrl!),
                      ],
                      const SizedBox(height: 18),
                      _FactGrid(facts: facts),
                      if (package.unavailableItemCount > 0) ...[
                        const SizedBox(height: 12),
                        _Notice(
                          text: l10n.eventUnavailableItems(
                            package.unavailableItemCount,
                          ),
                        ),
                      ],
                      LocationCard(
                        title: l10n.whereYoullBe,
                        place: place,
                        lat: package.lat,
                        lng: package.lng,
                      ),
                      if (package.items.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.eventIncluded,
                                style: AppTypography.display(
                                  size: 18,
                                  color: fox.ink,
                                ),
                              ),
                            ),
                            Text(
                              l10n.eventIncludedCount(
                                includedCount,
                                package.items.length,
                              ),
                              style: AppTypography.body(
                                size: 12,
                                color: fox.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final it in required)
                          _ItemRow(
                            item: it,
                            included: true,
                            price: null,
                            trailing: EyebrowLabel(l10n.eventRequiredLabel),
                          ),
                        if (optional.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            package.billing == 'per_event'
                                ? l10n.eventOptionalHintPerEvent
                                : l10n.eventOptionalHint,
                            style: AppTypography.body(
                              size: 12,
                              color: fox.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final it in optional)
                            _ItemRow(
                              item: it,
                              included: !excluded.contains(it.id),
                              // Leaving it out doesn't lower a per-event
                              // price (api#858).
                              price: package.billing == 'per_event'
                                  ? null
                                  // What it adds to the total, fees
                                  // included.
                                  : format(it.charge?.total ?? it.price),
                              trailing: Switch(
                                value: !excluded.contains(it.id),
                                activeThumbColor: fox.onPrimary,
                                activeTrackColor: fox.primaryStrong,
                                onChanged: (v) => onToggle(it.id, included: v),
                              ),
                            ),
                        ],
                      ],
                      if (held) ...[
                        const SizedBox(height: 16),
                        _Notice(
                          text: l10n.eventWaitlistHeld(
                            DateFormat.jm(
                              Localizations.localeOf(context).toString(),
                            ).format(waitlist.heldUntil!),
                          ),
                        ),
                      ] else if (package.isFull) ...[
                        const SizedBox(height: 16),
                        _Notice(
                          text: !waiting
                              ? l10n.eventFull
                              : waitlist.isOnWaitlist
                                  ? (waitlist.position == null
                                      ? l10n.eventWaitlistOnNoPlace
                                      : l10n.eventWaitlistOn(
                                          waitlist.position!,
                                          waitlist.totalWaiting,
                                        ))
                                  : l10n.eventWaitlistFull,
                        ),
                      ] else if (waitlist.isOnWaitlist) ...[
                        const SizedBox(height: 16),
                        _Notice(text: l10n.eventWaitlistOpened),
                      ] else if (!package.isPriced) ...[
                        const SizedBox(height: 16),
                        _Notice(text: l10n.eventNotPriced),
                      ] else if (openingNotice != null) ...[
                        const SizedBox(height: 16),
                        _Notice(text: openingNotice),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          note: excluded.isEmpty
              ? null
              : l10n.eventRemoved(
                  package.optionalItems
                      .where((i) => excluded.contains(i.id))
                      .length,
                ),
          cta: waiting
              ? (waitlist.isOnWaitlist
                  ? l10n.eventWaitlistLeave
                  : l10n.eventWaitlistJoin)
              : package.isPriced
                  ? l10n.joinImIn(format(quote.total))
                  : l10n.eventBook,
          onTap: waiting
              ? (waitlistBusy ? null : () => onWaitlist(waitlist))
              : bookable
                  ? () => context.push(
                        RouteNames.book,
                        extra: EventBookingArgs(
                          item: item,
                          package: package,
                          excluded: {...excluded},
                        ),
                      )
                  : null,
        ),
      ],
    );
  }
}

/// The package photo with back, share and save on it. As the page scrolls it
/// shrinks into a bar that keeps them, and the package name, on screen
/// (mobile#713).
class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.title,
    required this.photoUrl,
    required this.actions,
  });

  static const double photoHeight = 300;
  static const double barHeight = 64;

  final String title;

  /// The listing, so its photo carries over from the card (mobile#785).
  final CatalogItem item;
  final String? photoUrl;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: barHeight,
      expandedHeight: math.max(barHeight, photoHeight - top),
      backgroundColor: fox.ground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 64,
      leading: Center(
        child: FoxIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: l10n.bookBack,
          variant: FoxIconButtonVariant.onMedia,
          onPressed: () => context.pop(),
        ),
      ),
      actions: [
        for (final action in actions) ...[action, const SizedBox(width: 8)],
        const SizedBox(width: 4),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, box) {
          // The name joins the bar once the photo is mostly gone.
          final min = top + barHeight;
          final max = top + math.max(barHeight, photoHeight - top);
          final collapsed = box.maxHeight <= min + (max - min) * 0.25;
          return Stack(
            fit: StackFit.expand,
            children: [
              FlexibleSpaceBar(
                background: ListingHero(
                  item: item,
                  child: PhotoBox(
                    url: photoUrl,
                    height: photoHeight,
                    radius: 0,
                  ),
                ),
              ),
              Positioned(
                left: 72,
                right: 72 + 52.0 * actions.length,
                top: top,
                height: barHeight,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: collapsed
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            key: const Key('event-header-title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.display(
                              size: 17,
                              color: fox.ink,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// What the package page says about when booking opens for this viewer
/// (api#675), in their local time; null when there's nothing to say.
String? _openingNotice(
  BuildContext context,
  EventPackage package,
  BookingOpening opening,
) {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toString();
  String when(DateTime at) {
    final local = at.toLocal();
    return '${DateFormat.MMMEd(locale).format(local)} · '
        '${DateFormat.jm(locale).format(local)}';
  }

  final publicAt = package.publicOpenAt;
  if (opening.isOpen) {
    return opening.earlyAccess && publicAt != null
        ? l10n.eventBookingEarlyAccess(when(publicAt))
        : null;
  }
  final opensAt = opening.opensAt!;
  if (opening.verifiedCanBookNow) {
    return l10n.eventBookingVerifiedNow(when(opensAt));
  }
  final priorityAt = package.priorityOpenAt;
  // Not verified, before the priority date: both dates, so they know
  // verifying their ID lets them book earlier.
  if (priorityAt != null && opensAt == publicAt) {
    return l10n.eventBookingOpensWithPriority(when(opensAt), when(priorityAt));
  }
  return l10n.eventBookingOpensOn(when(opensAt));
}

/// One cell of the fact grid: an icon, a small label and the value.
class _Fact {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
  });

  final IconData icon;
  final String label;
  final String value;

  /// A short second line under the value, when the event has one.
  final String? sub;
}

/// The board's 2 x 2 facts; fewer cells when the event has fewer facts.
class _FactGrid extends StatelessWidget {
  const _FactGrid({required this.facts});

  final List<_Fact> facts;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in facts)
              Container(
                width: width,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: fox.surface,
                  borderRadius: AppRadius.brTile,
                  border: Border.all(color: fox.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(f.icon, size: 15, color: fox.primaryStrong),
                        const SizedBox(width: 6),
                        Flexible(child: EyebrowLabel(f.label)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f.value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 14, color: fox.ink),
                    ),
                    if (f.sub case final sub?) ...[
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.included,
    required this.price,
    required this.trailing,
  });

  final PackageItem item;
  final bool included;
  final String? price;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final icon = switch (item.kind) {
      PackageItemKind.venue => Icons.apartment_rounded,
      PackageItemKind.gear => Icons.speaker_outlined,
      PackageItemKind.service => Icons.room_service_outlined,
    };
    final color = included ? fox.ink : fox.faint;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brTile,
        border: Border.all(color: fox.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: included ? fox.primaryStrong : color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 14, color: color).copyWith(
                    decoration: included ? null : TextDecoration.lineThrough,
                  ),
                ),
                if (price != null)
                  Text(
                    price!,
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final colors = fox.statusPending;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.brTile,
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body(size: 13, color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sticky bar: "I'm in · ₱350", or the waitlist when the event is full.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.cta, required this.onTap, this.note});

  final String? note;
  final String cta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final note = this.note;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (note != null) ...[
              Text(note, style: AppTypography.body(size: 12, color: fox.muted)),
              const SizedBox(height: 8),
            ],
            FoxButton(label: cta, onPressed: onTap, height: 52, expand: true),
          ],
        ),
      ),
    );
  }
}
