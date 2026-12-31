import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/features/tickets/presentation/pages/item_booking_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Bookings extends Mock implements ItemBookingsRepository {}

class _Changes extends Mock implements EditRequestsRepository {}

class _Gateway implements PaymentGateway {
  final paid = <String?>[];

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    paid.add(clientSecret);
    return 'pi_1';
  }
}

ItemBookingRecord _gear({
  String status = 'confirmed',
  ItemCancellationTerms? cancellationTerms,
  ItemBookingRefund? refund,
  DateTime? start,
  DateTime? end,
}) =>
    ItemBookingRecord(
      id: 'a1',
      kind: 'asset',
      title: 'PA system',
      start: start ?? DateTime(2030, 3, 5),
      end: end ?? DateTime(2030, 3, 6),
      status: status,
      total: 3000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: 'supplier',
      citizenName: 'Mara',
      cancellationTerms: cancellationTerms ??
          const ItemCancellationTerms(
            name: null,
            rules: [],
            hasSnapshot: false,
          ),
      refund: refund,
    );

void main() {
  late _Bookings bookings;
  late _Changes changes;
  late _Gateway gateway;

  setUp(() {
    bookings = _Bookings();
    changes = _Changes();
    gateway = _Gateway();
    when(() => bookings.byId('asset', 'a1')).thenAnswer((_) async => _gear());
    when(() => changes.latest('a1', kind: 'asset'))
        .thenAnswer((_) async => null);
  });

  Future<void> open(WidgetTester tester, String me) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          currentUserIdProvider.overrideWithValue(me),
          itemBookingsRepositoryProvider.overrideWithValue(bookings),
          editRequestsRepositoryProvider.overrideWithValue(changes),
          paymentGatewayProvider.overrideWithValue(gateway),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingDetailPage(kind: 'asset', bookingId: 'a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a booking that is over offers no Cancel, only Report a problem '
    '(api#894)',
    (tester) async {
      when(() => bookings.byId('asset', 'a1')).thenAnswer(
        (_) async => _gear(
          start: DateTime.now().subtract(const Duration(days: 3)),
          end: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      await open(tester, 'citizen');

      expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
      expect(find.byKey(const Key('item-pass-report')), findsOneWidget);
      // The supplier's own cancel is a separate rule and stays.
      await open(tester, 'supplier');
      expect(
        find.byKey(const Key('item-pass-supplier-cancel')),
        findsOneWidget,
      );
    },
  );

  test('canCitizenCancel follows the API: open and not over (api#894)', () {
    final now = DateTime(2030, 3, 6, 12);
    expect(_gear(end: DateTime(2030, 3, 7)).canCitizenCancel(now: now), true);
    expect(
      _gear(end: DateTime(2030, 3, 6, 12)).canCitizenCancel(now: now),
      false,
    );
    expect(_gear(end: DateTime(2030, 3, 5)).canCitizenCancel(now: now), false);
    expect(
      _gear(status: 'completed', end: DateTime(2030, 3, 7))
          .canCitizenCancel(now: now),
      false,
    );
  });

  testWidgets('the citizen says the gear arrived, or reports a problem',
      (tester) async {
    when(() => bookings.confirmArrival('asset', 'a1')).thenAnswer((_) async {});
    when(() => bookings.reportProblem('asset', 'a1', any()))
        .thenAnswer((_) async {});
    await open(tester, 'citizen');

    expect(find.text('PA system'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-supplier-cancel')), findsNothing);

    await tester.tap(find.byKey(const Key('item-pass-arrived')));
    await tester.pumpAndSettle();
    verify(() => bookings.confirmArrival('asset', 'a1')).called(1);

    await tester.tap(find.byKey(const Key('item-pass-report')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reason-field')), 'Never came');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reason-send')));
    await tester.pumpAndSettle();
    verify(() => bookings.reportProblem('asset', 'a1', 'Never came')).called(1);
  });

  // The API takes "it arrived" once; after that the booking is active.
  testWidgets('an arrived booking no longer offers "it arrived"', (
    tester,
  ) async {
    when(() => bookings.byId('asset', 'a1'))
        .thenAnswer((_) async => _gear(status: 'active'));
    await open(tester, 'citizen');

    expect(find.byKey(const Key('item-pass-arrived')), findsNothing);
    expect(find.byKey(const Key('item-pass-report')), findsOneWidget);
  });

  testWidgets(
    'citizen cancellation displays the successful refund result',
    (
      tester,
    ) async {
      var cancelled = false;
      when(
        () => bookings.byId('asset', 'a1'),
      ).thenAnswer(
        (_) async => _gear(status: cancelled ? 'cancelled' : 'confirmed'),
      );
      when(() => bookings.cancel('asset', 'a1')).thenAnswer((_) async {
        cancelled = true;
        return const ItemBookingCancellationResult(
          bookingStatus: 'cancelled',
          refundStatus: 'succeeded',
          refundAmount: 1500,
        );
      });
      await open(tester, 'citizen');

      expect(find.text('PA system'), findsOneWidget);
      expect(find.byKey(const Key('item-pass-supplier-cancel')), findsNothing);
      expect(find.byKey(const Key('item-pass-citizen-cancel')), findsOneWidget);

      await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('no policy is listed now'),
        findsOneWidget,
      );
      expect(
        find.text('Cancellation terms'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('item-pass-citizen-cancel-confirm')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Booking cancelled. A refund of ₱1,500 was issued.'),
        findsOneWidget,
      );
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
    },
  );

  testWidgets('citizen sees saved cancellation terms and pending refund', (
    tester,
  ) async {
    var cancelled = false;
    const terms = ItemCancellationTerms(
      name: 'Standard',
      rules: [
        ItemCancellationRule(hoursBeforeEvent: 48, refundPercent: 100),
        ItemCancellationRule(hoursBeforeEvent: 24, refundPercent: 50),
      ],
      hasSnapshot: true,
    );
    when(
      () => bookings.byId('asset', 'a1'),
    ).thenAnswer(
      (_) async => _gear(
        status: cancelled ? 'cancelled' : 'confirmed',
        cancellationTerms: terms,
      ),
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async {
        cancelled = true;
        return const ItemBookingCancellationResult(
          bookingStatus: 'cancelled',
          refundStatus: 'pending',
        );
      },
    );
    await open(tester, 'citizen');

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    expect(
      find.text('Standard'),
      findsOneWidget,
    );
    expect(find.textContaining('48 or more hours'), findsOneWidget);
    expect(find.textContaining('24 or more hours'), findsOneWidget);
    expect(find.textContaining('API'), findsNothing);
    expect(find.textContaining('server'), findsNothing);
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pumpAndSettle();

    verify(() => bookings.cancel('asset', 'a1')).called(1);
    expect(
      find.text('Booking cancelled. Your refund is still being processed.'),
      findsOneWidget,
    );
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
    expect(find.byKey(const Key('item-pass-supplier-cancel')), findsNothing);
  });

  testWidgets('failed refunds leave the booking cancelled and report failure', (
    tester,
  ) async {
    var cancelled = false;
    when(
      () => bookings.byId('asset', 'a1'),
    ).thenAnswer(
      (_) async => _gear(status: cancelled ? 'cancelled' : 'confirmed'),
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async {
        cancelled = true;
        return const ItemBookingCancellationResult(
          bookingStatus: 'cancelled',
          refundStatus: 'failed',
        );
      },
    );
    await open(tester, 'citizen');
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        "Booking cancelled, but the refund didn't go through. "
        'Our team will follow it up.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
  });

  testWidgets('an explicit no-policy snapshot is distinct from a legacy row', (
    tester,
  ) async {
    when(() => bookings.byId('asset', 'a1')).thenAnswer(
      (_) async => _gear(
        cancellationTerms: const ItemCancellationTerms(
          name: null,
          rules: [],
          hasSnapshot: true,
        ),
      ),
    );
    await open(tester, 'citizen');

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No cancellation policy was set when you booked'),
      findsOneWidget,
    );
    expect(
      find.textContaining('predates saved cancellation terms'),
      findsNothing,
    );
    await tester.tap(find.text('Keep booking'));
    await tester.pumpAndSettle();
  });

  testWidgets('a missing refund result is worded neutrally', (tester) async {
    var cancelled = false;
    when(
      () => bookings.byId('asset', 'a1'),
    ).thenAnswer(
      (_) async => _gear(status: cancelled ? 'cancelled' : 'confirmed'),
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer((_) async {
      cancelled = true;
      return const ItemBookingCancellationResult(bookingStatus: 'cancelled');
    });
    await open(tester, 'citizen');

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Booking cancelled. If a refund applies, it will show on this booking.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
  });

  testWidgets('refund success cannot imply cancellation success',
      (tester) async {
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async => const ItemBookingCancellationResult(
        bookingStatus: 'confirmed',
        refundStatus: 'succeeded',
        refundAmount: 1500,
      ),
    );
    await open(tester, 'citizen');

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The booking could not be confirmed as cancelled.'),
      findsOneWidget,
    );
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.textContaining('refund of'), findsNothing);
  });

  testWidgets('prevents duplicate cancellation submissions', (tester) async {
    final response = Completer<ItemBookingCancellationResult>();
    when(
      () => bookings.cancel('asset', 'a1'),
    ).thenAnswer((_) => response.future);
    await open(tester, 'citizen');

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pump();

    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('item-pass-citizen-cancel')),
          )
          .onPressed,
      isNull,
    );
    verify(() => bookings.cancel('asset', 'a1')).called(1);

    response.complete(
      const ItemBookingCancellationResult(
        bookingStatus: 'cancelled',
        refundStatus: 'pending',
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('refreshes booking lists when cancellation finishes after exit', (
    tester,
  ) async {
    var cancelled = false;
    final response = Completer<ItemBookingCancellationResult>();
    when(
      () => bookings.byId('asset', 'a1'),
    ).thenAnswer(
      (_) async => _gear(status: cancelled ? 'cancelled' : 'confirmed'),
    );
    when(() => bookings.mine('citizen')).thenAnswer((_) async => const []);
    when(
      () => bookings.cancel('asset', 'a1'),
    ).thenAnswer((_) => response.future);
    await open(tester, 'citizen');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ItemBookingDetailPage)),
      listen: false,
    );
    final subscription = container.listen(myItemBookingsProvider, (_, __) {});
    await container.read(myItemBookingsProvider.future);

    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pump();

    final context = tester.element(find.byType(ItemBookingDetailPage));
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Another page')),
      ),
    );
    await tester.pumpAndSettle();
    cancelled = true;
    response.complete(
      const ItemBookingCancellationResult(
        bookingStatus: 'cancelled',
        refundStatus: 'failed',
      ),
    );
    await tester.pumpAndSettle();

    verify(() => bookings.mine('citizen')).called(2);
    subscription.close();
  });

  testWidgets('rejected cancellation reports the API error and keeps booking', (
    tester,
  ) async {
    when(() => bookings.cancel('asset', 'a1')).thenThrow(
      const ServerException('Booking cannot be cancelled at this stage'),
    );
    await open(tester, 'citizen');
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pumpAndSettle();

    expect(
      find.text('Booking cannot be cancelled at this stage'),
      findsOneWidget,
    );
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-status')), findsOneWidget);
    verify(() => bookings.cancel('asset', 'a1')).called(1);
  });

  Future<void> confirmCancel(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-pass-citizen-cancel-confirm')));
    await tester.pump();
  }

  testWidgets('nothing is offered again while the cancelled booking reloads', (
    tester,
  ) async {
    final reload = Completer<ItemBookingRecord>();
    var reads = 0;
    when(() => bookings.byId('asset', 'a1')).thenAnswer(
      (_) => reads++ == 0 ? Future.value(_gear()) : reload.future,
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async => const ItemBookingCancellationResult(
        bookingStatus: 'cancelled',
        refundStatus: 'pending',
      ),
    );
    await open(tester, 'citizen');
    await confirmCancel(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(reload.isCompleted, isFalse);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
    expect(find.byKey(const Key('item-pass-arrived')), findsNothing);
    expect(find.byKey(const Key('item-pass-report')), findsNothing);

    reload.complete(_gear(status: 'cancelled'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
  });

  testWidgets('a failed refund is told even when the page has closed', (
    tester,
  ) async {
    final response = Completer<ItemBookingCancellationResult>();
    when(
      () => bookings.cancel('asset', 'a1'),
    ).thenAnswer((_) => response.future);
    await open(tester, 'citizen');
    await confirmCancel(tester);

    tester.state<NavigatorState>(find.byType(Navigator).first)
      ..popUntil((route) => route.isFirst)
      ..pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Another page')),
        ),
      ).ignore();
    await tester.pumpAndSettle();
    expect(find.byType(ItemBookingDetailPage), findsNothing);

    response.complete(
      const ItemBookingCancellationResult(
        bookingStatus: 'cancelled',
        refundStatus: 'failed',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining("the refund didn't go through"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  for (final (status, amount, note) in const [
    (
      'failed',
      1500,
      "Your refund of ₱1,500 didn't go through. Our team will follow it up.",
    ),
    ('pending', 1500, 'Your refund of ₱1,500 is being processed.'),
    ('succeeded', 1500, 'Refunded: ₱1,500.'),
    ('succeeded', 0, 'No refund applied under the cancellation policy.'),
  ]) {
    testWidgets('a cancelled booking keeps showing its refund: $status $amount',
        (tester) async {
      when(() => bookings.byId('asset', 'a1')).thenAnswer(
        (_) async => _gear(
          status: 'cancelled',
          refund: ItemBookingRefund(status: status, amount: amount),
        ),
      );
      await open(tester, 'citizen');
      expect(find.text(note), findsOneWidget);
      expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
    });
  }

  testWidgets("the Supplier is not shown the citizen's refund", (tester) async {
    when(() => bookings.byId('asset', 'a1')).thenAnswer(
      (_) async => _gear(
        status: 'cancelled',
        refund: const ItemBookingRefund(status: 'failed', amount: 1500),
      ),
    );
    await open(tester, 'supplier');
    expect(find.byKey(const Key('item-pass-refund')), findsNothing);
  });

  testWidgets('a lost answer is settled by reading the booking again', (
    tester,
  ) async {
    var sent = false;
    when(() => bookings.byId('asset', 'a1')).thenAnswer(
      (_) async => sent
          ? _gear(
              status: 'cancelled',
              refund: const ItemBookingRefund(
                status: 'succeeded',
                amount: 1500,
              ),
            )
          : _gear(),
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer((_) async {
      sent = true;
      throw const NetworkException();
    });
    await open(tester, 'citizen');
    await confirmCancel(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Booking cancelled. A refund of ₱1,500 was issued.'),
      findsOneWidget,
    );
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsNothing);
    verify(() => bookings.cancel('asset', 'a1')).called(1);
    await tester.pumpAndSettle();
  });

  testWidgets('a lost answer on a booking still open does not claim success', (
    tester,
  ) async {
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async => throw const NetworkException(),
    );
    await open(tester, 'citizen');
    await confirmCancel(tester);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The booking could not be confirmed as cancelled.'),
      findsOneWidget,
    );
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-citizen-cancel')), findsOneWidget);
  });

  testWidgets('a reload that hangs does not keep the citizen waiting', (
    tester,
  ) async {
    var reads = 0;
    when(() => bookings.byId('asset', 'a1')).thenAnswer(
      (_) => reads++ == 0
          ? Future.value(_gear())
          : Completer<ItemBookingRecord>().future,
    );
    when(() => bookings.cancel('asset', 'a1')).thenAnswer(
      (_) async => throw const NetworkException(),
    );
    await open(tester, 'citizen');
    await confirmCancel(tester);
    await tester.pump(const Duration(seconds: 11));
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.textContaining('The booking could not be confirmed as cancelled.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('the Supplier cancels with a reason, which refunds in full',
      (tester) async {
    when(() => bookings.cancelBySupplier('asset', 'a1', any()))
        .thenAnswer((_) async {});
    await open(tester, 'supplier');

    expect(find.text('Booked by Mara'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-arrived')), findsNothing);
    expect(find.byKey(const Key('item-pass-report')), findsNothing);

    await tester.tap(find.byKey(const Key('item-pass-supplier-cancel')));
    await tester.pumpAndSettle();
    expect(
      find.text('The citizen gets all their money back. Tell them why.'),
      findsOneWidget,
    );
    final send = find.byKey(const Key('reason-send'));
    expect(tester.widget<FilledButton>(send).onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('reason-field')),
      'Speaker broke',
    );
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();
    verify(() => bookings.cancelBySupplier('asset', 'a1', 'Speaker broke'))
        .called(1);
  });

  testWidgets('the Supplier answers a pending change request', (tester) async {
    when(() => changes.latest('a1', kind: 'asset')).thenAnswer(
      (_) async => const EditRequest(
        id: 'r1',
        status: 'pending',
        currentTotal: 3000,
        proposedTotal: 4500,
        canApprove: true,
      ),
    );
    when(() => changes.approve('r1')).thenAnswer((_) async {});
    await open(tester, 'supplier');

    expect(find.byKey(const Key('item-pass-change')), findsOneWidget);
    await tester.tap(find.byKey(const Key('item-change-approve')));
    await tester.pumpAndSettle();
    verify(() => changes.approve('r1')).called(1);
  });

  testWidgets('the citizen pays the difference on an approved change',
      (tester) async {
    when(() => changes.latest('a1', kind: 'asset')).thenAnswer(
      (_) async => const EditRequest(
        id: 'r1',
        status: 'approved',
        currentTotal: 3000,
        proposedTotal: 4500,
        deltaClientSecret: 'pi_9_secret_z',
      ),
    );
    when(() => changes.confirmDeltaPayment('r1')).thenAnswer((_) async {});
    await open(tester, 'citizen');

    expect(find.byKey(const Key('item-change-approve')), findsNothing);
    await tester.tap(find.byKey(const Key('item-change-pay')));
    await tester.pumpAndSettle();
    expect(gateway.paid, ['pi_9_secret_z']);
    verify(() => changes.confirmDeltaPayment('r1')).called(1);
  });

  test('a gear or service notification opens that booking', () {
    expect(
      notificationRoute('/booking/fulfillment/asset/a1'),
      '/bookings/item/asset/a1',
    );
    expect(
      notificationRoute('/booking/fulfillment/service/s1'),
      '/bookings/item/service/s1',
    );
    expect(notificationRoute('/booking/b1'), '/tickets');
  });
}
