import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// "Free · 8 spots left" or "Free · Full".
String publicEventSpots(BuildContext context, PublicEvent event) => event.isFull
    ? context.l10n.publicEventsFreeFull
    : context.l10n.publicEventsFreeSpots(event.spotsLeft);

/// The month and day on a small tile, as on a ticket stub.
class PublicEventDate extends StatelessWidget {
  const PublicEventDate({
    required this.date,
    this.width = 64,
    this.height = 80,
    super.key,
  });

  final DateTime date;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.borderStrong),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.MMM(locale).format(date).toUpperCase(),
            style: AppTypography.label(color: AppColors.textSecondary),
          ),
          Text(
            DateFormat.d(locale).format(date),
            style: AppTypography.display(size: 24),
          ),
        ],
      ),
    );
  }
}

/// One free event in the list: its photo (else the date), name, when, where
/// and spots left.
class PublicEventTile extends StatelessWidget {
  const PublicEventTile({required this.event, required this.onTap, super.key});

  final PublicEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final where = event.where;
    final photo = event.photoUrl;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brCard,
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // The photo, when the package or venue has one (api#601);
              // the day moves into the line below it.
              if (photo != null)
                PhotoBox(url: photo, width: 64, height: 80, radius: 12)
              else
                PublicEventDate(date: event.startAt),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat(
                        photo != null ? 'EEE, d MMM · h:mm a' : 'EEE, h:mm a',
                        locale,
                      ).format(event.startAt),
                      style: AppTypography.body(
                        size: 12,
                      ),
                    ),
                    if (where != null)
                      Text(
                        where,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                        ),
                      ),
                    Text(
                      publicEventSpots(context, event),
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
                semanticLabel: '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home's "Free events to join" row (screen 9 of the public-events design).
/// Takes no room while public events are off, loading, failing or empty.
class FreeEventsRow extends ConsumerWidget {
  const FreeEventsRow({required this.title, super.key});

  /// The section heading, drawn by Home so it matches its other rows.
  final Widget Function(VoidCallback onSeeAll) title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(publicEventsProvider).value ?? const [];
    if (events.isEmpty) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        title(() => context.push(RouteNames.publicEvents)),
        const SizedBox(height: 12),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final event = events[i];
              return SizedBox(
                width: 176,
                child: InkWell(
                  borderRadius: AppRadius.brMd,
                  onTap: () => context.push(RouteNames.publicEvent(event.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 96,
                        padding: const EdgeInsets.all(8),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.brMd,
                          border: Border.all(color: AppColors.borderStrong),
                          // The package's or venue's photo behind the date
                          // and the Free label (api#601).
                          image: event.photoUrl == null
                              ? null
                              : DecorationImage(
                                  image: NetworkImage(event.photoUrl!),
                                  fit: BoxFit.cover,
                                  onError: (_, __) {},
                                ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            PublicEventDate(
                              date: event.startAt,
                              width: 52,
                              height: 56,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: AppRadius.brPill,
                              ),
                              child: Text(
                                context.l10n.publicEventsFree,
                                style: AppTypography.body(
                                  size: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(size: 15),
                      ),
                      Text(
                        event.city ??
                            DateFormat('EEE, d MMM', locale)
                                .format(event.startAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
