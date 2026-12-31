import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart'
    show isPriceChanged, isRefused;
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/features/booking/presentation/widgets/booked_days_notice.dart';
import 'package:flutter_template/features/booking/presentation/widgets/cancellation_line.dart';
import 'package:flutter_template/features/booking/presentation/widgets/event_place_field.dart';
import 'package:flutter_template/features/booking/presentation/widgets/item_booking_steps.dart';
import 'package:flutter_template/features/booking/presentation/widgets/pay_dialogs.dart';
import 'package:flutter_template/features/booking/presentation/widgets/schedule_conflict_note.dart';
import 'package:flutter_template/features/booking/presentation/widgets/voucher_line.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart'
    show catalogPriceLabel;
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/location/address_locator.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/video/listing_video.dart';
import 'package:flutter_template/shared/widgets/booked_check.dart';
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
  // The delivery address, one box per part.
  final _street = TextEditingController();
  final _barangay = TextEditingController();
  final _city = TextEditingController();
  final _province = TextEditingController();
  final _zip = TextEditingController();
  bool _locating = false;

  /// Where a service is wanted: the chosen [EventPlace.key], and what it
  /// sends. "Somewhere else" sends the venue name with the address boxes.
  String? _placeKey;
  String _placeLocation = '';
  final _venueName = TextEditingController();
  final _notes = TextEditingController();

  /// The first day, and the last when more than one day is booked.
  DateTime? _start;
  DateTime? _end;

  static const _maxDays = 60;

  /// Services only: separate days, each its own session (api#857), picked
  /// one tap at a time. [_start] is then the earliest of them.
  bool _separate = false;
  final Set<DateTime> _picked = {};
  static const _maxSessions = 14;

  /// Every day from the first to the last, both counted.
  int get _days => _end == null || _start == null
      ? 1
      : DateTime.utc(_end!.year, _end!.month, _end!.day)
              .difference(
                DateTime.utc(_start!.year, _start!.month, _start!.day),
              )
              .inDays +
          1;
  int _quantity = 1;
  bool _delivery = false;

  Set<DateTime> _blocked = {};

  /// The booked days could not be loaded, so every day looks free.
  bool _blockedFailed = false;
  VenuePricing? _pricing;

  /// What the person already has booked over the chosen days.
  List<ScheduleConflict> _conflicts = const [];
  bool _priceLoading = false;
  String? _priceError;
  int _priceToken = 0;

  /// The voucher the price was worked out with; empty when there is none.
  String _voucher = '';

  /// Why the voucher in use was dropped, shown under the price.
  String? _voucherNotice;

  BookingReceipt? _receipt;

  /// What [_receipt] was created for. It is reused only while the choices are
  /// unchanged; after any edit the old booking holds the old dates and amount.
  ItemBookingRequest? _receiptFor;
  bool _busy = false;

  _ItemStep _step = _ItemStep.when;

  /// Set once Next found something missing: from then on the missing
  /// fields are marked, and each mark clears as its field is filled.
  bool _showErrors = false;

  /// The Terms of Service and cancellation policy are agreed to.
  bool _agreed = false;

  /// The cancellation policy the box agrees to is on screen: loaded, or known
  /// to be none (mobile#829).
  bool get _policyShown =>
      ref.read(itemCancellationProvider(widget.item)) is AsyncData;

  bool get _isGear => widget.item.kind == CatalogKind.gear;

  @override
  void initState() {
    super.initState();
    unawaited(_loadBlocked());
  }

  @override
  void dispose() {
    for (final c in [_street, _barangay, _city, _province, _zip]) {
      c.dispose();
    }
    _venueName.dispose();
    _notes.dispose();
    super.dispose();
  }

  ItemBookingRequest get _request => _requestWith(_voucher);

  ItemBookingRequest _requestWith(String voucher) => ItemBookingRequest(
        item: widget.item,
        start: _start ?? _today,
        days: _separate ? 1 : _days,
        sessionDays: _separate ? _picked.toList() : const [],
        quantity: _quantity,
        delivery: _delivery,
        address: _address,
        location: _eventLocation,
        notes: _notes.text,
        voucherCode: voucher,
      );

  Future<void> _loadBlocked() async {
    if (_blockedFailed) setState(() => _blockedFailed = false);
    try {
      final days = await ref
          .read(itemBookingRepositoryProvider)
          .blockedDays(widget.item, location: _eventLocation);
      if (mounted) setState(() => _blocked = days);
    } on Object {
      // Every day is still offered and the server refuses a taken one, but
      // the calendar says it could not check, and can ask again.
      if (mounted) setState(() => _blockedFailed = true);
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
        if (_voucher.isNotEmpty && isRefused(e)) {
          // The code no longer holds for these choices: say so, and price
          // without it.
          _voucher = '';
          _voucherNotice = e.message;
          unawaited(_reprice());
          return;
        }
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

  /// Prices the booking with [code]. The price on screen stays when the API
  /// refuses it; the answer says why.
  Future<String?> _applyVoucher(String code) async {
    final l10n = context.l10n;
    final token = ++_priceToken;
    try {
      final price = await ref
          .read(itemBookingRepositoryProvider)
          .price(_requestWith(code));
      if (mounted && token == _priceToken) {
        setState(() {
          _voucher = code;
          _pricing = price;
          _voucherNotice = null;
        });
      }
      return null;
    } on AppException catch (e) {
      return e.message;
    } on Object {
      return l10n.bookVoucherFailed;
    }
  }

  void _removeVoucher() {
    _voucher = '';
    _voucherNotice = null;
    unawaited(_reprice());
  }

  /// Like the event calendar: the first tap picks the first day, a later
  /// tap the last, and every day in between counts. A tap before the first
  /// day, or past a booked day, starts again from that day.
  void _pickDay(DateTime day) {
    if (_separate) {
      final d = DateTime(day.year, day.month, day.day);
      if (!_picked.contains(d) && _picked.length >= _maxSessions) {
        showTopToast(context, context.l10n.bookMaxSessions(_maxSessions));
        return;
      }
      _change(() {
        if (!_picked.remove(d)) _picked.add(d);
        _start = _picked.isEmpty
            ? null
            : _picked.reduce((a, b) => a.isBefore(b) ? a : b);
        _end = null;
      });
      return;
    }
    final start = _start;
    final makesRange = start != null &&
        _end == null &&
        day.isAfter(start) &&
        !_blocked.any((u) {
          final d = DateTime(u.year, u.month, u.day);
          return d.isAfter(start) && !d.isAfter(day);
        });
    if (!makesRange) {
      _change(() {
        _start = day;
        _end = null;
      });
      return;
    }
    final days = DateTime.utc(day.year, day.month, day.day)
            .difference(DateTime.utc(start.year, start.month, start.day))
            .inDays +
        1;
    if (days > _maxDays) {
      showTopToast(context, context.l10n.bookMaxDays(_maxDays));
      return;
    }
    _change(() => _end = day);
  }

  /// "12 Session Road, Kayang-Hilltop, Baguio City, Benguet 2600".
  String get _address {
    String part(TextEditingController c) => c.text.trim();
    final last =
        [part(_province), part(_zip)].where((p) => p.isNotEmpty).join(' ');
    return [part(_street), part(_barangay), part(_city), last]
        .where((p) => p.isNotEmpty)
        .join(', ');
  }

  /// The address, one box per part, with "Use my current location" above.
  /// For a service's "Somewhere else" the venue's name comes first.
  List<Widget> _addressFields(
    AppLocalizations l10n, {
    bool venueName = false,
  }) =>
      [
        OutlinedButton.icon(
          key: const Key('item-book-use-location'),
          onPressed: _locating ? null : _useMyLocation,
          icon: _locating
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
          label: Text(
            _locating ? l10n.itemBookLocating : l10n.itemBookUseLocation,
          ),
        ),
        const SizedBox(height: 16),
        if (venueName)
          _AddressField(
            fieldKey: const Key('item-book-venue-name'),
            controller: _venueName,
            label: l10n.itemBookVenueName,
            autofill: AutofillHints.organizationName,
          ),
        // One box per part, each with a label that stays once typed.
        _AddressField(
          fieldKey: const Key('item-book-street'),
          controller: _street,
          label: l10n.itemBookStreet,
          errorText: _emptyError(_street, l10n.itemBookErrStreet),
          onChanged: _onAddressTyped,
          autofill: AutofillHints.streetAddressLine1,
        ),
        _AddressField(
          fieldKey: const Key('item-book-barangay'),
          controller: _barangay,
          label: l10n.itemBookBarangay,
          autofill: AutofillHints.sublocality,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _AddressField(
                fieldKey: const Key('item-book-city'),
                controller: _city,
                label: l10n.itemBookCity,
                errorText: _emptyError(_city, l10n.itemBookErrCity),
                onChanged: _onAddressTyped,
                autofill: AutofillHints.addressCity,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AddressField(
                fieldKey: const Key('item-book-zip'),
                controller: _zip,
                label: l10n.itemBookZip,
                autofill: AutofillHints.postalCode,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        _AddressField(
          fieldKey: const Key('item-book-province'),
          controller: _province,
          label: l10n.itemBookProvince,
          autofill: AutofillHints.addressState,
          last: true,
        ),
      ];

  /// The address boxes are needed: gear delivered, or a service somewhere
  /// not on the list.
  bool get _needsAddress => _isGear ? _delivery : _placeIsOther;

  /// The line under a box that is still empty after Next, or null.
  String? _emptyError(TextEditingController c, String message) =>
      _showErrors && _needsAddress && c.text.trim().isEmpty ? message : null;

  /// Redraws the marks while the person types, once they are shown.
  ValueChanged<String>? get _onAddressTyped =>
      _showErrors ? (_) => setState(() {}) : null;

  bool get _placeIsOther => _placeKey == EventPlace.otherKey;

  /// The place a service booking sends: the chosen booking or Place, or the
  /// venue name and address typed under "Somewhere else".
  String get _eventLocation {
    if (_isGear || _placeKey == null) return '';
    if (!_placeIsOther) return _placeLocation;
    return [_venueName.text.trim(), _address]
        .where((p) => p.isNotEmpty)
        .join(', ');
  }

  void _pickPlace(EventPlace place) {
    setState(() {
      _placeKey = place.key;
      _placeLocation = place.location;
    });
    unawaited(_loadBlocked());
  }

  /// Fills the address from where the phone is; every box stays editable.
  Future<void> _useMyLocation() async {
    final l10n = context.l10n;
    setState(() => _locating = true);
    final found = await ref.read(addressLocatorProvider).current();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (found.outcome) {
      case LocateOutcome.ok:
        final a = found.address;
        void fill(TextEditingController c, String? value) {
          if (value != null) c.text = value;
        }
        setState(() {
          fill(_street, a.street);
          fill(_barangay, a.barangay);
          fill(_city, a.city);
          fill(_province, a.province);
          fill(_zip, a.postalCode);
        });
        showTopToast(context, l10n.itemBookLocationCheck);
      case LocateOutcome.denied:
        showTopToast(context, l10n.areaLocationDenied);
      case LocateOutcome.serviceOff:
        showTopToast(context, l10n.areaLocationOff);
      case LocateOutcome.failed:
        showTopToast(context, l10n.itemBookLocationFailed);
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    unawaited(_reprice());
  }

  String? _missing(AppLocalizations l10n) {
    if (_start == null) return l10n.itemBookNeedDate;
    final noAddress = _street.text.trim().isEmpty || _city.text.trim().isEmpty;
    if (_isGear && _delivery && noAddress) {
      return l10n.itemBookNeedAddress;
    }
    if (!_isGear && _placeKey == null) {
      return l10n.itemBookNeedLocation;
    }
    if (!_isGear && _placeIsOther && noAddress) {
      return l10n.itemBookNeedEventAddress;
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
      setState(() => _showErrors = true);
      showTopToast(context, missing);
      return;
    }
    final price = _pricing;
    if (price == null || _busy || !_agreed || !_policyShown) return;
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
      // The Bookings tab lists it straight away.
      ref.invalidate(myItemBookingsProvider);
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

  /// Back one step; the first step closes the page. Nothing happens while
  /// the booking or payment is going through: leaving then would hide
  /// whether it worked.
  void _back() {
    if (_busy) return;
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
      setState(() => _showErrors = true);
      showTopToast(context, missing);
      return;
    }
    // A typed address is checked for travel days once it is complete.
    if (_placeIsOther) unawaited(_loadBlocked());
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
      return ItemBookedView(
        receipt: _receipt!,
        kind: _isGear ? 'asset' : 'service',
        l10n: l10n,
        locale: locale,
      );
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
                onLeading: _busy ? null : _back,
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

  /// "Sat 13 Dec · 1 day" or "13 Dec – 15 Dec · 3 days", once picked.
  String? _whenLabel(AppLocalizations l10n, String locale) {
    final start = _start;
    if (start == null) return null;
    if (_separate && _picked.length > 1) {
      final days = _picked.toList()..sort();
      final shown = [
        for (final d in days.take(3)) DateFormat('d MMM', locale).format(d),
      ].join(', ');
      return '$shown${days.length > 3 ? ', …' : ''} · '
          '${l10n.bookSessionCount(days.length)}';
    }
    final end = _end;
    final dates = end == null
        ? DateFormat('EEE d MMM', locale).format(start)
        : '${DateFormat('d MMM', locale).format(start)} – '
            '${DateFormat('d MMM', locale).format(end)}';
    return '$dates · ${l10n.bookDayCount(_days)}';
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
            item: item,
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
          if (!_isGear) ...[
            SegmentedButton<bool>(
              key: const Key('item-book-separate'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.bookDaysInARow)),
                ButtonSegment(value: true, label: Text(l10n.bookSeparateDays)),
              ],
              selected: {_separate},
              onSelectionChanged: (s) => _change(() {
                _separate = s.first;
                _picked.clear();
                _start = null;
                _end = null;
              }),
            ),
            if (_separate) ...[
              const SizedBox(height: 8),
              Text(
                l10n.bookSeparateDaysHint,
                style: AppTypography.body(size: 13, color: context.fox.muted),
              ),
            ],
            const SizedBox(height: 16),
          ],
          BookingCalendar(
            month: _month,
            today: _today,
            selected: _separate ? null : _start,
            picked: _separate ? _picked : const {},
            rangeEnd: _separate ? null : _end,
            unavailable: _blocked,
            onSelect: _pickDay,
            onMonthChanged: (m) => setState(() => _month = m),
          ),
          if (_blockedFailed) ...[
            const SizedBox(height: 12),
            BookedDaysNotice(onRetry: _loadBlocked),
          ],
          if (_conflicts.isNotEmpty) ...[
            const SizedBox(height: 20),
            ScheduleConflictNote(
              _conflicts,
              key: const Key('item-book-conflicts'),
            ),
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
              const SizedBox(height: 24),
              _Section(l10n.itemBookAddress),
              ..._addressFields(l10n),
            ],
          ] else ...[
            // The question stays above the field once a place is chosen.
            _Section(l10n.itemBookLocation),
            EventPlaceField(
              start: _start ?? _today,
              end: _end ?? _start ?? _today,
              selected: _placeKey,
              onPick: _pickPlace,
              errorText: _showErrors && _placeKey == null
                  ? l10n.itemBookErrPlace
                  : null,
            ),
            if (_placeIsOther) ...[
              const SizedBox(height: 16),
              ..._addressFields(l10n, venueName: true),
            ],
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
                        ? '${l10n.itemBookDelivery} · $_address'
                        : l10n.itemBookPickup,
                    onEdit: () => _go(_ItemStep.details),
                  ),
                ] else
                  ItemEditRow(
                    label: l10n.itemBookReviewWhere,
                    value: _eventLocation,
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
            ScheduleConflictNote(
              _conflicts,
              key: const Key('item-book-conflicts'),
            ),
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
            onRetry: _reprice,
            // A sample has no server to check a code with.
            voucher: item.isSample
                ? null
                : VoucherLine(
                    code: _voucher,
                    notice: _voucherNotice,
                    enabled: !_priceLoading,
                    onApply: _applyVoucher,
                    onRemove: _removeVoucher,
                  ),
          ),
          const SizedBox(height: 12),
          // What "I agree to the cancellation policy" on Pay refers to.
          CancellationLine(
            terms: ref.watch(itemCancellationProvider(item)),
            onRetry: () => ref.invalidate(itemCancellationProvider(item)),
          ),
        ]),
      _ItemStep.pay => ItemPayStep(
          total: _pricing?.totalAmount ?? 0,
          currency: item.currency,
          title: item.title,
          when: _whenLabel(l10n, locale) ?? '',
          locale: locale,
          formatter: money,
          onPay: _agreed && _policyShown && !_busy ? _book : null,
          onBreakdown: _back,
          terms: PayTermsCheckbox(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v),
            onTerms: _openTerms,
            onCancellation: _back,
            policy: ref.watch(itemCancellationProvider(item)),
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
          _agreed && _policyShown && !_busy && price != null ? _book : null,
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
    required this.onRetry,
    this.voucher,
  });

  /// The voucher line, or null where none can be used.
  final Widget? voucher;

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

  /// Asks for the price again after it could not be loaded.
  final VoidCallback onRetry;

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
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error!,
            style: AppTypography.body(color: AppColors.error),
          ),
          TextButton(
            key: const Key('item-book-price-retry'),
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
        ],
      );
    } else if (p != null) {
      content = Column(
        children: [
          // The day is on the When line above; this is what it costs.
          row(label, m(p.itemsTotal)),
          if (p.discountAmount > 0)
            row(l10n.bookDiscount, '-${m(p.discountAmount)}'),
          row(l10n.bookServiceFee, m(p.platformFeeAmount)),
          if (voucher case final line?) line,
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

/// "You're booked": the reference and the amount, then where to go next:
/// the booking itself, a chat with the Provider, or Done. A sample has only
/// Done. Public so tests can show it with a receipt.
class ItemBookedView extends ConsumerStatefulWidget {
  const ItemBookedView({
    required this.receipt,
    required this.kind,
    required this.l10n,
    required this.locale,
    super.key,
  });

  final BookingReceipt receipt;

  /// `asset` or `service`, as the item pass's route names it.
  final String kind;
  final AppLocalizations l10n;
  final String locale;

  @override
  ConsumerState<ItemBookedView> createState() => _ItemBookedViewState();
}

class _ItemBookedViewState extends ConsumerState<ItemBookedView> {
  bool _opening = false;

  /// The booking names its Provider; the chat opens with them.
  Future<void> _message() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final booking = await ref
          .read(itemBookingsRepositoryProvider)
          .byId(widget.kind, widget.receipt.id);
      if (booking.ownerId.isEmpty) {
        throw const FormatException('The booking names no Provider');
      }
      final id = await ref
          .read(directChatRepositoryProvider)
          .startWithUser(booking.ownerId);
      if (mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : widget.l10n.messageStartFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final receipt = widget.receipt;
    final l10n = widget.l10n;
    final locale = widget.locale;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BookedCheck(
                key: Key('booked-check'),
                background: AppColors.accent,
                tick: AppColors.onAccent,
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
              if (!receipt.isSample) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const Key('item-booked-pass'),
                    // In place of this page: Back from the pass goes where
                    // the booking started, not to the steps again.
                    onPressed: () => context.pushReplacement(
                      RouteNames.itemBookingPassOf(widget.kind, receipt.id),
                    ),
                    child: Text(l10n.itemBookedSeeBooking),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('item-booked-message'),
                    onPressed: _opening ? null : _message,
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: Text(l10n.itemBookedMessage),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              SizedBox(
                width: double.infinity,
                child: receipt.isSample
                    ? ElevatedButton(
                        onPressed: () => context.pop(),
                        child: Text(l10n.itemBookDone),
                      )
                    : TextButton(
                        key: const Key('item-booked-done'),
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

/// One part of the delivery address: an outlined box with a label that stays
/// above the text once it is typed.
class _AddressField extends StatelessWidget {
  const _AddressField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.autofill,
    this.keyboardType,
    this.last = false,
    this.errorText,
    this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String autofill;
  final TextInputType? keyboardType;
  final bool last;

  /// The line under the box, in red, when it is still needed.
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: TextField(
        key: fieldKey,
        controller: controller,
        onChanged: onChanged,
        keyboardType: keyboardType,
        textCapitalization: TextCapitalization.words,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        autofillHints: [autofill],
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          errorText: errorText,
        ),
      ),
    );
  }
}
