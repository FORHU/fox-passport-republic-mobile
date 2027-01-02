import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/features/booking/presentation/widgets/booked_days_notice.dart';
import 'package:flutter_template/features/booking/presentation/widgets/booking_result_views.dart';
import 'package:flutter_template/features/booking/presentation/widgets/pay_dialogs.dart';
import 'package:flutter_template/features/booking/presentation/widgets/schedule_conflict_note.dart';
import 'package:flutter_template/features/booking/presentation/widgets/voucher_line.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/guests/unsaved_guests_notice.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/unsaved_visibility_notice.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/visibility/who_can_come_step.dart';
import 'package:flutter_template/shared/widgets/booking_calendar.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

enum _Step { dates, guests, who, review, pay, done }

/// Venue booking, full screen: dates, guests, review, pay, then the ticket or
/// the "request sent" notice. The selection and the next action stay pinned
/// to the bottom of every step.
class BookingFlowPage extends ConsumerStatefulWidget {
  const BookingFlowPage({
    required this.venue,
    this.package,
    this.excluded = const {},
    super.key,
  });

  /// The venue being booked, or the event when [package] is set.
  final CatalogItem venue;
  final EventPackage? package;
  final Set<String> excluded;

  @override
  ConsumerState<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends ConsumerState<BookingFlowPage> {
  static const _maxGuests = 100000;

  /// The longest range that can be booked at once, both ends counted.
  static const _maxDays = 60;

  late BookingSelection _selection = BookingSelection(
    venue: widget.venue,
    package: widget.package,
    excluded: widget.excluded,
    // An event starts at two guests, as on the web; a venue at what it holds.
    guests: widget.package != null
        ? math.min(2, widget.package!.spotsLeft ?? 2).clamp(1, 2)
        : math.max(1, widget.venue.capacity ?? 1),
  );
  final _today = DateTime.now();
  late DateTime _month = DateTime(_today.year, _today.month);
  final _notes = TextEditingController();

  _Step _step = _Step.dates;
  Set<DateTime> _unavailable = {};

  /// The booked days could not be loaded, so every day looks free.
  bool _unavailableFailed = false;

  /// What the person already has booked over the chosen days (#718's check,
  /// as gear and services have it). A slower earlier answer never replaces a
  /// newer one.
  List<ScheduleConflict> _conflicts = const [];
  int _conflictsToken = 0;

  VenuePricing? _pricing;
  String? _priceError;
  bool _priceLoading = false;

  /// Why the voucher in use was dropped, shown under the price.
  String? _voucherNotice;

  /// Counts price requests, so a slower earlier answer never replaces a
  /// newer one after a quick edit on Review.
  int _priceToken = 0;

  /// The guest list, kept here until there is a booking to save it to.
  List<Guest> _guestList = const [];

  /// "Who can come?" is a step of its own while public events are on.
  late final bool _asksWho = ref.read(publicEventsEnabledProvider);
  EventVisibility _visibility = const EventVisibility();

  /// The payment dialog tapped, so "You're booked" after it does not.
  bool _celebrated = false;

  BookingReceipt? _receipt;

  /// The choices [_receipt] was created for. A receipt is only reused while
  /// they are unchanged; after any edit the old booking holds the old date,
  /// guests and amount.
  BookingSelection? _receiptFor;
  bool _paying = false;
  SavedCard? _savedCard;
  // A saved card is never charged just because it exists or finishes loading.
  // The payer must tap its row to select it.
  bool _useNewCard = true;
  bool _saveCardForNextTime = false;

  /// The Terms of Service and cancellation policy are agreed to.
  bool _agreed = false;

  bool get _canPay => _agreed && _policyShown;

  /// The cancellation policy the box agrees to is on screen: loaded, or known
  /// to be none (mobile#829).
  bool get _policyShown => ref.read(_cancellationProvider) is AsyncData;

  @override
  void initState() {
    super.initState();
    unawaited(_loadUnavailable());
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadUnavailable() async {
    if (_unavailableFailed) setState(() => _unavailableFailed = false);
    try {
      final days = await ref.read(bookingRepositoryProvider).unavailableDates(
            widget.venue,
            templateId: widget.package?.id,
            from: DateTime(_today.year, _today.month, _today.day),
          );
      if (mounted) setState(() => _unavailable = days);
    } on Object {
      // Every day is still offered and the server refuses a taken one, but
      // the calendar says it could not check, and can ask again.
      if (mounted) setState(() => _unavailableFailed = true);
    }
  }

  Future<void> _loadPrice() async {
    // Already booked at this price, only not paid yet. Asking again would
    // refuse a voucher for one use: this very booking holds it.
    if (_pricing != null && _receipt != null && _receiptFor == _selection) {
      return;
    }
    final token = ++_priceToken;
    setState(() {
      _priceLoading = true;
      _priceError = null;
      _pricing = null;
    });
    final l10n = context.l10n;
    bool current() => mounted && token == _priceToken;
    try {
      final price = await ref.read(bookingRepositoryProvider).price(_selection);
      if (current()) setState(() => _pricing = price);
    } on AppException catch (e) {
      if (!current()) return;
      if (_selection.voucherCode.isNotEmpty && isRefused(e)) {
        // The code no longer holds for these choices: say so, and price
        // without it.
        _selection = _selection.copyWith(voucherCode: '');
        _voucherNotice = e.message;
        unawaited(_loadPrice());
        return;
      }
      setState(() => _priceError = e.message);
    } on Object {
      if (current()) setState(() => _priceError = l10n.bookPriceFailed);
    } finally {
      if (current()) setState(() => _priceLoading = false);
    }
  }

  /// Prices the booking with [code]. The price on screen stays when the API
  /// refuses it; the answer says why.
  Future<String?> _applyVoucher(String code) async {
    final l10n = context.l10n;
    final token = ++_priceToken;
    final wanted = _selection.copyWith(voucherCode: code);
    try {
      final price = await ref.read(bookingRepositoryProvider).price(wanted);
      if (mounted && token == _priceToken) {
        setState(() {
          _selection = wanted;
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
    _selection = _selection.copyWith(voucherCode: '');
    _voucherNotice = null;
    unawaited(_loadPrice());
  }

  /// Looks up what the person already has on the chosen days. The page is
  /// behind sign-in, and a failed check shows nothing.
  Future<void> _loadConflicts() async {
    final token = ++_conflictsToken;
    final selection = _selection;
    final found =
        await ref.read(bookingRepositoryProvider).conflicts(selection);
    if (mounted && token == _conflictsToken) {
      setState(() => _conflicts = found);
    }
  }

  /// The first tap picks a day. A second, later tap makes it a range covering
  /// every day between, unless a booked day is in the way. Tapping again
  /// after a range, or an earlier day, starts over from that day. A range
  /// longer than [_maxDays] is refused: the days picked stay, and a toast
  /// says why.
  void _pickDate(DateTime day) {
    final start = _selection.date;
    final makesRange = start != null &&
        _selection.endDate == null &&
        day.isAfter(start) &&
        !_unavailable.any((u) {
          final d = DateTime(u.year, u.month, u.day);
          return d.isAfter(start) && !d.isAfter(day);
        });
    if (!makesRange) {
      setState(() => _selection = _selection.withDates(day, null));
      unawaited(_loadConflicts());
      return;
    }
    final range = _selection.withDates(start, day);
    if (range.days > _maxDays) {
      showTopToast(context, context.l10n.bookMaxDays(_maxDays));
      return;
    }
    setState(() => _selection = range);
    unawaited(_loadConflicts());
  }

  void _go(_Step step) {
    setState(() => _step = step);
    if (step == _Step.review) unawaited(_loadPrice());
  }

  /// Leaves the step, unless a booking or payment is going through: leaving
  /// then would hide whether it worked.
  void _back() {
    if (_paying) return;
    switch (_step) {
      case _Step.dates:
      case _Step.done:
        context.pop();
      case _Step.guests:
        _go(_Step.dates);
      case _Step.who:
        _go(_Step.guests);
      case _Step.review:
        _go(_asksWho ? _Step.who : _Step.guests);
      case _Step.pay:
        _go(_Step.review);
    }
  }

  /// More people are on the guest list than are being booked for.
  bool get _listTooLong => _guestList.length > _selection.guests;

  /// Booked places that are not on the guest list.
  int get _room => math.max(0, _selection.guests - _guestList.length);

  void _openGuestList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuestDraftPage(
          guests: _guestList,
          capacity: _selection.guests,
          onChanged: (guests) => setState(() => _guestList = guests),
        ),
      ),
    );
  }

  /// After paying: the booking's own guest list, where invites go out.
  void _inviteGuests() {
    final id = _receipt?.id;
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingGuestsPage(bookingId: id),
      ),
    );
  }

  /// The booking exists: its guest list and who can come can be saved. The
  /// booking stands whether or not this works; the result screen says, and can
  /// try again.
  void _saveChoices(BookingReceipt receipt) {
    _refreshBookings();
    if (receipt.isSample) return;
    if (_guestList.isNotEmpty) {
      unawaited(
        ref.read(unsavedGuestsProvider.notifier).save(receipt.id, _guestList),
      );
    }
    if (_asksWho && _visibility.isPublic) {
      unawaited(
        ref
            .read(unsavedVisibilityProvider.notifier)
            .save(receipt.id, _visibility),
      );
    }
  }

  /// The Bookings tab stays open behind this page, so it is told to load
  /// again: otherwise it shows the list from before this booking.
  void _refreshBookings() {
    if (mounted) ref.invalidate(upcomingTicketsProvider);
  }

  /// A public event (api#578): the booking is made and the owner asked;
  /// it is paid only once everyone agreed, from the agreement page.
  bool get _asksOwner => _asksWho && _visibility.isPublic;

  Future<void> _requestPublic(VenuePricing price) async {
    setState(() => _paying = true);
    try {
      final selection = _selection;
      final existing = _receipt;
      final receipt = existing != null && _receiptFor == selection
          ? existing
          : await ref.read(bookingRepositoryProvider).create(selection, price);
      _receipt = receipt;
      _receiptFor = selection;
      _refreshBookings();
      if (receipt.isSample) {
        if (mounted) setState(() => _step = _Step.done);
        return;
      }
      if (_guestList.isNotEmpty) {
        unawaited(
          ref.read(unsavedGuestsProvider.notifier).save(receipt.id, _guestList),
        );
      }
      try {
        await ref
            .read(visibilityRepositoryProvider)
            .save(receipt.id, _visibility);
      } on Object {
        // Nobody was asked yet; Send request tries again with this booking.
        if (mounted) showTopToast(context, context.l10n.agreementSendFailed);
        return;
      }
      if (mounted) {
        context.pushReplacement(RouteNames.publicAgreement(receipt.id));
      }
    } on Object catch (e) {
      _bookingFailed(e);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  /// Says why nothing was booked or paid. When the price has changed, it goes
  /// back to Review, which loads the new one.
  void _bookingFailed(Object e) {
    if (!mounted) return;
    showTopToast(
      context,
      e is AppException ? e.message : context.l10n.bookFailed,
    );
    if (isPriceChanged(e)) _go(_Step.review);
  }

  /// Review's button: a request is sent as is; otherwise on to payment.
  Future<void> _continueFromReview() async {
    final price = _pricing;
    if (price == null) return;
    if (_asksOwner) {
      await _requestPublic(price);
      return;
    }
    if (!price.needsApproval) {
      _go(_Step.pay);
      return;
    }
    setState(() => _paying = true);
    try {
      final receipt =
          await ref.read(bookingRepositoryProvider).create(_selection, price);
      if (!mounted) return;
      setState(() {
        _receipt = receipt;
        _receiptFor = _selection;
        _step = _Step.done;
      });
      _saveChoices(receipt);
    } on Object catch (e) {
      _bookingFailed(e);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  /// Opens the chat with whoever runs it: a package's host (its Event
  /// Foxer), or the venue's inbox, where the owner answers.
  Future<void> _messageOwner() async {
    final l10n = context.l10n;
    final venue = _selection.venue;
    if (venue.isSample) {
      showTopToast(context, l10n.messageOwnerSample);
      return;
    }
    final host = _selection.package?.hostId;
    try {
      final messages = ref.read(messagesRepositoryProvider);
      final id = host != null
          ? await messages.startWithUser(host)
          : await messages.startVenueInbox(venue.id);
      ref.invalidate(conversationsProvider);
      if (mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.messageStartFailed,
        );
      }
    }
  }

  /// Asks once more, then pays.
  Future<void> _confirmAndPay() async {
    final price = _pricing;
    if (price == null || _paying || !_canPay) return;
    // Freeze the payment choice on the tap. Saved cards can finish loading
    // while the confirmation dialog is open; a card that wasn't shown then
    // must never silently become the card charged.
    final cardsAtTap = ref.read(savedCardsProvider).value ?? const [];
    final usableCardsAtTap =
        cardsAtTap.where((card) => !card.expiredAt(DateTime.now())).toList();
    final savedCardAtTap = _useNewCard
        ? null
        : usableCardsAtTap
                .where((card) => card.id == _savedCard?.id)
                .firstOrNull ??
            usableCardsAtTap.firstOrNull;
    final saveCardAtTap = _saveCardForNextTime;
    final locale = Localizations.localeOf(context).toString();
    final ok = await showPayConfirmSheet(
      context,
      amount: formatMoney(
        price.totalAmount,
        _selection.venue.currency,
        locale: locale,
      ),
      venue: _selection.venue.title,
      when: _selection.dateLabel(locale) ?? '',
    );
    if (ok && mounted) {
      await _pay(
        savedCard: savedCardAtTap,
        saveCard: savedCardAtTap == null &&
            defaultTargetPlatform == TargetPlatform.android &&
            saveCardAtTap,
      );
    }
  }

  Future<void> _openTerms() async {
    final opened = await openWebApp('/terms');
    if (!opened && mounted) {
      showTopToast(context, context.l10n.registerLegalUnavailable);
    }
  }

  Future<void> _pay({SavedCard? savedCard, bool saveCard = false}) async {
    final price = _pricing;
    if (price == null || _paying) return;
    if (!_canPay) return;
    final l10n = context.l10n;
    final repo = ref.read(bookingRepositoryProvider);
    setState(() => _paying = true);
    try {
      // Create the booking once; a retry after a failed payment reuses it, but
      // only while nothing was changed since.
      final selection = _selection;
      final existing = _receipt;
      final receipt = existing != null && _receiptFor == selection
          ? existing
          : await repo.create(selection, price);
      _receipt = receipt;
      _receiptFor = selection;
      // Suppliers asked first answer before it can be paid; it is paid later
      // from the booking, once they have.
      if (receipt.awaitingSuppliers == 0) {
        if (savedCard != null) {
          await repo.payWithSavedCard(receipt, savedCard);
        } else if (repo.usesAndroidNativeSheet) {
          await repo.payWithNewCard(receipt, saveCard: saveCard);
        } else {
          await repo.pay(receipt);
        }
        if (mounted) {
          // Paid: the button stops spinning behind the dialog.
          setState(() {
            _paying = false;
            _celebrated = true;
          });
          await showPaymentSuccessDialog(
            context,
            amount: formatMoney(
              receipt.totalAmount,
              receipt.currency,
              locale: Localizations.localeOf(context).toString(),
            ),
            venue: _selection.venue.title,
          );
        }
      }
      if (mounted) {
        setState(() => _step = _Step.done);
        _saveChoices(receipt);
      }
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      _bookingFailed(e);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final steps = _asksWho ? 4 : 3;
    final filled = switch (_step) {
      _Step.dates => 1,
      _Step.guests => 2,
      _Step.who => 3,
      _Step.review => steps,
      _ => 0,
    };

    return PopScope(
      canPop: _step == _Step.dates || _step == _Step.done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: switch (_step) {
            _Step.done => _receipt == null
                ? const SizedBox.shrink()
                : _receipt!.awaitingSuppliers > 0
                    ? BookingAwaitingSuppliersView(
                        receipt: _receipt!,
                        notice: _guestNotice,
                        onViewBooking: () => context.go(RouteNames.tickets),
                        onBackHome: () => context.go(RouteNames.home),
                      )
                    : _receipt!.needsApproval
                        ? BookingRequestSentView(
                            selection: _selection,
                            receipt: _receipt!,
                            notice: _guestNotice,
                            onMessageOwner: _messageOwner,
                            onBackHome: () => context.go(RouteNames.home),
                          )
                        : BookingConfirmedView(
                            selection: _selection,
                            receipt: _receipt!,
                            notice: _guestNotice,
                            onViewTicket: () => context.go(RouteNames.tickets),
                            onInviteGuests: _selection.venue.isSample
                                ? null
                                : _inviteGuests,
                            onMessageOwner: _messageOwner,
                            onBackHome: () => context.go(RouteNames.home),
                            vibrate: !_celebrated,
                          ),
            _ => Column(
                children: [
                  _Header(
                    title: _step == _Step.pay
                        ? l10n.bookPayTitle
                        : _selection.venue.title,
                    leadingIcon: _step == _Step.dates
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    leadingLabel:
                        _step == _Step.dates ? l10n.bookClose : l10n.bookBack,
                    onLeading: _paying ? null : _back,
                    counter: filled == 0
                        ? null
                        : l10n.bookStepCounter(filled, steps),
                    filled: filled,
                    steps: steps,
                    title2: _step == _Step.review ? l10n.bookReviewTitle : null,
                  ),
                  Expanded(child: _body(l10n, locale)),
                  _bottomBar(l10n, locale),
                ],
              ),
          },
        ),
      ),
    );
  }

  Widget? get _guestNotice {
    final receipt = _receipt;
    if (receipt == null) return null;
    final notices = [
      if (_guestList.isNotEmpty) UnsavedGuestsNotice(bookingId: receipt.id),
      if (_asksWho && _visibility.isPublic)
        UnsavedVisibilityNotice(bookingId: receipt.id),
    ];
    return notices.isEmpty ? null : Column(children: notices);
  }

  Widget _body(AppLocalizations l10n, String locale) {
    final savedCards = ref.watch(savedCardsProvider).value ?? const [];
    final usableCards =
        savedCards.where((card) => !card.expiredAt(DateTime.now())).toList();
    final selectedCard = _useNewCard
        ? null
        : usableCards.where((card) => card.id == _savedCard?.id).firstOrNull ??
            usableCards.firstOrNull;
    return switch (_step) {
      _Step.dates => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: [
            Text(l10n.bookWhenTitle, style: AppTypography.display(size: 24)),
            const SizedBox(height: 16),
            BookingCalendar(
              month: _month,
              today: _today,
              selected: _selection.date,
              rangeEnd: _selection.endDate,
              unavailable: _unavailable,
              onSelect: _pickDate,
              onMonthChanged: (m) => setState(() => _month = m),
            ),
            if (_unavailableFailed) ...[
              const SizedBox(height: 12),
              BookedDaysNotice(onRetry: _loadUnavailable),
            ],
            if (_conflicts.isNotEmpty) ...[
              const SizedBox(height: 12),
              ScheduleConflictNote(
                _conflicts,
                key: const Key('booking-conflicts'),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brSm,
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                l10n.bookRangeHint,
                style: AppTypography.body(size: 12),
              ),
            ),
            if (_selection.package != null) ...[
              // The package calendar closes any day one of its Suppliers is
              // busy (api#815).
              const SizedBox(height: 8),
              Text(
                l10n.bookPackageDaysHint,
                key: const Key('book-package-days'),
                style: AppTypography.body(size: 12),
              ),
              const SizedBox(height: 12),
              _StartTime(
                hour: _selection.startHour,
                locale: locale,
                onPick: (h) => setState(
                  () => _selection = _selection.withStartHour(h),
                ),
              ),
            ],
          ],
        ),
      _Step.guests => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: [
            Text(l10n.bookGuestsTitle, style: AppTypography.display(size: 24)),
            const SizedBox(height: 16),
            _GuestStepper(
              count: _selection.guests,
              capacity: _selection.venue.capacity,
              max: _selection.package?.spotsLeft ?? _maxGuests,
              onChanged: (n) =>
                  setState(() => _selection = _selection.copyWith(guests: n)),
            ),
            if (_selection.isOverCapacity) ...[
              const SizedBox(height: 12),
              _Notice(
                // A package's host answers; otherwise the venue (mobile#782).
                text: _selection.package?.hostId != null
                    ? l10n.bookOverCapacityHost(_selection.overCapacity)
                    : l10n.bookOverCapacity(_selection.overCapacity),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              _selection.package?.hostId != null
                  ? l10n.bookNotesTitleHost
                  : l10n.bookNotesTitle,
              style: AppTypography.display(size: 15),
            ),
            const SizedBox(height: 10),
            _NotesField(
              controller: _notes,
              hint: l10n.bookNotesHint,
              onChanged: (v) => _selection = _selection.copyWith(notes: v),
            ),
            const SizedBox(height: 24),
            _GuestListTile(count: _guestList.length, onTap: _openGuestList),
            if (_listTooLong) ...[
              const SizedBox(height: 12),
              _Notice(text: l10n.guestsOverBooked(_guestList.length)),
            ],
          ],
        ),
      _Step.who => WhoCanComeStep(
          visibility: _visibility,
          room: _room,
          listed: _guestList.length,
          onChanged: (v) => setState(() => _visibility = v),
        ),
      _Step.review => _Review(
          selection: _selection,
          conflicts: _conflicts,
          who: !_asksWho
              ? null
              : _visibility.isPublic
                  ? l10n.whoPublicValue(_visibility.openSpots)
                  : l10n.whoPrivate,
          onEditWho: () => _go(_Step.who),
          pricing: _pricing,
          loading: _priceLoading,
          error: _priceError,
          locale: locale,
          formatter: ref.watch(moneyFormatterProvider),
          onEditDate: () => _go(_Step.dates),
          onEditGuests: () => _go(_Step.guests),
          onRetry: _loadPrice,
          // Event packages take no vouchers, and a sample has no server.
          voucher: _selection.package != null || _selection.venue.isSample
              ? null
              : VoucherLine(
                  code: _selection.voucherCode,
                  notice: _voucherNotice,
                  onApply: _applyVoucher,
                  onRemove: _removeVoucher,
                ),
          // The venue's own terms, or the event package's (mobile#829).
          cancellation: _cancellation(),
          onRetryCancellation: _retryCancellation,
        ),
      _Step.pay => _Pay(
          total: _pricing?.totalAmount ?? 0,
          currency: _selection.venue.currency,
          venue: _selection.venue.title,
          when: _selection.dateLabel(locale) ?? '',
          locale: locale,
          formatter: ref.watch(moneyFormatterProvider),
          savedCards: savedCards,
          selectedCard: selectedCard,
          showSaveCard:
              ref.read(bookingRepositoryProvider).usesAndroidNativeSheet &&
                  selectedCard == null,
          saveCard: _saveCardForNextTime,
          onSaveCardChanged: (save) =>
              setState(() => _saveCardForNextTime = save),
          onSelectCard: (card) => setState(() {
            _savedCard = card;
            _useNewCard = card == null;
          }),
          onTap: _confirmAndPay,
          onBreakdown: _back,
          terms: PayTermsCheckbox(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v),
            onTerms: _openTerms,
            onCancellation: _back,
            policy: _cancellation(),
          ),
        ),
      _Step.done => const SizedBox.shrink(),
    };
  }

  /// The cancellation terms this booking follows: the venue's, or the event
  /// package's.
  AsyncValue<CancellationTerms?> _cancellation() =>
      ref.watch(_cancellationProvider);

  FutureProvider<CancellationTerms?> get _cancellationProvider {
    final package = _selection.package;
    return package == null
        ? venueCancellationProvider(_selection.venue)
        : packageCancellationProvider(package);
  }

  void _retryCancellation() {
    final package = _selection.package;
    if (package == null) {
      ref.invalidate(venueCancellationProvider(_selection.venue));
    } else {
      ref.invalidate(packageCancellationProvider(package));
    }
  }

  Widget _bottomBar(AppLocalizations l10n, String locale) {
    final date = _selection.date;
    final shortDate = _selection.dateLabel(locale);

    Widget wide(String label, VoidCallback? onTap, {bool loading = false}) =>
        _PillButton(label: label, onTap: onTap, loading: loading, wide: true);

    final body = switch (_step) {
      _Step.dates => _SummaryRow(
          title: shortDate ?? l10n.bookPickDate,
          subtitle: date == null
              ? null
              : _selection.package == null
                  ? l10n.bookDayCount(_selection.days)
                  : '${_hourLabel(_selection.startHour, locale)} · '
                      '${l10n.bookDayCount(_selection.days)}',
          button: _PillButton(
            label: l10n.bookNext,
            onTap: date == null ? null : () => _go(_Step.guests),
          ),
        ),
      _Step.guests => _SummaryRow(
          title: shortDate ?? '',
          subtitle: l10n.guestsCount(_selection.guests),
          button: _PillButton(
            label: l10n.bookNext,
            onTap: _listTooLong
                ? null
                : () => _go(_asksWho ? _Step.who : _Step.review),
          ),
        ),
      _Step.who => _SummaryRow(
          title: _visibility.isPublic ? l10n.whoPublic : l10n.whoPrivate,
          subtitle: l10n.guestsCount(_selection.guests),
          button: _PillButton(
            label: l10n.bookNext,
            onTap: _visibility.fits(_room) ? () => _go(_Step.review) : null,
          ),
        ),
      _Step.review => wide(
          _asksOwner
              ? l10n.agreementSendRequest
              : (_pricing?.needsApproval ?? _selection.isOverCapacity)
                  ? l10n.bookRequestToBook
                  // An event: the board's "Get my ticket · ₱350".
                  : widget.package != null && _pricing != null
                      ? l10n.joinGetTicket(
                          formatMoney(
                            _pricing!.totalAmount,
                            _selection.venue.currency,
                            locale: locale,
                          ),
                        )
                      : l10n.bookContinuePay,
          _pricing == null ? null : _continueFromReview,
          loading: _paying,
        ),
      _Step.pay => wide(
          l10n.bookPayAmount(
            formatMoney(
              _pricing?.totalAmount ?? 0,
              _selection.venue.currency,
              locale: locale,
            ),
          ),
          _canPay ? _confirmAndPay : null,
          loading: _paying,
        ),
      _Step.done => const SizedBox.shrink(),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: body,
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.leadingIcon,
    required this.leadingLabel,
    required this.onLeading,
    required this.filled,
    required this.steps,
    this.counter,
    this.title2,
  });

  final String title;
  final String? title2;
  final IconData leadingIcon;
  final String leadingLabel;

  /// Null while a booking or payment is going through.
  final VoidCallback? onLeading;
  final String? counter;
  final int filled;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  tooltip: leadingLabel,
                  onPressed: onLeading,
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: Icon(leadingIcon, size: 22),
                ),
                Expanded(
                  child: Text(
                    title2 ?? title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(size: 15),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: counter == null
                      ? null
                      : Text(
                          counter!.toUpperCase(),
                          textAlign: TextAlign.end,
                          style: AppTypography.label(),
                        ),
                ),
              ],
            ),
          ),
          if (filled > 0)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Row(
                children: [
                  for (var i = 0; i < steps; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: i < filled
                              ? AppColors.accent
                              : AppColors.borderStrong,
                          borderRadius: AppRadius.brPill,
                        ),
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

// ── Bottom bar pieces ──────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.button,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(),
              ),
              if (subtitle != null)
                Text(subtitle!, style: AppTypography.body(size: 13)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        button,
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.onTap,
    this.loading = false,
    this.wide = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    return SizedBox(
      width: wide ? double.infinity : 112,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.35),
          disabledForegroundColor: AppColors.onAccent.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: wide ? AppRadius.brSm : AppRadius.brPill,
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onAccent,
                ),
              )
            : Text(
                label,
                style: AppTypography.display(color: AppColors.onAccent),
              ),
      ),
    );
  }
}

