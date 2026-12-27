import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/change_request_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/reviews/write_review_sheet.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One gear or service booking, for the citizen who booked it or the
/// Supplier whose listing it is (the web's fulfilment pass).
///
/// The citizen can say it arrived, report a problem, and pay the difference
/// on an approved change. The Supplier can answer a change request and
/// cancel when they can't deliver, which refunds the citizen in full.
class ItemBookingDetailPage extends ConsumerWidget {
  const ItemBookingDetailPage({
    required this.kind,
    required this.bookingId,
    super.key,
  });

  /// `asset` or `service`.
  final String kind;
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (kind, bookingId);
    final booking = ref.watch(itemBookingProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemPassTitle)),
      body: booking.when(
        loading: () => const DetailLoading(showPhoto: false),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.itemPassNotFound,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(itemBookingProvider(key)),
        ),
        data: (b) => RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(itemBookingProvider(key))
              ..invalidate(itemEditRequestProvider(key));
            await ref.read(itemBookingProvider(key).future);
          },
          child: _Body(booking: b),
        ),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.booking});

  final ItemBookingRecord booking;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _cancelling = false;

  /// The API has said it is cancelled, though the page may still hold the
  /// booking as it was until the reload arrives.
  bool _cancelled = false;

  /// Posted from here, before the reload says so.
  bool _reviewed = false;

  ItemBookingRecord get booking => widget.booking;

  (String, String) get _key => (booking.kind, booking.id);

  void _refreshCancellationData(ProviderContainer container) {
    container
      ..invalidate(itemBookingProvider(_key))
      ..invalidate(itemEditRequestProvider(_key))
      ..invalidate(myItemBookingsProvider)
      ..invalidate(upcomingTicketsProvider)
      ..invalidate(pastTicketsProvider)
      ..invalidate(receivedItemBookingsProvider);
  }

  /// Opens (or finds) the one-to-one chat with [userId].
  Future<void> _message(BuildContext context, String userId) async {
    final l10n = context.l10n;
    try {
      final id =
          await ref.read(directChatRepositoryProvider).startWithUser(userId);
      if (context.mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException && e.message.isNotEmpty
              ? e.message
              : l10n.messageStartFailed,
        );
      }
    }
  }

  Future<void> _cancel(BuildContext context) async {
    if (_cancelling) return;
    setState(() => _cancelling = true);
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;
    // Held now, so the outcome is told even if the page closes meanwhile.
    final overlay = Overlay.of(context, rootOverlay: true);
    final repository = container.read(itemBookingsRepositoryProvider);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.itemCitizenCancelTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.itemCitizenCancelIntro),
                const SizedBox(height: 12),
                Text(
                  l10n.itemCitizenCancelPolicyHeading,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (booking.cancellationTerms.hasNoPolicy)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      booking.cancellationTerms.hasSnapshot
                          ? l10n.itemCitizenCancelNoPolicySnapshot
                          : l10n.itemCitizenCancelLegacyNoPolicy,
                    ),
                  )
                else ...[
                  if (!booking.cancellationTerms.hasSnapshot)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l10n.itemCitizenCancelLegacyPolicy),
                    ),
                  if (booking.cancellationTerms.name case final name?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(name),
                    ),
                  for (final rule in booking.cancellationTerms.rules)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.itemCitizenCancelPolicyRule(
                          rule.hoursBeforeEvent,
                          rule.refundPercent,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l10n.itemCitizenCancelNoMatchingRule),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.itemCitizenCancelKeep),
            ),
            FilledButton(
              key: const Key('item-pass-citizen-cancel-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.itemCitizenCancelConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final message = await _sendCancel(repository, l10n);
      _refreshCancellationData(container);
      if (overlay.mounted) showTopToastIn(overlay, message);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  /// Cancels once and returns what to tell the citizen. After an error the
  /// booking itself is read again: the API may have cancelled it before the
  /// answer was lost.
  Future<String> _sendCancel(
    ItemBookingsRepository repository,
    AppLocalizations l10n,
  ) async {
    try {
      final result = await repository.cancel(booking.kind, booking.id);
      if (result.bookingStatus != 'cancelled') {
        return l10n.itemCitizenCancelNotCompleted;
      }
      _cancelled = true;
      return _cancelledMessage(
        l10n,
        result.refundStatus,
        result.refundAmount,
      );
    } on Object catch (error) {
      try {
        // Reads are retried; don't leave the citizen waiting for all of them.
        final now = await repository
            .byId(booking.kind, booking.id)
            .timeout(const Duration(seconds: 10));
        if (now.status == 'cancelled') {
          _cancelled = true;
          return _cancelledMessage(
            l10n,
            now.refund?.status,
            now.refund?.amount,
          );
        }
      } on Object {
        // Still unknown: the first error decides what is said.
      }
      return switch (error) {
        NetworkException() => l10n.itemCitizenCancelNotCompleted,
        AppException(:final message) => message,
        _ => l10n.itemCitizenCancelNotCompleted,
      };
    }
  }

  String _cancelledMessage(
    AppLocalizations l10n,
    String? refundStatus,
    num? refundAmount,
  ) =>
      switch (refundStatus) {
        'failed' => l10n.itemCitizenCancelRefundFailed,
        'pending' => l10n.itemCitizenCancelRefundPending,
        'succeeded' when (refundAmount ?? 0) > 0 =>
          l10n.itemCitizenCancelRefundSucceeded(
            formatMoney(refundAmount!, booking.currency),
          ),
        'succeeded' => l10n.itemCitizenCancelRefundNone,
        _ => l10n.itemCitizenCancelRefundUnknown,
      };

  /// Runs [action], says [done] and reloads; a refusal shows the API's words.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
    String done,
  ) async {
    final failed = context.l10n.apiActionFailed;
    try {
      await action();
      if (!context.mounted) return;
      showTopToast(context, done);
    } on PaymentCancelled {
      return;
    } on AppException catch (e) {
      if (context.mounted) showTopToast(context, e.message);
    } on Object {
      if (context.mounted) showTopToast(context, failed);
    }
    ref
      ..invalidate(itemBookingProvider(_key))
      ..invalidate(itemEditRequestProvider(_key))
      ..invalidate(myItemBookingsProvider)
      ..invalidate(receivedItemBookingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(currentUserIdProvider);
    final isCitizen = me != null && me == booking.userId;
    final isSupplier = me != null && me == booking.ownerId;
    final status = _cancelled ? 'cancelled' : booking.status;
    final repo = ref.read(itemBookingsRepositoryProvider);
    final change = ref.watch(itemEditRequestProvider(_key)).asData?.value;
    final dates = DateFormat.yMMMd();
    final lastDay = booking.end.isAfter(booking.start)
        ? lastDayBefore(booking.end)
        : booking.start;
    final sameDay = DateUtils.isSameDay(booking.start, lastDay);

    return ListView(
      key: const Key('item-pass'),
      padding: const EdgeInsets.all(16),
      children: [
        if (booking.photoUrl case final photo?) ...[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: NetworkImageBox(
              key: const Key('item-pass-photo'),
              url: photo,
              borderRadius: AppRadius.brMd,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          booking.title.isEmpty
              ? (booking.isGear ? l10n.conflictGear : l10n.conflictService)
              : booking.title,
          style: AppTypography.display(size: 22, color: fox.ink),
        ),
        const SizedBox(height: 4),
        if (booking.hasSessions)
          // Each session on its own line, never one span that reads as the
          // days between booked too (api#857).
          Column(
            key: const Key('item-pass-sessions'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.bookSessionCount(booking.sessions.length),
                style: AppTypography.body(color: fox.ink),
              ),
              for (final s in booking.sessions)
                Text(
                  '${DateFormat.yMMMEd().format(s.start)} · '
                  '${DateFormat.jm().format(s.start)} – '
                  '${DateFormat.jm().format(s.end)}',
                  style: AppTypography.body(color: fox.muted),
                ),
            ],
          )
        else
          Text(
            sameDay
                ? dates.format(booking.start)
                : '${dates.format(booking.start)} – ${dates.format(lastDay)}',
            style: AppTypography.body(color: fox.muted),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Chip(
              key: const Key('item-pass-status'),
              label: Text(_statusWord(l10n, status)),
            ),
            const Spacer(),
            Text(
              formatMoney(booking.total, booking.currency),
              style: AppTypography.display(size: 18, color: fox.ink),
            ),
          ],
        ),
        if (isSupplier && booking.citizenName != null)
          Text(
            l10n.itemPassBookedBy(booking.citizenName!),
            style: AppTypography.body(color: fox.muted),
          ),
        if (!isSupplier && booking.ownerId.isNotEmpty)
          _InfoRow(
            key: const Key('item-pass-provider'),
            icon: Icons.storefront_outlined,
            text: booking.ownerName != null
                ? l10n.itemPassProvider(booking.ownerName!)
                : l10n.itemPassProviderUnnamed,
            onTap: () => context.push(RouteNames.foxerById(booking.ownerId)),
          ),
        if (booking.place case final place?)
          _InfoRow(
            key: const Key('item-pass-place'),
            icon: booking.delivery
                ? Icons.local_shipping_outlined
                : Icons.place_outlined,
            text: !booking.isGear
                ? l10n.itemPassServiceAt(place)
                : booking.delivery
                    ? l10n.itemPassDeliverTo(place)
                    : l10n.itemPassPickUpIn(place),
          ),
        if (booking.note case final note?)
          _InfoRow(
            key: const Key('item-pass-note'),
            icon: Icons.notes_rounded,
            text: l10n.itemPassNote(note),
          ),
        if (booking.disputeReason case final why?)
          _Note(l10n.itemPassReported(why)),
        if (booking.providerCancelReason case final why?)
          _Note(l10n.itemPassSupplierCancelled(why)),
        if (isCitizen && booking.status == 'cancelled')
          if (booking.refund case final refund?)
            _Note(
              _refundNote(l10n, refund, booking.currency),
              key: const Key('item-pass-refund'),
            ),
        if (change != null) ...[
          const SizedBox(height: 16),
          ChangeRequestCard(
            change: change,
            currency: booking.currency,
            forProvider: isSupplier,
            onApprove: change.isPending && change.canApprove
                ? () => _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .approve(change.id),
                      l10n.itemPassChangeApproved,
                    )
                : null,
            onDecline: change.isPending && change.canApprove
                ? () async {
                    final why = await askReason(
                      context,
                      l10n.itemPassDeclineTitle,
                      required: false,
                    );
                    if (why == null || !context.mounted) return;
                    await _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .decline(change.id, why),
                      l10n.itemPassChangeDeclined,
                    );
                  }
                : null,
            onPay: isCitizen && change.awaitsPayment
                ? () => _run(
                      context,
                      ref,
                      () async {
                        await ref.read(paymentGatewayProvider).pay(
                              clientSecret: change.deltaClientSecret,
                              amount:
                                  change.proposedTotal - change.currentTotal,
                              currency: booking.currency,
                            );
                        await ref
                            .read(editRequestsRepositoryProvider)
                            .confirmDeltaPayment(change.id);
                      },
                      l10n.itemPassDifferencePaid,
                    )
                : null,
            onWithdraw: isCitizen && change.canWithdraw
                ? () => _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .withdraw(change.id),
                      l10n.editRequestWithdrawn,
                    )
                : null,
          ),
        ],
        const SizedBox(height: 24),
        if (isCitizen && !_cancelled && booking.canConfirmArrival)
          FilledButton(
            key: const Key('item-pass-arrived'),
            onPressed: () => _run(
              context,
              ref,
              () => repo.confirmArrival(booking.kind, booking.id),
              l10n.itemPassArrivedDone,
            ),
            child: Text(
              booking.isGear
                  ? l10n.itemPassGearArrived
                  : l10n.itemPassServiceDone,
            ),
          ),
        if (isCitizen && !_cancelled && (_reviewed || booking.reviewed)) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('item-pass-reviewed'),
            onPressed: null,
            icon: const Icon(Icons.star_rounded),
            label: Text(l10n.itemPassReviewed),
          ),
        ] else if (isCitizen && !_cancelled && booking.canReview()) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('item-pass-rate'),
            onPressed: () async {
              final posted = await showWriteReviewSheet(
                context,
                bookingId: booking.id,
                title: booking.title,
                itemKind: booking.kind,
              );
              if (!posted || !mounted) return;
              setState(() => _reviewed = true);
              ref
                ..invalidate(itemBookingProvider(_key))
                ..invalidate(myItemBookingsProvider);
            },
            icon: const Icon(Icons.star_outline_rounded),
            label: Text(l10n.itemPassRate),
          ),
        ],
        if (isCitizen && booking.ownerId.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('item-pass-message'),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            onPressed: () => _message(context, booking.ownerId),
            label: Text(
              booking.ownerName != null
                  ? l10n.itemPassMessage(booking.ownerName!)
                  : l10n.itemPassMessageProvider,
            ),
          ),
        ],
        if (isSupplier && booking.userId.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('item-pass-message'),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            onPressed: () => _message(context, booking.userId),
            label: Text(
              booking.citizenName != null
                  ? l10n.itemPassMessage(booking.citizenName!)
                  : l10n.itemPassMessageCitizen,
            ),
          ),
        ],
        if (isCitizen && !_cancelled && booking.isOpen) ...[
          // Over bookings can't be cancelled any more (api#894); reporting a
          // problem stays.
          if (booking.canCitizenCancel()) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('item-pass-citizen-cancel'),
              style: OutlinedButton.styleFrom(foregroundColor: fox.danger),
              onPressed: _cancelling ? null : () => _cancel(context),
              child: Text(l10n.itemCitizenCancelButton),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('item-pass-report'),
            onPressed: () async {
              final why = await askReason(context, l10n.itemPassReportTitle);
              if (why == null || !context.mounted) return;
              await _run(
                context,
                ref,
                () => repo.reportProblem(booking.kind, booking.id, why),
                l10n.itemPassReportDone,
              );
            },
            child: Text(l10n.itemPassReport),
          ),
        ],
        if (isSupplier && !_cancelled && booking.isOpen) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('item-pass-supplier-cancel'),
            style: OutlinedButton.styleFrom(foregroundColor: fox.danger),
            onPressed: () async {
              final why = await askReason(
                context,
                l10n.itemPassCancelTitle,
                body: l10n.itemPassCancelBody,
              );
              if (why == null || !context.mounted) return;
              await _run(
                context,
                ref,
                () => repo.cancelBySupplier(booking.kind, booking.id, why),
                l10n.itemPassCancelDone,
              );
            },
            child: Text(l10n.itemPassCancel),
          ),
        ],
      ],
    );
  }
}

/// One line about the booking with its icon: who provides it, where, the
/// note. Tappable when [onTap] is given.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brSm,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 20, color: fox.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.body(color: fox.ink),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, size: 20, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}

String _refundNote(
  AppLocalizations l10n,
  ItemBookingRefund refund,
  String currency,
) {
  final amount = formatMoney(refund.amount, currency);
  return switch (refund.status) {
    'failed' => l10n.itemPassRefundFailed(amount),
    'succeeded' when refund.amount > 0 => l10n.itemPassRefundDone(amount),
    'succeeded' => l10n.itemPassRefundNone,
    _ => l10n.itemPassRefundPending(amount),
  };
}

String _statusWord(AppLocalizations l10n, String status) => switch (status) {
      'pending' => l10n.itemStatusPending,
      'confirmed' => l10n.itemStatusConfirmed,
      'active' => l10n.itemStatusActive,
      'completed' => l10n.itemStatusCompleted,
      'cancelled' => l10n.itemStatusCancelled,
      'disputed' => l10n.itemStatusDisputed,
      _ => status,
    };

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          text,
          style: AppTypography.body(color: context.fox.ink),
        ),
      );
}
