import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/change_price_rows.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// Asks the venue to change a booking's guests or dates, or shows how the
/// request already sent is doing and lets you withdraw it.
Future<void> showEditRequestSheet(BuildContext context, Ticket ticket) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _EditRequestSheet(ticket: ticket),
  );
}

class _EditRequestSheet extends ConsumerStatefulWidget {
  const _EditRequestSheet({required this.ticket});

  final Ticket ticket;

  @override
  ConsumerState<_EditRequestSheet> createState() => _EditRequestSheetState();
}

class _EditRequestSheetState extends ConsumerState<_EditRequestSheet> {
  late int _guests = widget.ticket.guestCount;
  DateTimeRange? _range;
  final _reason = TextEditingController();
  bool _busy = false;

  /// The API's price for exactly this change.
  BookingChangePrice? _price;
  String? _priceError;
  bool _pricing = false;

  /// The API can't price a change before it is sent (from before api#851).
  bool _unpriced = false;
  bool _priceMoved = false;
  Timer? _wait;
  int _asked = 0;

  @override
  void dispose() {
    _wait?.cancel();
    _reason.dispose();
    super.dispose();
  }

  bool get _changed => _guests != widget.ticket.guestCount || _range != null;

  ({int? guests, DateTime? start, DateTime? end}) get _change {
    final ticket = widget.ticket;
    final range = _range;
    return (
      guests: _guests == ticket.guestCount ? null : _guests,
      start: range == null ? null : _withTime(range.start, ticket.startAt),
      end: range == null ? null : _endOn(range.end, ticket),
    );
  }

  void _setGuests(int guests) {
    _guests = guests;
    _reprice();
  }