// ── Guests ─────────────────────────────────────────────────────────────────

class _GuestStepper extends StatefulWidget {
  const _GuestStepper({
    required this.count,
    required this.capacity,
    required this.max,
    required this.onChanged,
  });

  final int count;
  final int? capacity;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<_GuestStepper> createState() => _GuestStepperState();
}

class _GuestStepperState extends State<_GuestStepper> {
  Timer? _repeat;

  /// The count can also be typed, so 1 to 150 is not 150 taps.
  late final _text = TextEditingController(text: '${widget.count}');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Left empty (or at 0): back to the count it still holds.
    _focus.addListener(() {
      if (!_focus.hasFocus) _show(widget.count);
    });
  }

  @override
  void didUpdateWidget(_GuestStepper old) {
    super.didUpdateWidget(old);
    // The buttons changed it: show the new count.
    if (int.tryParse(_text.text) != widget.count) _show(widget.count);
  }

  void _show(int n) {
    final s = '$n';
    if (_text.text == s) return;
    _text.value = TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }

  void _typed(String s) {
    final n = int.tryParse(s);
    if (n == null || n < 1) return; // Still typing; kept on blur.
    final clamped = n.clamp(1, widget.max);
    if (clamped != n) _show(clamped);
    if (clamped != widget.count) widget.onChanged(clamped);
  }

  void _step(int delta) {
    final next = (widget.count + delta).clamp(1, widget.max);
    if (next != widget.count) widget.onChanged(next);
  }

  /// Holding a button keeps counting, so 1 to 200 is not 200 taps.
  void _hold(int delta) {
    _repeat?.cancel();
    _repeat = Timer.periodic(
      const Duration(milliseconds: 70),
      (_) => _step(delta),
    );
  }

  void _release() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final capacity = widget.capacity;
    const underline = UnderlineInputBorder(
      borderSide: BorderSide(color: AppColors.borderStrong),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _RoundButton(
            icon: Icons.remove_rounded,
            semantic: '-',
            onTap: () => _step(-1),
            onHold: () => _hold(-1),
            onRelease: _release,
          ),
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  width: 140,
                  // Read out as "How many guests?", not a bare number field.
                  child: Semantics(
                    label: l10n.bookGuestsTitle,
                    child: TextField(
                      key: const ValueKey('guest-count'),
                      controller: _text,
                      focusNode: _focus,
                      onChanged: _typed,
                      onSubmitted: (_) => _focus.unfocus(),
                      onTapOutside: (_) => _focus.unfocus(),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(
                          '${widget.max}'.length,
                        ),
                      ],
                      style: AppTypography.display(size: 32),
                      cursorColor: AppColors.accent,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.only(bottom: 2),
                        border: underline,
                        enabledBorder: underline,
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.accent),
                        ),
                      ),
                    ),
                  ),
                ),
                if (capacity != null)
                  Text(
                    l10n.bookFitsUpTo(capacity),
                    style: AppTypography.body(size: 12),
                  ),
              ],
            ),
          ),
          _RoundButton(
            icon: Icons.add_rounded,
            semantic: '+',
            onTap: () => _step(1),
            onHold: () => _hold(1),
            onRelease: _release,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.semantic,
    required this.onTap,
    required this.onHold,
    required this.onRelease,
  });

  final IconData icon;
  final String semantic;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPressStart: (_) => onHold(),
        onLongPressEnd: (_) => onRelease(),
        onLongPressCancel: onRelease,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

