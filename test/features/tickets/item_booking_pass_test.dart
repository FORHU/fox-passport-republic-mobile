import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

ItemBookingRecord _gear({String status = 'confirmed'}) => ItemBookingRecord(
      id: 'a1',
      kind: 'asset',
      title: 'PA system',
      start: DateTime(2030, 3, 5),
      end: DateTime(2030, 3, 6),
      status: status,
      total: 3000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: 'supplier',
      citizenName: 'Mara',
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
