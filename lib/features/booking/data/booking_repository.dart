import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/payments/stripe_payment_gateway.dart';
import 'package:flutter_template/shared/policies/cancellation_policy_reader.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';

// Tests and the booking page reach the gateway through here.
export 'package:flutter_template/shared/payments/payments_repository.dart'
    show
        PaymentCancelled,
        PaymentGateway,
        PaymentsUnavailable,
        StubPaymentGateway;

/// The booking was refused because its price is no longer the one shown
/// (api#850). Nothing was booked: load the price again and show it.
bool isPriceChanged(Object error) =>
    error is ServerException &&
    error.statusCode == 409 &&
    switch (error.body) {
      {'code': 'PRICE_CHANGED'} => true,
      _ => false,
    };

/// The API answered that these choices can't be priced as they are, rather
/// than failing to answer.
bool isRefused(Object error) =>
    error is ServerException && error.statusCode == 400;

/// Venue booking: availability, price, the booking itself and its payment.
class BookingRepository {
  BookingRepository(this._api, this._gateway);

  final ApiService _api;
  final PaymentGateway _gateway;

  bool get usesAndroidNativeSheet =>
      defaultTargetPlatform == TargetPlatform.android &&
      _gateway is StripePaymentGateway;

  /// The venue's cancellation terms (mobile#502), to show before paying.
  /// Null for a sample venue, or one with no policy to read.
  Future<CancellationTerms?> cancellationTerms(CatalogItem venue) async {
    if (venue.isSample) return null;
    final body = await _api.get(ApiEndpoints.venueById(venue.id));
    // `{ venue: {...} }`, or the venue itself.
    final data = body is Map ? (body['venue'] ?? body['data'] ?? body) : null;
    return data is Map ? readListingCancellation(_api, data) : null;
  }

  /// The terms a booking of [package] follows (mobile#829): the policy the
  /// package names, else its first venue's or service's. Null: no policy, a
  /// full refund before the start.
  Future<CancellationTerms?> packageCancellationTerms(EventPackage package) {
    if (package.isSample) return Future.value();
    return readCancellationPolicy(_api, package.cancellationPolicyId);
  }

  /// Days that cannot be booked, from [from] for a year.
  Future<Set<DateTime>> unavailableDates(
    CatalogItem venue, {
    required DateTime from,
    String? templateId,
  }) async {
    if (venue.isSample) return _sampleUnavailable(from);
    if (templateId != null) {
      // An event's calendar is the days it is already booked.
      final body = await _api.get(
        ApiEndpoints.bookingsAvailability,
        query: {'templateId': templateId},
      );
      final data = body is Map ? (body['data'] ?? body) : null;
      final booked = data is Map ? data['bookedDates'] : null;
      if (booked is! List) return {};
      return {
        for (final d in booked)
          if (DateTime.tryParse('$d')?.toLocal() case final parsed?)
            DateTime(parsed.year, parsed.month, parsed.day),
      };
    }
    final body = await _api.get(
      ApiEndpoints.venueUnavailableDates(venue.id),
      query: {
        'start': from.toUtc().toIso8601String(),
        'end': from.add(const Duration(days: 366)).toUtc().toIso8601String(),
      },
    );
    final dates = body is Map ? body['dates'] : null;
    if (dates is! List) return {};
    return {
      for (final d in dates)
        if (DateTime.tryParse('$d') case final parsed?)
          DateTime(parsed.year, parsed.month, parsed.day),
    };
  }

  /// Sample venues show the same pattern as the mockup: a few booked days.
  static Set<DateTime> _sampleUnavailable(DateTime from) {
    const days = {6, 7, 13, 24, 25};
    final out = <DateTime>{};
    for (var i = 0; i < 366; i++) {
      final d = DateTime(from.year, from.month, from.day + i);
      if (days.contains(d.day)) out.add(d);
    }
    return out;
  }

  /// What the person already has booked over [s]'s days; empty for a sample,
  /// with no day picked, or when the check fails (it is only a heads-up).
  Future<List<ScheduleConflict>> conflicts(BookingSelection s) async {
    final start = s.startAt;
    final end = s.endAt;
    if (s.venue.isSample || start == null || end == null) return const [];
    try {
      final body = await _api.get(
        ApiEndpoints.bookingScheduleConflicts,
        query: {
          'startDate': start.toUtc().toIso8601String(),
          'endDate': end.toUtc().toIso8601String(),
        },
      );
      final data = body is Map ? body['data'] : body;
      return [
        for (final c in data is List ? data : const [])
          if (c is Map<String, dynamic>) ScheduleConflict.fromJson(c),
      ];
    } on Object {
      return const [];
    }
  }