/// Opens the guest list, and says how many are on it.
class _GuestListTile extends StatelessWidget {
  const _GuestListTile({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        key: const Key('booking-guest-list'),
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.person_add_alt_1_outlined, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.guestsTitle, style: AppTypography.display()),
                    Text(
                      count == 0
                          ? l10n.guestsOptional
                          : l10n.guestsAdded(count),
                      style: AppTypography.body(),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body(
                size: 13,
                color: AppColors.warning,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 4,
      maxLines: 6,
      maxLength: 500,
      // The app's field from the theme, as on the gear and service booking.
      decoration: InputDecoration(hintText: hint, counterText: ''),
    );
  }
}

// ── Review ─────────────────────────────────────────────────────────────────

class _Review extends StatelessWidget {
  const _Review({
    required this.selection,
    required this.pricing,
    required this.loading,
    required this.error,
    required this.locale,
    required this.formatter,
    required this.onEditDate,
    required this.onEditGuests,
    required this.onEditWho,
    required this.onRetry,
    required this.voucher,
    required this.cancellation,
    required this.onRetryCancellation,
    this.conflicts = const [],
    this.who,
  });

  final BookingSelection selection;
  final VenuePricing? pricing;
  final bool loading;
  final String? error;
  final String locale;
  final MoneyFormatter formatter;
  final VoidCallback onEditDate;
  final VoidCallback onEditGuests;
  final VoidCallback onEditWho;

