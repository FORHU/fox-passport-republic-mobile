import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart'
    show isPriceChanged;
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart'
    show catalogPriceLabel;
import 'package:flutter_template/shared/catalog/listing_header.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/widgets/booking_calendar.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One piece of gear or one service: what it is and costs, the days, and the
/// price as you choose, with "Book" pinned to the bottom.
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

  /// Hourly listings only (see [ItemBookingRequest.startMinute]).
  int? _startMinute;
  int? _endMinute;
  int _hours = 1;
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

  bool get _isGear => widget.item.kind == CatalogKind.gear;
  bool get _isHourly => widget.item.billingRate == 'hourly';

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
        startMinute: _startMinute,
        endMinute: _endMinute,
        hours: _hours,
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
    final token = ++_priceToken;
    if (_missingWhen(context.l10n) != null) {
      setState(() {
        _pricing = null;
        _priceError = null;
        _priceLoading = false;
        _conflicts = const [];
      });
      return;
    }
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

  /// What is still needed before there is a price, or null.
  String? _missingWhen(AppLocalizations l10n) {
    if (_start == null) return l10n.itemBookNeedDate;
    final request = _request;
    if (!request.hasTimes) {
      return _isGear ? l10n.itemBookNeedTimes : l10n.itemBookNeedStartTime;
    }
    if (!request.endsAfterStart) return l10n.itemBookTimesBackwards;
    return null;
  }

  Future<void> _pickTime(int? current, ValueChanged<int> onPicked) async {
    final minute = current ?? 9 * 60;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (time == null || !mounted) return;
    _change(() => onPicked(time.hour * 60 + time.minute));
  }

  String? _missing(AppLocalizations l10n) {
    final when = _missingWhen(l10n);
    if (when != null) return when;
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final item = widget.item;

    if (_receipt != null && !_busy && _paid) {
      return ItemBookedView(receipt: _receipt!, l10n: l10n, locale: locale);
    }

    final rate = catalogPriceLabel(
      l10n,
      item,
      locale: locale,
      formatter: money,
    );
    final price = _pricing;
    final missingWhen = _missingWhen(l10n);
    final request = _request;
    final dateTime = DateFormat('EEE d MMM', locale).add_jm();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // A short photo, so the content after the calendar peeks
                  // above the Pay bar: a screen that ends right on the
                  // calendar's last row reads as finished, not as scrollable.
                  ListingHeader(
                    title: item.title,
                    imageUrl: item.imageUrl,
                    category: item.category == null
                        ? null
                        : categoryLabel(l10n, item.category!),
                    subtitle: [
                      if (item.city != null) item.city!,
                      if (rate != null) rate,
                    ].join(' · '),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Section(l10n.bookWhenTitle),
                        BookingCalendar(
                          month: _month,
                          today: _today,
                          selected: _start,
                          unavailable: _blocked,
                          onSelect: (d) => _change(() => _start = d),
                          onMonthChanged: (m) => setState(() => _month = m),
                        ),
                        const SizedBox(height: 20),
                        // Until a booking can hold several sessions
                        // (api#857), an hourly service is one day.
                        if (_isHourly && !_isGear) ...[
                          _TimeRow(
                            label: l10n.bookStartTime,
                            minute: _startMinute,
                            onTap: () => unawaited(
                              _pickTime(_startMinute, (m) => _startMinute = m),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Stepper(
                            label: l10n.itemBookHours,
                            value: l10n.itemBookHourCount(_hours),
                            onMinus: _hours > 1
                                ? () => _change(() => _hours--)
                                : null,
                            onPlus: _hours < 24
                                ? () => _change(() => _hours++)
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.itemBookHourlyOneDay,
                            style: AppTypography.body(
                              size: 13,
                              color: context.fox.muted,
                            ),
                          ),
                        ] else
                          _Stepper(
                            label: l10n.itemBookDays,
                            value: l10n.bookDayCount(_days),
                            onMinus:
                                _days > 1 ? () => _change(() => _days--) : null,
                            onPlus: _days < 60
                                ? () => _change(() => _days++)
                                : null,
                          ),
                        if (_isHourly && _isGear) ...[
                          const SizedBox(height: 12),
                          _TimeRow(
                            label: l10n.itemBookPickupTime,
                            minute: _startMinute,
                            onTap: () => unawaited(
                              _pickTime(_startMinute, (m) => _startMinute = m),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _TimeRow(
                            label: l10n.itemBookReturnTime,
                            minute: _endMinute,
                            onTap: () => unawaited(
                              _pickTime(_endMinute, (m) => _endMinute = m),
                            ),
                          ),
                        ],
                        if (_isGear) ...[
                          const SizedBox(height: 12),
                          _QuantityStepper(
                            label: l10n.itemBookQuantity,
                            value: _quantity,
                            onChanged: (v) => _change(() => _quantity = v),
                          ),
                          const SizedBox(height: 20),
                          SegmentedButton<bool>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: false,
                                label: Text(l10n.itemBookPickup),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text(l10n.itemBookDelivery),
                              ),
                            ],
                            selected: {_delivery},
                            onSelectionChanged: (s) =>
                                setState(() => _delivery = s.first),
                          ),
                          if (_delivery) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _address,
                              decoration: InputDecoration(
                                hintText: l10n.itemBookAddress,
                              ),
                            ),
                          ],
                        ] else ...[
                          const SizedBox(height: 20),
                          TextField(
                            controller: _location,
                            onSubmitted: (_) => unawaited(_loadBlocked()),
                            decoration: InputDecoration(
                              hintText: l10n.itemBookLocation,
                              prefixIcon: const Icon(Icons.place_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        _Section(l10n.bookNotesTitle),
                        TextField(
                          controller: _notes,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: l10n.bookNotesHint,
                          ),
                        ),
                        if (_conflicts.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _ConflictNote(_conflicts),
                        ],
                        const SizedBox(height: 24),
                        _PriceBox(
                          pricing: price,
                          loading: _priceLoading,
                          error: _priceError,
                          currency: item.currency,
                          missing: missingWhen,
                          when: _isHourly
                              ? [
                                  (
                                    _isGear
                                        ? l10n.itemBookPickupTime
                                        : l10n.itemBookStarts,
                                    dateTime.format(request.startAt),
                                  ),
                                  (
                                    _isGear
                                        ? l10n.itemBookReturnTime
                                        : l10n.itemBookEnds,
                                    dateTime.format(request.endAt),
                                  ),
                                ]
                              : [
                                  (
                                    DateFormat('EEE d MMM', locale)
                                        .format(request.startAt),
                                    l10n.bookDayCount(_days),
                                  ),
                                ],
                          locale: locale,
                          l10n: l10n,
                          formatter: money,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _busy || (missingWhen == null && price == null)
                      ? null
                      : _book,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          price == null
                              ? l10n.itemBookBook
                              : l10n.bookPayAmount(
                                  money.format(
                                    price.totalAmount,
                                    item.currency,
                                    locale: locale,
                                  ),
                                ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// True once payment went through (the receipt is only shown then).
  bool _paid = false;
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: AppTypography.display(size: 18)),
      );
}

/// A time to choose, with what was chosen on its button.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minute,
    required this.onTap,
  });

  final String label;

  /// Minutes from midnight; null until it is chosen.
  final int? minute;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = minute;
    final value = m == null
        ? context.l10n.itemBookChooseTime
        : TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context);
    return Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Text(label, style: AppTypography.body()),
          ),
        ),
        Semantics(
          label: label,
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.schedule_rounded, size: 18),
            label: Text(value),
          ),
        ),
      ],
    );
  }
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
    required this.pricing,
    required this.loading,
    required this.error,
    required this.currency,
    required this.missing,
    required this.when,
    required this.locale,
    required this.l10n,
    required this.formatter,
  });

  final VenuePricing? pricing;
  final bool loading;
  final String? error;
  final String currency;

  /// What to choose before there is a price; null once it's all there.
  final String? missing;

  /// The time the price is for, as label and value.
  final List<(String, String)> when;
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
    if (missing != null) {
      content = Text(
        missing!,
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
          for (final (label, value) in when) row(label, value),
          row(l10n.bookPackage, m(p.itemsTotal)),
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