  Future<VenuePricing> price(BookingSelection s) async {
    final package = s.package;
    if (package != null) return _packagePrice(s, package);
    final venue = s.venue;
    if (venue.isSample) {
      return VenuePricing.estimate(
        rate: venue.price ?? 0,
        guests: s.guests,
        capacity: venue.capacity,
        days: s.days,
      );
    }
    final body = await _api.get(
      ApiEndpoints.venuePricePreview,
      query: {
        'venueId': venue.id,
        'startDate': s.startAt!.toUtc().toIso8601String(),
        'endDate': s.endAt!.toUtc().toIso8601String(),
        'guestCount': s.guests,
        if (s.voucherCode.isNotEmpty) 'voucherCode': s.voucherCode,
      },
    );
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw StateError('No price in the response');
    return VenuePricing.fromJson(data.cast<String, dynamic>(), days: s.days);
  }

  /// A package's price from the API (api#850). An API from before that answers
  /// 404, and a sample has none: then it is worked out here, a day's price for
  /// each day booked, and the server still computes the real total.
  Future<VenuePricing> _packagePrice(
    BookingSelection s,
    EventPackage package,
  ) async {
    final quote = package.quote(s.excluded);
    final days = s.days;
    final breakdown = quote.breakdown?.times(days);
    if (!package.isSample) {
      final (:start, :end) = _packageTimes(s);
      try {
        final body = await _api.get(
          ApiEndpoints.packagePricePreview,
          query: {
            'templateId': package.id,
            'startAt': start.toUtc().toIso8601String(),
            'endAt': end.toUtc().toIso8601String(),
            'excludedAssetIds':
                package.excludedOf(PackageItemKind.gear, s.excluded).join(','),
            'excludedServiceIds': package
                .excludedOf(PackageItemKind.service, s.excluded)
                .join(','),
          },
        );
        final data = body is Map ? body['data'] : null;
        if (data is! Map) throw StateError('No price in the response');
        return VenuePricing.package(
          data.cast<String, dynamic>(),
          days: days,
          breakdown: breakdown,
        );
      } on ServerException catch (e) {
        if (e.statusCode != 404) rethrow;
      }
    }
    // Once for the whole event, or for each day (api#858).
    final times = package.billing == 'per_event' ? 1 : days;
    return VenuePricing(
      itemsTotal: quote.package * times,
      platformFeeAmount: quote.fee * times,
      totalAmount: quote.total * times,
      days: days,
      isSample: package.isSample,
      breakdown: breakdown,
    );
  }

  /// From the picked hour on the first day to six hours after that hour on
  /// the last (the web always starts at 18:00).
  static ({DateTime start, DateTime end}) _packageTimes(BookingSelection s) {
    final day = s.date!;
    final last = s.lastDate!;
    return (
      start: DateTime(day.year, day.month, day.day, s.startHour),
      end: DateTime(last.year, last.month, last.day, s.startHour)
          .add(const Duration(hours: BookingSelection.packageHours)),
    );
  }

  /// Creates the booking. When [VenuePricing.needsApproval] it is a request and
  /// nothing is charged; otherwise [pay] follows.
  Future<BookingReceipt> create(BookingSelection s, VenuePricing p) async {
    final package = s.package;
    if (package != null && !package.isSample) return _createFromTemplate(s, p);
    final venue = s.venue;
    if (venue.isSample) {
      return BookingReceipt(
        id: 'sample-booking',
        reference: '#0000SAMPLE',
        totalAmount: p.totalAmount,
        currency: venue.currency,
        needsApproval: p.needsApproval,
        isSample: true,
      );
    }
    final notes = s.notes.trim();
    final body = await _api.post(ApiEndpoints.bookingDraft, {
      'venueId': venue.id,
      'startDate': s.startAt!.toUtc().toIso8601String(),
      'endDate': s.endAt!.toUtc().toIso8601String(),
      'guestCount': s.guests,
      if (notes.isNotEmpty) 'specialRequests': notes,
      if (s.voucherCode.isNotEmpty) 'voucherCode': s.voucherCode,
      if (p.isQuote) 'quotedTotal': p.totalAmount,
    });
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw StateError('No booking in the response');
    final id = '${data['id']}';
    final held = data['status'] == 'pending_provider_confirmation';
    return BookingReceipt(
      id: id,
      reference: '${data['ticketCode'] ?? id}',
      totalAmount: p.totalAmount,
      currency: venue.currency,
      needsApproval: p.needsApproval || held,
    );
  }