  /// Asks for the price of what is picked now, once the taps stop.
  void _reprice({bool moved = false}) {
    _wait?.cancel();
    final asked = ++_asked;
    setState(() {
      _price = null;
      _priceError = null;
      _priceMoved = moved;
      _pricing = _changed;
    });
    if (!_changed) return;
    _wait = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_loadPrice(asked)),
    );
  }

  Future<void> _loadPrice(int asked) async {
    final failed = context.l10n.apiActionFailed;
    BookingChangePrice? price;
    String? error;
    try {
      final change = _change;
      price = await ref.read(editRequestsRepositoryProvider).preview(
            widget.ticket.id,
            guests: change.guests,
            start: change.start,
            end: change.end,
          );
    } on Object catch (e) {
      error = e is AppException ? e.message : failed;
    }
    // Something else was picked meanwhile: its own price is on the way.
    if (!mounted || asked != _asked) return;
    setState(() {
      _pricing = false;
      _price = price;
      _priceError = error;
      _unpriced = price == null && error == null;
    });
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _range ??
          DateTimeRange(
            start: widget.ticket.startAt,
            end: widget.ticket.lastDay,
          ),
    );
    if (picked == null || !mounted) return;
    _range = picked;
    _reprice();
  }

  /// A picked day keeps the booking's own time of day.
  DateTime _withTime(DateTime day, DateTime time) => DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
        time.second,
      );

  /// The end moves by as many days as the last day did: one at midnight
  /// belongs to the day before it, so [day] itself isn't its date.
  DateTime _endOn(DateTime day, Ticket ticket) {
    final end = ticket.endAt;
    final last = ticket.lastDay;
    final moved = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(last.year, last.month, last.day))
        .inDays;
    return DateTime(
      end.year,
      end.month,
      end.day + moved,
      end.hour,
      end.minute,
      end.second,
    );
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final ticket = widget.ticket;
    final change = _change;
    setState(() => _busy = true);
    try {
      await ref.read(editRequestsRepositoryProvider).create(
            ticket.id,
            guests: change.guests,
            start: change.start,
            end: change.end,
            reason: _reason.text,
            quotedDelta: _price?.delta,
          );
      ref.invalidate(editRequestProvider(ticket.id));
      if (!mounted) return;
      setState(() => _busy = false);
      showTopToast(context, l10n.editRequestSent);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (isChangePriceMoved(e)) {
        _reprice(moved: true);
        return;
      }
      showTopToast(
        context,
        e is AppException ? e.message : l10n.editRequestFailed,
      );
    }
  }

  Future<void> _withdraw(EditRequest request) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(editRequestsRepositoryProvider).withdraw(request.id);
      ref.invalidate(editRequestProvider(widget.ticket.id));
      if (!mounted) return;
      setState(() => _busy = false);
      showTopToast(context, l10n.editRequestWithdrawn);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showTopToast(
        context,
        e is AppException ? e.message : l10n.editRequestFailed,
      );
    }
  }

  Future<void> _pay(EditRequest request) async {
    final l10n = context.l10n;
    final repo = ref.read(editRequestsRepositoryProvider);
    setState(() => _busy = true);
    String? message;
    try {
      await ref.read(paymentGatewayProvider).pay(
            clientSecret: request.deltaClientSecret,
            amount: request.proposedTotal - request.currentTotal,
            currency: request.price?.currency ?? kBaseCurrency,
          );
      await repo.confirmDeltaPayment(request.id);
      message = l10n.itemPassDifferencePaid;
    } on PaymentCancelled {
      message = null;
    } on Object catch (e) {
      message = e is AppException ? e.message : l10n.apiActionFailed;
    }
    if (!mounted) return;
    ref
      ..invalidate(editRequestProvider(widget.ticket.id))
      ..invalidate(upcomingTicketsProvider);
    setState(() => _busy = false);
    if (message != null) showTopToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(editRequestProvider(widget.ticket.id));

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.editRequestTitle,
                style: AppTypography.display(size: 18),
              ),
              const SizedBox(height: 4),
              Text(widget.ticket.eventName, style: AppTypography.body()),
              const SizedBox(height: 16),
              async.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                ),
                error: (e, _) => Text(
                  e is AppException ? e.message : l10n.editRequestFailed,
                  style: AppTypography.body(color: AppColors.error),
                ),
                data: (request) => request != null &&
                        (request.isPending || request.awaitsPayment)
                    ? _Pending(
                        request: request,
                        busy: _busy,
                        onPay: () => _pay(request),
                        onWithdraw: () => _withdraw(request),
                      )
                    : _form(l10n, request),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What the change costs, or why that isn't known.
  Widget _priceOf(AppLocalizations l10n) {
    final fox = context.fox;
    final price = _price;
    final error = _priceError;
    final note = AppTypography.body(color: fox.muted);
    if (!_changed) return Text(l10n.editRequestKeepsPrice, style: note);
    if (_pricing) return Text(l10n.changePriceLoading, style: note);
    if (error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(error, style: AppTypography.body(color: fox.danger)),
          TextButton(
            onPressed: _reprice,
            child: Text(l10n.changePriceRetry),
          ),
        ],
      );
    }
    if (price == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_priceMoved) ...[
          Text(
            l10n.changePriceMoved,
            style: AppTypography.body(color: fox.danger),
          ),
          const SizedBox(height: 8),
        ],
        ChangePriceRows(price: price),
      ],
    );
  }

  Widget _form(AppLocalizations l10n, EditRequest? last) {
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.MMMd(locale);
    final range = _range;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (last != null) ...[
          _Outcome(request: last),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.editRequestGuests,
                style: AppTypography.body(color: AppColors.textPrimary),
              ),
            ),
            IconButton(
              tooltip: l10n.a11yDecrease(l10n.editRequestGuests),
              onPressed: _guests > 1 ? () => _setGuests(_guests - 1) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            Text('$_guests', style: AppTypography.display(size: 18)),
            IconButton(
              tooltip: l10n.a11yIncrease(l10n.editRequestGuests),
              onPressed: () => _setGuests(_guests + 1),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickDates,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(
            range == null
                ? l10n.editRequestDates
                : '${fmt.format(range.start)} – ${fmt.format(range.end)}',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _reason,
          maxLines: 2,
          decoration: InputDecoration(hintText: l10n.editRequestReason),
        ),
        const SizedBox(height: 16),
        _priceOf(l10n),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed:
                _busy || !_changed || _pricing || (_price == null && !_unpriced)
                    ? null
                    : _send,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.brSm),
            ),
            child: Text(l10n.editRequestSend),
          ),
        ),
      ],
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({
    required this.request,
    required this.busy,
    required this.onWithdraw,
    required this.onPay,
  });

  final EditRequest request;
  final bool busy;
  final VoidCallback onWithdraw;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Outcome(request: request),
        if (request.awaitsPayment && request.deltaClientSecret != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('edit-request-pay'),
              onPressed: busy ? null : onPay,
              child: Text(
                l10n.itemChangePay(
                  formatMoney(
                    request.proposedTotal - request.currentTotal,
                    request.price?.currency ?? kBaseCurrency,
                  ),
                ),
              ),
            ),
          ),
        ],
        if (request.canWithdraw) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: busy ? null : onWithdraw,
            child: Text(l10n.editRequestWithdraw),
          ),
        ],
      ],
    );
  }
}

/// How the request stands, with what it would cost.
class _Outcome extends ConsumerWidget {
  const _Outcome({required this.request});

  final EditRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final formatter = ref.watch(moneyFormatterProvider);
    String money(num v) => formatter.format(v, kBaseCurrency, locale: locale);
    final delta = request.proposedTotal - request.currentTotal;

    final label = switch (request.status) {
      'pending' => l10n.editRequestPending,
      'approved' => request.awaitsPayment
          ? (request.deltaClientSecret == null
              ? l10n.editRequestPayOnWeb
              : l10n.editRequestAwaitsPayment)
          : l10n.editRequestApplied,
      'declined' => l10n.editRequestDeclined,
      'withdrawn' => l10n.editRequestWithdrawnStatus,
      _ => l10n.editRequestExpired,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.body(
            color: AppColors.textPrimary,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        if (request.price case final price?
            when request.isPending || request.awaitsPayment)
          ChangePriceRows(price: price, approved: request.awaitsPayment)
        else if (request.isOpenOrApproved && delta != 0)
          Text(
            '${money(request.currentTotal)} → ${money(request.proposedTotal)}'
            ' (${delta >= 0 ? '+' : '−'}${money(delta.abs())})',
            style: AppTypography.body(),
          ),
        if (request.awaitsPayment)
          if (request.expiresAt case final by?)
            Text(
              l10n.itemChangePayBy(DateFormat.yMMMd().add_jm().format(by)),
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
        if (request.declineReason != null) ...[
          const SizedBox(height: 4),
          Text(request.declineReason!, style: AppTypography.body()),
        ],
      ],
    );
  }
}