  /// Asks for the price again after it could not be loaded.
  final VoidCallback onRetry;

  /// The voucher line, or null where none can be used.
  final Widget? voucher;

  /// What the person already has booked over these days.
  final List<ScheduleConflict> conflicts;

  /// Who can come; null while that isn't asked.
  final String? who;

  /// The cancellation terms the booking follows (mobile#502, mobile#829):
  /// null data is no policy, a full refund before the start.
  final AsyncValue<CancellationTerms?> cancellation;

  /// Reads the cancellation terms again after they could not be loaded.
  final VoidCallback onRetryCancellation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final venue = selection.venue;
    final price = pricing;
    final perEvent = selection.package?.billing == 'per_event';
    final currency = venue.currency;
    String money(num v) => formatter.format(v, currency, locale: locale);
    String charged(num v) => formatMoney(v, currency, locale: locale);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        _Card(
          child: Row(
            children: [
              PhotoBox(url: venue.imageUrl, width: 56, height: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(),
                    ),
                    if (venue.city != null)
                      Text(venue.city!, style: AppTypography.body()),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: Column(
            children: [
              _EditRow(
                label: l10n.bookDate,
                value: [
                  selection.dateLabel(locale, withYear: true) ?? '',
                  if (selection.package != null)
                    _hourLabel(selection.startHour, locale),
                ].join(' · '),
                onEdit: onEditDate,
              ),
              const SizedBox(height: 4),
              _EditRow(
                label: l10n.bookGuests,
                value: '${selection.guests}',
                onEdit: onEditGuests,
              ),
              if (who != null) ...[
                const SizedBox(height: 4),
                _EditRow(
                  label: l10n.whoLabel,
                  value: who!,
                  onEdit: onEditWho,
                ),
              ],
            ],
          ),
        ),
        if (conflicts.isNotEmpty) ...[
          const SizedBox(height: 12),
          ScheduleConflictNote(
            conflicts,
            key: const Key('booking-conflicts'),
          ),
        ],
        const SizedBox(height: 12),
        _Card(
          child: loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                )
              : price == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          error ?? l10n.bookPriceFailed,
                          style: AppTypography.body(color: AppColors.error),
                        ),
                        TextButton(
                          key: const Key('booking-price-retry'),
                          onPressed: onRetry,
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        if (price.breakdown case final parts?)
                          ..._breakdownLines(l10n, parts, price.days, money)
                        else ...[
                          _PriceLine(
                            label: selection.package != null
                                // Once for the whole event, or each day
                                // (api#858).
                                ? price.days > 1 && !perEvent
                                    ? l10n.bookRateLine(
                                        money(price.itemsTotal / price.days),
                                        l10n.bookDayCount(price.days),
                                      )
                                    : l10n.bookPackage
                                : l10n.bookRateLine(
                                    money(venue.price ?? price.itemsTotal),
                                    l10n.bookDayCount(price.days),
                                  ),
                            value: money(price.itemsTotal),
                          ),
                          const SizedBox(height: 10),
                          _PriceLine(
                            label: l10n.bookServiceFee,
                            value: perEvent
                                ? l10n.bookFeeIncluded
                                : money(price.platformFeeAmount),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (price.discountAmount > 0)
                          _PriceLine(
                            label: l10n.bookDiscount,
                            value: '-${money(price.discountAmount)}',
                            accent: true,
                          ),
                        if (voucher case final line?) line,
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            color: AppColors.borderStrong,
                            height: 1,
                          ),
                        ),
                        _PriceLine(
                          label: l10n.bookTotal,
                          value: money(price.totalAmount),
                          strong: true,
                        ),
                      ],
                    ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 14,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                switch (cancellation) {
                  AsyncData(:final value) => value == null
                      ? l10n.bookCancelPolicy
                      : cancellationTermsText(l10n, value),
                  AsyncError() => l10n.bookCancelPolicyFailed,
                  _ => l10n.bookCancelPolicyLoading,
                },
                key: const Key('booking-cancellation'),
                style: AppTypography.body(
                  size: 12,
                  color: cancellation is AsyncError ? AppColors.error : null,
                ),
              ),
            ),
          ],
        ),
        if (cancellation is AsyncError)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('booking-cancellation-retry'),
              onPressed: onRetryCancellation,
              child: Text(l10n.retry),
            ),
          ),
        if (price != null && formatter.converts(currency)) ...[
          const SizedBox(height: 8),
          Text(
            l10n.currencyChargedIn(charged(price.totalAmount)),
            style: AppTypography.body(size: 12),
          ),
        ],
        if (price?.isSample ?? false) ...[
          const SizedBox(height: 12),
          Text(
            l10n.bookSampleAmounts.toUpperCase(),
            style: AppTypography.label(),
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _EditRow extends StatelessWidget {
  const _EditRow({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onEdit,
      borderRadius: AppRadius.brSm,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: AppTypography.body())),
            const SizedBox(width: 12),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppTypography.display(size: 14),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.edit_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A package's price in parts (api#264): each item, then the Event Foxer's
/// commission and the two fees, each for every day booked.
List<Widget> _breakdownLines(
  AppLocalizations l10n,
  QuoteBreakdown parts,
  int days,
  String Function(num v) money,
) {
  String pct(num v) => NumberFormat('0.##').format(v);
  final lines = [
    for (final item in parts.items)
      _PriceLine(
        label:
            days > 1 ? '${item.name} · ${l10n.bookDayCount(days)}' : item.name,
        value: money(item.price),
      ),
    _PriceLine(
      label: parts.commissionPct == null
          ? l10n.bookCommission
          : l10n.bookCommissionPct(pct(parts.commissionPct!)),
      value: money(parts.commission),
    ),
    _PriceLine(
      label: l10n.bookFoxPassportFee,
      value: money(parts.platformFee),
    ),
    // None under the one FoxPassport service fee.
    if (parts.processingFee > 0)
      _PriceLine(
        label: parts.processingFeePct == null
            ? l10n.bookProcessingFee
            : l10n.bookProcessingFeePct(pct(parts.processingFeePct!)),
        value: money(parts.processingFee),
      ),
  ];
  return [
    for (final line in lines) ...[line, const SizedBox(height: 10)],
  ];
}

/// "6:00 PM", for a package's start hour.
String _hourLabel(int hour, String locale) =>
    DateFormat.jm(locale).format(DateTime(2000, 1, 1, hour));

/// The start-time choice for a package booking, with when it ends.
class _StartTime extends StatelessWidget {
  const _StartTime({
    required this.hour,
    required this.locale,
    required this.onPick,
  });

  final int hour;
  final String locale;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const length = BookingSelection.packageHours;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.bookStartTime, style: AppTypography.display()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final h in BookingSelection.startHours)
                FoxChip(
                  key: Key('start-hour-$h'),
                  label: _hourLabel(h, locale),
                  selected: h == hour,
                  style: FoxChipStyle.soft,
                  onTap: () => onPick(h),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.bookRunsHours(
              length,
              _hourLabel(hour, locale),
              _hourLabel((hour + length) % 24, locale),
            ),
            style: AppTypography.body(size: 12),
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.value,
    this.accent = false,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool accent;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final color = accent ? AppColors.success : AppColors.textPrimary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: accent
                ? AppTypography.body(color: AppColors.success)
                : strong
                    ? AppTypography.display()
                    : AppTypography.body(),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: AppTypography.display(size: strong ? 18 : 14, color: color),
        ),
      ],
    );
  }
}