  /// Books an event package, as the web does: the date, the guests and the
  /// optional items left out. The total is the server's, not the preview.
  Future<BookingReceipt> _createFromTemplate(
    BookingSelection s,
    VenuePricing p,
  ) async {
    final package = s.package!;
    final (:start, :end) = _packageTimes(s);
    final body = await _api.post(ApiEndpoints.bookingFromTemplate, {
      'templateId': package.id,
      'guestCount': s.guests,
      'startAt': start.toUtc().toIso8601String(),
      'endAt': end.toUtc().toIso8601String(),
      'excludedAssetIds': package.excludedOf(PackageItemKind.gear, s.excluded),
      'excludedServiceIds':
          package.excludedOf(PackageItemKind.service, s.excluded),
      if (p.isQuote) 'quotedTotal': p.totalAmount,
    });
    final data = body is Map ? body['data'] : null;
    final booking = data is Map ? data['booking'] : null;
    if (booking is! Map || booking['id'] == null) {
      throw StateError('No booking in the response');
    }
    final id = '${booking['id']}';
    // Suppliers asked first must confirm before it can be paid.
    final awaiting = data is Map && data['awaitingConfirmation'] is num
        ? (data['awaitingConfirmation'] as num).toInt()
        : 0;

    // Charge what the server worked out, not the on-screen preview.
    var total = p.totalAmount;
    var reference = '${booking['ticketCode'] ?? id}';
    var suppliers = const <SupplierReply>[];
    try {
      final detail = await _api.get(ApiEndpoints.bookingById(id));
      final row = detail is Map ? (detail['data'] ?? detail) : null;
      if (row is Map) {
        final amount = row['totalAmount'];
        if (amount is num) total = amount;
        if (amount is String && num.tryParse(amount) != null) {
          total = num.parse(amount);
        }
        if (row['ticketCode'] != null) reference = '${row['ticketCode']}';
        suppliers = SupplierReply.listFrom(row);
      }
    } on Object {
      // Keep the preview; payment re-checks the amount server-side.
    }
    return BookingReceipt(
      id: id,
      reference: reference,
      totalAmount: total,
      currency: package.currency,
      needsApproval: false,
      awaitingSuppliers: awaiting,
      suppliers: suppliers,
    );
  }

  /// Takes payment for a created booking, then confirms it with the API.
  Future<void> pay(BookingReceipt booking) => _pay(booking);

  /// Takes payment with a card already saved to the signed-in Stripe customer.
  Future<void> payWithSavedCard(BookingReceipt booking, SavedCard savedCard) =>
      _pay(booking, savedCard: savedCard);

  /// Takes a new Android card, with optional consent to save it for next time.
  Future<void> payWithNewCard(
    BookingReceipt booking, {
    bool saveCard = false,
  }) =>
      _pay(booking, saveCard: saveCard);

  Future<void> _pay(
    BookingReceipt booking, {
    SavedCard? savedCard,
    bool saveCard = false,
  }) async {
    String? secret;
    String? intentId;
    if (!booking.isSample) {
      final body = await _api.post(ApiEndpoints.createPaymentIntent, {
        'amount': booking.totalAmount,
        'currency': booking.currency,
        'bookingId': booking.id,
        'saveCard': saveCard,
      });
      final data = body is Map ? body['data'] : null;
      if (data is Map) {
        secret = data['clientSecret']?.toString();
        intentId = data['paymentIntentId']?.toString();
      }
    }
    final String paid;
    final gateway = _gateway;
    if (savedCard != null && gateway is StripePaymentGateway) {
      paid = await gateway.payWithCardField(
        clientSecret: secret,
        card: UseSavedCard(savedCard),
      );
    } else if (defaultTargetPlatform == TargetPlatform.android &&
        gateway is StripePaymentGateway) {
      paid = await gateway.payWithNativeSheet(
        clientSecret: secret,
        amount: booking.totalAmount,
        currency: booking.currency,
      );
    } else {
      paid = await _gateway.pay(
        clientSecret: secret,
        amount: booking.totalAmount,
        currency: booking.currency,
      );
    }
    if (booking.isSample) return;
    await _api.post(ApiEndpoints.bookingConfirm(booking.id), {
      'amount': booking.totalAmount,
      'method': 'stripe',
      'transactionId': intentId ?? paid,
    });
  }
}

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(
    ref.watch(apiServiceProvider),
    ref.watch(paymentGatewayProvider),
  ),
);

/// A venue's cancellation terms for the booking review (mobile#502). Null
/// when it has none (a full refund before the start). A failure stays an
/// error, so the review says so and offers Try again (mobile#829).
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final venueCancellationProvider =
    FutureProvider.autoDispose.family<CancellationTerms?, CatalogItem>(
  (ref, venue) => ref.read(bookingRepositoryProvider).cancellationTerms(venue),
  // Try again is on the screen; no retry behind it.
  retry: (_, __) => null,
);

/// The cancellation terms of an event package booking (mobile#829), read
/// the same way as [venueCancellationProvider].
// ignore: specify_nonobvious_property_types
final packageCancellationProvider =
    FutureProvider.autoDispose.family<CancellationTerms?, EventPackage>(
  (ref, package) =>
      ref.read(bookingRepositoryProvider).packageCancellationTerms(package),
  // Try again is on the screen; no retry behind it.
  retry: (_, __) => null,
);
