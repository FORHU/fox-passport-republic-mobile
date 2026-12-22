import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart'
    show isPriceChanged;
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/features/booking/presentation/widgets/item_booking_steps.dart';
import 'package:flutter_template/features/booking/presentation/widgets/pay_dialogs.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart'
    show catalogPriceLabel;
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/video/listing_video.dart';
import 'package:flutter_template/shared/widgets/booking_calendar.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/components/button_theme.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One piece of gear or one service, booked step by step like an event:
/// when (1 of 3), the details (2 of 3), Review (3 of 3), then Pay and
/// "You're booked". The day and total stay in the bar at the bottom.
class ItemBookingPage extends ConsumerStatefulWidget {
  const ItemBookingPage({required this.item, super.key});

  final CatalogItem item;

  @override
  ConsumerState<ItemBookingPage> createState() => _ItemBookingPageState();
}

class _ItemBookingPageState extends ConsumerState<ItemBookingPage> {
  final _today = DateTime.now();
  late DateTime _month = DateTime(_today.year, _today.month);
  final _address = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();

  DateTime? _start;
  int _days = 1;
  int _quantity = 1;
  bool _delivery = false;

  Set<DateTime> _blocked = {};
  VenuePricing? _pricing;

  /// What the person already has booked over the chosen days.
  List<ScheduleConflict> _conflicts = const [];
  bool _priceLoading = false;
  String? _priceError;
  int _priceToken = 0;

  BookingReceipt? _receipt;

  /// What [_receipt] was created for. It is reused only while the choices are
  /// unchanged; after any edit the old booking holds the old dates and amount.
  ItemBookingRequest? _receiptFor;
  bool _busy = false;

  _ItemStep _step = _ItemStep.when;

  /// The Terms of Service and cancellation policy are agreed to.
  bool _agreed = false;

  bool get _isGear => widget.item.kind == CatalogKind.gear;

  @override
  void initState() {
    super.initState();
    unawaited(_loadBlocked());
  }

