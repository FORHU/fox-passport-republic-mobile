import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/waitlist/my_waitlist.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The full event packages the person is waiting for (mobile#656), apart from
/// their bookings. Nothing while there are none or they are still loading.
class WaitlistSection extends ConsumerStatefulWidget {
  const WaitlistSection({super.key});

  @override
  ConsumerState<WaitlistSection> createState() => _WaitlistSectionState();
}

class _WaitlistSectionState extends ConsumerState<WaitlistSection> {
  /// The waitlists being left right now.
  final _leaving = <String>{};

  Future<void> _leave(WaitlistMembership entry) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.waitlistLeaveTitle),
        content: Text(l10n.waitlistLeaveBody(entry.packageName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.waitlistStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.eventWaitlistLeave),
          ),
        ],
      ),
    );
    if (sure != true || !mounted || _leaving.contains(entry.id)) return;
    setState(() => _leaving.add(entry.id));
    try {
      await ref.read(myWaitlistProvider.notifier).leave(entry.id);
      if (mounted) showTopToast(context, l10n.eventWaitlistLeft);
    } on Exception catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.eventWaitlistFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _leaving.remove(entry.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final waitlist = ref.watch(myWaitlistProvider);
    final entries = waitlist.value;
    if (entries == null && waitlist.hasError) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.waitlistLoadFailed,
                style: AppTypography.body(size: 13, color: fox.muted),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(myWaitlistProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(l10n.waitlistTitle),
          const SizedBox(height: 4),
          Text(
            l10n.waitlistNote,
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
          const SizedBox(height: 10),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _WaitlistCard(
                entry: e,
                onOpen: () =>
                    unawaited(context.push(RouteNames.eventById(e.packageId))),
                onLeave:
                    _leaving.contains(e.id) ? null : () => unawaited(_leave(e)),
              ),
            ),
        ],
      ),
    );
  }
}

class _WaitlistCard extends StatelessWidget {
  const _WaitlistCard({
    required this.entry,
    required this.onOpen,
    required this.onLeave,
  });

  final WaitlistMembership entry;
  final VoidCallback onOpen;

  /// Null while leaving.
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final where = {entry.placeName, entry.city}.nonNulls.join(', ');
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brSection,
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoBox(url: entry.photoUrl, width: 56, height: 56, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.packageName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 15, color: fox.ink),
                    ),
                    if (where.isNotEmpty)
                      Text(
                        where,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                    if (entry.heldUntil case final until?
                        when until.isAfter(DateTime.now()))
                      Text(
                        l10n.waitlistHeldUntil(
                          DateFormat.jm(locale).format(until),
                        ),
                        key: Key('waitlist-held-${entry.id}'),
                        style: AppTypography.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: fox.primaryStrong,
                        ),
                      )
                    else if (entry.joinedAt case final joined?)
                      Text(
                        l10n.waitlistJoinedOn(
                          DateFormat.yMMMd(locale).format(joined),
                        ),
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                    TextButton(
                      key: Key('waitlist-leave-${entry.id}'),
                      onPressed: onLeave,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(44, 44),
                        foregroundColor: fox.primaryText,
                      ),
                      child: Text(l10n.eventWaitlistLeave),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: fox.faint),
            ],
          ),
        ),
      ),
    );
  }
}