// ── Pay ────────────────────────────────────────────────────────────────────

/// Card payment. The card tiles are a preview of the layout: card numbers are
/// never typed into our own fields, they belong to Stripe's payment sheet, so
/// every tile here opens the same payment action.
class _Pay extends StatelessWidget {
  const _Pay({
    required this.total,
    required this.currency,
    required this.venue,
    required this.when,
    required this.locale,
    required this.formatter,
    required this.savedCards,
    required this.selectedCard,
    required this.showSaveCard,
    required this.saveCard,
    required this.onSaveCardChanged,
    required this.onSelectCard,
    required this.onTap,
    required this.onBreakdown,
    required this.terms,
  });

  /// The Terms of Service checkbox, ticked before paying.
  final Widget terms;

  final MoneyFormatter formatter;
  final List<SavedCard> savedCards;
  final SavedCard? selectedCard;
  final bool showSaveCard;
  final bool saveCard;
  final ValueChanged<bool> onSaveCardChanged;
  final ValueChanged<SavedCard?> onSelectCard;

  /// Back to Review, where each line of the price is.
  final VoidCallback onBreakdown;
  final num total;
  final String currency;
  final String venue;

  /// The days booked, already formatted.
  final String when;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      children: [
        Center(
          child: Text(
            l10n.bookTotal.toUpperCase(),
            style: AppTypography.label(),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            formatMoney(total, currency, locale: locale),
            style: AppTypography.display(size: 36),
          ),
        ),
        if (formatter.converts(currency)) ...[
          const SizedBox(height: 2),
          Center(
            child: Text(
              l10n.currencyApprox(
                formatter.format(total, currency, locale: locale),
              ),
              style: AppTypography.body(size: 13),
            ),
          ),
        ],
        const SizedBox(height: 4),
        Center(
          child: Text(
            when.isEmpty ? venue : '$venue · $when',
            style: AppTypography.body(),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: onBreakdown,
            child: Text(l10n.bookSeeBreakdown),
          ),
        ),
        const SizedBox(height: 12),
        const Center(child: _SecuredByStripe()),
        const SizedBox(height: 16),
        if (savedCards
            .where((card) => !card.expiredAt(DateTime.now()))
            .isNotEmpty) ...[
          for (final card in savedCards.where(
            (card) => !card.expiredAt(DateTime.now()),
          ))
            _SavedCardOption(
              card: card,
              selected: card == selectedCard,
              onTap: () => onSelectCard(card),
            ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('booking-use-new-card'),
            onPressed: () => onSelectCard(null),
            child: Text(l10n.cardUseAnother),
          ),
        ],
        if (savedCards
                .where((card) => !card.expiredAt(DateTime.now()))
                .isEmpty ||
            selectedCard == null) ...[
          _FieldTile(
            icon: Icons.credit_card_rounded,
            text: l10n.bookContinuePay,
            onTap: onTap,
          ),
        ],
        if (showSaveCard) ...[
          const SizedBox(height: 4),
          InkWell(
            key: const Key('booking-save-card'),
            onTap: () => onSaveCardChanged(!saveCard),
            borderRadius: AppRadius.brSm,
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Checkbox(
                    value: saveCard,
                    onChanged: (value) => onSaveCardChanged(value ?? false),
                  ),
                ),
                Expanded(child: Text(l10n.cardSaveForNextTime)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.bookStripeNote,
                style: AppTypography.body(size: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        terms,
      ],
    );
  }
}

class _SavedCardOption extends StatelessWidget {
  const _SavedCardOption({
    required this.card,
    required this.selected,
    required this.onTap,
  });

  final SavedCard card;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: Key('booking-saved-card-${card.id}'),
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.brSm,
            border: Border.all(
              color: selected ? fox.primary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.credit_card_rounded, color: fox.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.cardSavedLabel(card.brandName, card.last4),
                  style: AppTypography.body(color: fox.ink),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: fox.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small "Secured by Stripe" pill above the card fields.
class _SecuredByStripe extends StatelessWidget {
  const _SecuredByStripe();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fox.line,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 12, color: fox.muted),
          const SizedBox(width: 4),
          Text(
            context.l10n.bookSecuredByStripe,
            style: AppTypography.body(size: 11, color: fox.muted),
          ),
        ],
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({required this.text, required this.onTap, this.icon});

  final String text;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brSm,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
            ],
            Text(text, style: AppTypography.body(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