  @override
  void dispose() {
    _address.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  ItemBookingRequest get _request => ItemBookingRequest(
        item: widget.item,
        start: _start ?? _today,
        days: _days,
        quantity: _quantity,
        delivery: _delivery,
        address: _address.text,
        location: _location.text,
        notes: _notes.text,
      );

  Future<void> _loadBlocked() async {
    try {
      final days = await ref
          .read(itemBookingRepositoryProvider)
          .blockedDays(widget.item, location: _location.text);
      if (mounted) setState(() => _blocked = days);
    } on Object {
      // Every day is offered; the server still refuses a taken one.
    }
  }

  /// Looks up what the person already has on those days. Signed out there is
  /// nothing to check; a slower earlier answer never replaces a newer one.
  Future<void> _loadConflicts(int token) async {
    if (widget.item.isSample) return;
    if (!ref.read(authControllerProvider).isAuthenticated) return;
    final found =
        await ref.read(itemBookingRepositoryProvider).conflicts(_request);
    if (mounted && token == _priceToken) setState(() => _conflicts = found);
  }

  /// Re-prices after any choice that changes the total. A slower earlier
  /// answer never replaces a newer one.
  Future<void> _reprice() async {
    if (_start == null) {
      setState(() {
        _pricing = null;
        _priceError = null;
        _conflicts = const [];
      });
      return;
    }
    final token = ++_priceToken;
    unawaited(_loadConflicts(token));
    final l10n = context.l10n;
    setState(() {
      _priceLoading = true;
      _priceError = null;
    });
    try {
      final price =
          await ref.read(itemBookingRepositoryProvider).price(_request);
      if (mounted && token == _priceToken) setState(() => _pricing = price);
    } on AppException catch (e) {
      if (mounted && token == _priceToken) {
        setState(() {
          _pricing = null;
          _priceError = e.message;
        });
      }
    } on Object {
      if (mounted && token == _priceToken) {
        setState(() {
          _pricing = null;
          _priceError = l10n.bookPriceFailed;
        });
      }
    } finally {
      if (mounted && token == _priceToken) {
        setState(() => _priceLoading = false);
      }
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    unawaited(_reprice());
  }

  String? _missing(AppLocalizations l10n) {
    if (_start == null) return l10n.itemBookNeedDate;
    if (_isGear && _delivery && _address.text.trim().isEmpty) {
      return l10n.itemBookNeedAddress;
    }
    if (!_isGear && _location.text.trim().isEmpty) {
      return l10n.itemBookNeedLocation;
    }
    return null;
  }

  Future<void> _book() async {
    final l10n = context.l10n;
    if (ref.read(authControllerProvider).user == null) {
      showTopToast(context, l10n.itemBookSignIn);
      return;
    }
    final missing = _missing(l10n);
    if (missing != null) {
      showTopToast(context, missing);
      return;
    }
    final price = _pricing;
    if (price == null || _busy) return;
    final repo = ref.read(itemBookingRepositoryProvider);
    setState(() => _busy = true);
    try {
      // Create once; a retry after a failed payment reuses the booking, but
      // only while nothing was changed since.
      final request = _request;
      final existing = _receipt;
      final receipt = existing != null && _receiptFor == request
          ? existing
          : await repo.create(request, price);
      _receipt = receipt;
      _receiptFor = request;
      await repo.pay(request, receipt);
      if (mounted) setState(() => _paid = true);
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      if (mounted) {
        showTopToast(context, e is AppException ? e.message : l10n.bookFailed);
        if (isPriceChanged(e)) unawaited(_reprice());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Steps 1 to 3 have a counter; Pay has none.
  static const _counted = 3;

  void _go(_ItemStep step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
  }

  /// Back one step; the first step closes the page.
  void _back() {
    switch (_step) {
      case _ItemStep.when:
        context.pop();
      case _ItemStep.details:
        _go(_ItemStep.when);
      case _ItemStep.review:
        _go(_ItemStep.details);
      case _ItemStep.pay:
        _go(_ItemStep.review);
    }
  }

  /// Leaves the details step only once they are complete.
  void _fromDetails() {
    final missing = _missing(context.l10n);
    if (missing != null) {
      showTopToast(context, missing);
      return;
    }
    _go(_ItemStep.review);
  }

  /// Signed out, Review says so instead of opening Pay.
  void _fromReview() {
    if (ref.read(authControllerProvider).user == null) {
      showTopToast(context, context.l10n.itemBookSignIn);
      return;
    }
    _go(_ItemStep.pay);
  }

  Future<void> _openTerms() async {
    final opened = await openWebApp('/terms');
    if (!opened && mounted) {
      showTopToast(context, context.l10n.registerLegalUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final item = widget.item;

    if (_receipt != null && !_busy && _paid) {
      return ItemBookedView(receipt: _receipt!, l10n: l10n, locale: locale);
    }

    final filled = switch (_step) {
      _ItemStep.when => 1,
      _ItemStep.details => 2,
      _ItemStep.review => 3,
      _ItemStep.pay => 0,
    };

    return PopScope(
      canPop: _step == _ItemStep.when,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ItemStepHeader(
                title: switch (_step) {
                  _ItemStep.review => l10n.bookReviewTitle,
                  _ItemStep.pay => l10n.bookPayTitle,
                  _ => item.title,
                },
                first: _step == _ItemStep.when,
                onLeading: _back,
                filled: filled,
                steps: _counted,
              ),
              Expanded(child: _body(l10n, locale, money)),
              _bottomBar(l10n, locale, money),
            ],
          ),
        ),
      ),
    );
  }

  /// "Sat 13 Dec · 2 days", once a day is picked.
  String? _whenLabel(AppLocalizations l10n, String locale) {
    final start = _start;
    if (start == null) return null;
    return '${DateFormat('EEE d MMM', locale).format(start)} · '
        '${l10n.bookDayCount(_days)}';
  }

  Widget _body(AppLocalizations l10n, String locale, MoneyFormatter money) {
    final item = widget.item;
    Widget list(List<Widget> children) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: children,
        );

    return switch (_step) {
      _ItemStep.when => list([
          ItemSummaryCard(
            title: item.title,
            imageUrl: item.imageUrl,
            // Who the Provider is and what they do: "Derek Perez · Photos".
            category: [
              if (item.host?.trim() case final host? when host.isNotEmpty) host,
              if (item.category case final category?)
                categoryLabel(l10n, category),
            ].join(' · '),
            subtitle: [
              if (item.city != null) item.city!,
              if (catalogPriceLabel(
                l10n,
                item,
                locale: locale,
                formatter: money,
              )
                  case final rate?)
                rate,
            ].join(' · '),
          ),
          if (item.videoUrl case final video?) ...[
            const SizedBox(height: 16),
            // Smaller than on a venue page: this step is for the dates.
            ListingVideo(url: video, maxHeight: 280),
          ],
          const SizedBox(height: 20),
          Text(l10n.bookWhenTitle, style: AppTypography.display(size: 24)),
          const SizedBox(height: 16),
          BookingCalendar(
            month: _month,
            today: _today,
            selected: _start,
            unavailable: _blocked,
            onSelect: (d) => _change(() => _start = d),
            onMonthChanged: (m) => setState(() => _month = m),
          ),
          const SizedBox(height: 20),
          _Stepper(
            label: l10n.itemBookDays,
            value: l10n.bookDayCount(_days),
            onMinus: _days > 1 ? () => _change(() => _days--) : null,
            onPlus: _days < 60 ? () => _change(() => _days++) : null,
          ),
          if (_conflicts.isNotEmpty) ...[
            const SizedBox(height: 20),
            _ConflictNote(_conflicts),
          ],
        ]),
      _ItemStep.details => list([
          Text(
            l10n.itemBookDetailsTitle,
            style: AppTypography.display(size: 24),
          ),
          const SizedBox(height: 16),
          if (_isGear) ...[
            _QuantityStepper(
              label: l10n.itemBookQuantity,
              value: _quantity,
              onChanged: (v) => _change(() => _quantity = v),
            ),
            const SizedBox(height: 20),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.itemBookPickup)),
                ButtonSegment(value: true, label: Text(l10n.itemBookDelivery)),
              ],
              selected: {_delivery},
              onSelectionChanged: (s) => setState(() => _delivery = s.first),
            ),
            if (_delivery) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _address,
                // A label, not a hint: it stays once the address is typed.
                decoration: InputDecoration(labelText: l10n.itemBookAddress),
              ),
            ],
          ] else ...[
            // The question stays above the place once it is typed.
            _Section(l10n.itemBookLocation),
            TextField(
              controller: _location,
              onSubmitted: (_) => unawaited(_loadBlocked()),
              decoration: InputDecoration(
                hintText: l10n.itemBookLocationHint,
                prefixIcon: const Icon(Icons.place_outlined),
              ),
            ),
          ],
          const SizedBox(height: 24),
          _Section(l10n.itemBookNotesTitle),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(hintText: l10n.itemBookNotesHint),
          ),
        ]),
      _ItemStep.review => list([
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                ItemEditRow(
                  label: l10n.itemBookReviewWhen,
                  value: _whenLabel(l10n, locale) ?? '',
                  onEdit: () => _go(_ItemStep.when),
                ),
                if (_isGear) ...[
                  ItemEditRow(
                    label: l10n.itemBookReviewQuantity,
                    value: '$_quantity',
                    onEdit: () => _go(_ItemStep.details),
                  ),
                  ItemEditRow(
                    label: l10n.itemBookReviewGetting,
                    value: _delivery
                        ? '${l10n.itemBookDelivery} · ${_address.text.trim()}'
                        : l10n.itemBookPickup,
                    onEdit: () => _go(_ItemStep.details),
                  ),
                ] else
                  ItemEditRow(
                    label: l10n.itemBookReviewWhere,
                    value: _location.text.trim(),
                    onEdit: () => _go(_ItemStep.details),
                  ),
                if (_notes.text.trim().isNotEmpty)
                  ItemEditRow(
                    label: l10n.itemBookReviewNote,
                    value: _notes.text.trim(),
                    onEdit: () => _go(_ItemStep.details),
                  ),
              ],
            ),
          ),
          if (_conflicts.isNotEmpty) ...[
            const SizedBox(height: 16),
            _ConflictNote(_conflicts),
          ],
          const SizedBox(height: 24),
          _Section(l10n.itemBookReviewPrice),
          _PriceBox(
            label: item.title,
            pricing: _pricing,
            loading: _priceLoading,
            error: _priceError,
            currency: item.currency,
            start: _start,
            locale: locale,
            l10n: l10n,
            formatter: money,
          ),
        ]),
      _ItemStep.pay => ItemPayStep(
          total: _pricing?.totalAmount ?? 0,
          currency: item.currency,
          title: item.title,
          when: _whenLabel(l10n, locale) ?? '',
          locale: locale,
          formatter: money,
          onPay: _agreed && !_busy ? _book : null,
          onBreakdown: () => _go(_ItemStep.review),
          terms: PayTermsCheckbox(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v),
            onTerms: _openTerms,
            onCancellation: () => _go(_ItemStep.review),
          ),
        ),
    };
  }

  /// The day and the total stay in view on every step, with the step's
  /// button beside them.
  Widget _bottomBar(
    AppLocalizations l10n,
    String locale,
    MoneyFormatter money,
  ) {
    final price = _pricing;
    final total = price == null
        ? null
        : money.format(price.totalAmount, widget.item.currency, locale: locale);

    // The app's buttons fill the width; beside the day and total this one
    // takes only what its label needs.
    Widget button(String label, VoidCallback? onTap) => ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, AppButtonTheme.height),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        );

    final Widget body;
    if (_step == _ItemStep.pay) {
      body = SizedBox(
        width: double.infinity,
        child: button(
          l10n.bookPayAmount(total ?? ''),
          _agreed && !_busy && price != null ? _book : null,
        ),
      );
    } else {
      final (label, onTap) = switch (_step) {
        _ItemStep.when => (
            l10n.bookNext,
            _start == null ? null : () => _go(_ItemStep.details),
          ),
        _ItemStep.details => (l10n.bookNext, _fromDetails),
        _ => (l10n.bookContinuePay, price == null ? null : _fromReview),
      };
      body = Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _whenLabel(l10n, locale) ?? l10n.bookPickDate,
                  key: const Key('item-book-summary'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 15),
                ),
                if (_start != null)
                  Text(
                    _priceLoading && price == null
                        ? '…'
                        : total == null
                            ? (_priceError ?? '')
                            : '${l10n.bookTotal} $total',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          button(label, onTap),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(top: false, child: body),
    );
  }

  /// True once payment went through (the receipt is only shown then).
  bool _paid = false;
}

