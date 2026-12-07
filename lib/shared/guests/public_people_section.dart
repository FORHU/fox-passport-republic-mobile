import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The top of the citizen's guest list for a public event (screens 7, 8 and
/// 17 of the public-events design): public with how many open spots are
/// taken and a way to make it private; once private, how the people who
/// joined answered. Nothing while public events are off, or for a private
/// event nobody joined.
class PublicPeopleSection extends ConsumerStatefulWidget {
  const PublicPeopleSection({
    required this.bookingId,
    required this.joined,
    super.key,
  });

  final String bookingId;

  /// The guests who joined from the public list.
  final List<Guest> joined;

  @override
  ConsumerState<PublicPeopleSection> createState() =>
      _PublicPeopleSectionState();
}

class _PublicPeopleSectionState extends ConsumerState<PublicPeopleSection> {
  bool _busy = false;

  Future<void> _makePrivate() async {
    final l10n = context.l10n;
    final sure = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.peopleMakePrivateTitle,
                style: AppTypography.display(size: 20),
              ),
              const SizedBox(height: 8),
              Text(l10n.peopleMakePrivateBody, style: AppTypography.body()),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.brMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  l10n.peopleMakePrivateAsk(widget.joined.length),
                  style: AppTypography.body(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: l10n.peopleMakePrivate,
                onPressed: () => Navigator.of(sheet).pop(true),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.peopleKeepPublic,
                onPressed: () => Navigator.of(sheet).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    String? failed;
    try {
      await ref
          .read(visibilityRepositoryProvider)
          .save(widget.bookingId, const EventVisibility());
    } on Object {
      failed = l10n.peopleChangeFailed;
    }
    if (!mounted) return;
    ref
      ..invalidate(bookingVisibilityProvider(widget.bookingId))
      ..invalidate(bookingGuestsProvider(widget.bookingId));
    setState(() => _busy = false);
    showTopToast(context, failed ?? l10n.peopleMadePrivate);
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(publicEventsEnabledProvider)) return const SizedBox.shrink();
    final visibility =
        ref.watch(bookingVisibilityProvider(widget.bookingId)).value;
    if (visibility == null) return const SizedBox.shrink();
    final joined = widget.joined;
    if (!visibility.isPublic && joined.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final staying = joined.where((g) => g.stays ?? false).length;
    final waiting =
        joined.where((g) => g.askedToStay && g.stays == null).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            child: Row(
              children: [
                Icon(
                  visibility.isPublic ? Icons.public : Icons.lock_outline,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visibility.isPublic
                            ? l10n.peoplePublic
                            : l10n.peoplePrivate,
                        style: AppTypography.display(),
                      ),
                      Text(
                        visibility.isPublic
                            ? l10n.peopleSpotsTaken(
                                joined.length,
                                joined.length + visibility.openSpots,
                              )
                            : l10n.peoplePrivateAsked(joined.length),
                        style: AppTypography.body(size: 12),
                      ),
                      // People who left on their own (mobile#577).
                      if (visibility.leftCount > 0)
                        Text(
                          l10n.peopleLeft(visibility.leftCount),
                          key: const Key('people-left'),
                          style: AppTypography.body(size: 12),
                        ),
                    ],
                  ),
                ),
                if (visibility.isPublic)
                  TextButton(
                    onPressed: _busy ? null : () => unawaited(_makePrivate()),
                    child: Text(
                      l10n.peopleMakePrivate,
                      style: AppTypography.display(size: 14),
                    ),
                  ),
              ],
            ),
          ),
          if (!visibility.isPublic) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _Stat(count: staying, label: l10n.peopleStaying),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat(count: waiting, label: l10n.peopleNoAnswer),
                ),
              ],
            ),
          ],
          if (joined.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.peopleJoinedTitle, style: AppTypography.display()),
            const SizedBox(height: 8),
            _Card(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < joined.length; i++)
                    _Person(guest: joined[i], first: i == 0),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count', style: AppTypography.display(size: 20)),
          Text(label, style: AppTypography.body(size: 12)),
        ],
      ),
    );
  }
}

/// One person who joined, with where they stand.
class _Person extends StatelessWidget {
  const _Person({required this.guest, required this.first});

  final Guest guest;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (guest) {
      Guest(stays: true) => (l10n.peopleStaying, AppColors.success),
      Guest(askedToStay: true) => (l10n.peopleNoAnswer, AppColors.warning),
      _ => (l10n.peopleJoined, AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: first
            ? null
            : const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.surfaceRaised,
              child: Text(
                guest.initials,
                style: AppTypography.display(size: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              guest.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.display(size: 15),
            ),
          ),
          Text(label, style: AppTypography.body(size: 12, color: color)),
        ],
      ),
    );
  }
}