/// Gear or service booking, one step at a time.
enum _ItemStep { when, details, review, pay }

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: AppTypography.display(size: 18)),
      );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.body())),
        IconButton.outlined(
          tooltip: context.l10n.a11yDecrease(label),
          onPressed: onMinus,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 72,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: AppTypography.display(),
          ),
        ),
        IconButton.outlined(
          tooltip: context.l10n.a11yIncrease(label),
          onPressed: onPlus,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

/// Refuses a number above [max] as it is typed, keeping what was there.
class _MaxIntFormatter extends TextInputFormatter {
  const _MaxIntFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final n = int.tryParse(newValue.text);
    return n != null && n > max ? oldValue : newValue;
  }
}

/// The gear quantity: type it, or use the buttons (mobile#382). A whole number
/// from [min] to [max]. The field refuses letters, decimals and anything above
/// the maximum as it is typed; an empty or zero entry says what is allowed, and
/// leaving the field shows the quantity that is really booked.
class _QuantityStepper extends StatefulWidget {
  const _QuantityStepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  /// Matches the API's limit (`BOOKING_QUANTITY_MAX`).
  static const min = 1;
  static const max = 999;

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<_QuantityStepper> {
  late final _controller = TextEditingController(text: '${widget.value}');
  final _focus = FocusNode();
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _settle();
    });
  }

  @override
  void didUpdateWidget(_QuantityStepper old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value &&
        widget.value != int.tryParse(_controller.text)) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Leaving the field: show the quantity that is really booked.
  void _settle() {
    setState(() {
      _controller.text = '${widget.value}';
      _invalid = false;
    });
  }

  void _typed(String text) {
    final n = int.tryParse(text);
    final ok =
        n != null && n >= _QuantityStepper.min && n <= _QuantityStepper.max;
    setState(() => _invalid = !ok);
    if (ok && n != widget.value) widget.onChanged(n);
  }

  void _step(int by) {
    final next = (widget.value + by).clamp(
      _QuantityStepper.min,
      _QuantityStepper.max,
    );
    _controller.text = '$next';
    setState(() => _invalid = false);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final border = OutlineInputBorder(
      borderRadius: AppRadius.brSm,
      borderSide: BorderSide(
        color: _invalid ? AppColors.error : AppColors.inputBorder,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(child: Text(widget.label, style: AppTypography.body())),
            IconButton.outlined(
              tooltip: l10n.a11yDecrease(widget.label),
              onPressed:
                  widget.value > _QuantityStepper.min ? () => _step(-1) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 80,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: AppTypography.display(),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    const _MaxIntFormatter(_QuantityStepper.max),
                  ],
                  onChanged: _typed,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: border,
                    focusedBorder: border,
                  ),
                ),
              ),
            ),
            IconButton.outlined(
              tooltip: l10n.a11yIncrease(widget.label),
              onPressed:
                  widget.value < _QuantityStepper.max ? () => _step(1) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (_invalid)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.itemBookQuantityInvalid(_QuantityStepper.max),
              style: AppTypography.body(size: 12, color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

/// A heads-up that the person already has something on the chosen days. It
/// never stops the booking.
class _ConflictNote extends StatelessWidget {
  const _ConflictNote(this.conflicts);

  final List<ScheduleConflict> conflicts;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    String kind(String type) => switch (type) {
          'venue' => l10n.conflictVenue,
          'asset' => l10n.conflictGear,
          'service' => l10n.conflictService,
          _ => l10n.conflictEvent,
        };
    final names = [
      for (final c in conflicts.take(3))
        '${c.title.isEmpty ? kind(c.type) : c.title} (${kind(c.type)})',
    ].join(', ');
    return Container(
      key: const Key('item-book-conflicts'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.goldSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fox.goldLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_busy_outlined, size: 18, color: fox.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.conflictNote(
                conflicts.length,
                names,
                conflicts.length > 3 ? l10n.conflictAndMore : '',
              ),
              style: AppTypography.body(color: fox.ink, size: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({
    required this.label,
    required this.pricing,
    required this.loading,
    required this.error,
    required this.currency,
    required this.start,
    required this.locale,
    required this.l10n,
    required this.formatter,
  });

  /// What is booked, for the first line ("Baguio Lechon and Buffet").
  final String label;
  final VenuePricing? pricing;
  final bool loading;
  final String? error;
  final String currency;
  final DateTime? start;
  final String locale;
  final AppLocalizations l10n;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final p = pricing;
    String m(num n) => formatter.format(n, currency, locale: locale);

    Widget row(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: strong
                      ? AppTypography.display()
                      : AppTypography.body(color: AppColors.textMuted),
                ),
              ),
              Text(
                value,
                style: strong ? AppTypography.display() : AppTypography.body(),
              ),
            ],
          ),
        );

    final Widget content;
    if (start == null) {
      content = Text(
        l10n.itemBookNeedDate,
        style: AppTypography.body(color: AppColors.textMuted),
      );
    } else if (loading && p == null) {
      content = const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (error != null) {
      content = Text(
        error!,
        style: AppTypography.body(color: AppColors.error),
      );
    } else if (p != null) {
      content = Column(
        children: [
          // The day is on the When line above; this is what it costs.
          row(label, m(p.itemsTotal)),
          if (p.discountAmount > 0)
            row(l10n.bookDiscount, '-${m(p.discountAmount)}'),
          row(l10n.bookServiceFee, m(p.platformFeeAmount)),
          const Divider(color: AppColors.border),
          row(l10n.bookTotal, m(p.totalAmount), strong: true),
          if (p.isSample)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.bookSampleAmounts,
                style: AppTypography.body(color: AppColors.textMuted),
              ),
            ),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: content,
    );
  }
}

/// "You're booked": the reference, the amount and Done. Public so tests can
/// show it with a receipt.
class ItemBookedView extends StatelessWidget {
  const ItemBookedView({
    required this.receipt,
    required this.l10n,
    required this.locale,
    super.key,
  });

  final BookingReceipt receipt;
  final AppLocalizations l10n;
  final String locale;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.accent,
                child: Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: AppColors.onAccent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.bookBookedTitle,
                style: AppTypography.display(size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.itemBookedSub,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              // Short and centred on its own line (mobile#496).
              Text(
                l10n.bookReference,
                textAlign: TextAlign.center,
                style: AppTypography.label(),
              ),
              const SizedBox(height: 2),
              SelectableText(
                receipt.shownReference,
                key: const Key('booking-reference'),
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  weight: FontWeight.w600,
                  color: context.fox.ink,
                ).copyWith(letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                formatMoney(
                  receipt.totalAmount,
                  receipt.currency,
                  locale: locale,
                ),
                style: AppTypography.display(size: 20),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  child: Text(l10n.itemBookDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
