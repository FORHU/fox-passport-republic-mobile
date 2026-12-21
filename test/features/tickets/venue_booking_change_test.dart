import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/pages/venue_booking_change_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Changes extends Mock implements EditRequestsRepository {}

EditRequest _change({
  String status = 'pending',
  bool canApprove = true,
  String? appliedAt,
  Map<String, Object?> asked = const {'proposedGuestCount': 80},
}) =>
    EditRequest.fromJson({
      'id': 'r1',
      'status': status,
      'currentTotalAmount': '1000',
      'proposedTotalAmount': '1525',
      ...asked,
      'reason': 'More people',
      'canApprove': canApprove,
      'appliedAt': appliedAt,
      'priceQuote': {
        'currency': 'PHP',
        'added': {'itemsAmount': 500, 'platformFeeAmount': 25},
        'removed': {'totalAmount': 0, 'refundPercent': 100},
        'priceDelta': 525,
        'newTotal': 1525,
        'lines': <Object>[],
      },
    });

void main() {
  late _Changes changes;

  setUp(() {
    changes = _Changes();
    when(() => changes.latest('b1')).thenAnswer((_) async => _change());
    when(() => changes.booking('b1')).thenAnswer(
      (_) async => ChangedBooking.fromJson({
        'startAt': '2027-03-01T10:00:00',
        'endAt': '2027-03-02T10:00:00',
        'guestCount': 50,
        'event': {'name': 'Garden party'},
        'user': {'name': 'Ana Cruz'},
      }),
    );
  });

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          currentUserIdProvider.overrideWithValue('owner'),
          editRequestsRepositoryProvider.overrideWithValue(changes),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VenueBookingChangePage(bookingId: 'b1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final approve = find.byKey(const Key('item-change-approve'));
  final decline = find.byKey(const Key('item-change-decline'));

  testWidgets('shows what is booked, what changes and its price',
      (tester) async {
    await open(tester);

    expect(find.text('Garden party'), findsOneWidget);
    expect(find.text('Booked by Ana Cruz'), findsOneWidget);
    expect(find.textContaining('50 guests'), findsOneWidget);
    expect(find.text('New number of guests: 80'), findsOneWidget);
    expect(find.text('Waiting for your answer'), findsOneWidget);
    expect(find.textContaining('1,525'), findsOneWidget);
    expect(find.text('“More people”'), findsOneWidget);
  });

  for (final (asked, shown) in [
    // Midnight ends the day before it.
    ({'proposedEndDate': '2027-03-05T00:00:00'}, 'New last day: Mar 4, 2027'),
    (
      {
        'proposedStartDate': '2027-03-03T00:00:00',
        'proposedEndDate': '2027-03-05T00:00:00',
      },
      'New dates: Mar 3, 2027 – Mar 4, 2027',
    ),
    (
      {
        'proposedStartDate': '2027-03-03T10:00:00',
        'proposedEndDate': '2027-03-03T14:00:00',
      },
      'New date: Mar 3, 2027',
    ),
    ({'proposedQuantity': 3}, 'New quantity: 3'),
  ]) {
    testWidgets('says what is asked: $shown', (tester) async {
      when(() => changes.latest('b1'))
          .thenAnswer((_) async => _change(asked: asked));
      await open(tester);
      expect(find.text(shown), findsOneWidget);
    });
  }

  testWidgets('approving twice sends one answer, then shows how it stands',
      (tester) async {
    final sent = Completer<void>();
    when(() => changes.approve('r1')).thenAnswer((_) => sent.future);
    await open(tester);

    await tester.tap(approve);
    await tester.pump();
    await tester.tap(approve, warnIfMissed: false);
    when(() => changes.latest('b1')).thenAnswer(
      (_) async => _change(status: 'approved', canApprove: false),
    );
    sent.complete();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    verify(() => changes.approve('r1')).called(1);
    expect(
      find.text(
        'Approved. The booking changes once the citizen pays the difference.',
      ),
      findsOneWidget,
    );
    expect(approve, findsNothing);
  });

  testWidgets('declines with a reason, and closing the dialog sends nothing',
      (tester) async {
    when(() => changes.decline('r1', any())).thenAnswer((_) async {});
    await open(tester);

    await tester.tap(decline);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    verifyNever(() => changes.decline(any(), any()));

    await tester.tap(decline);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reason-field')), 'Too many');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reason-send')));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    verify(() => changes.decline('r1', 'Too many')).called(1);
  });

  testWidgets('one that ran out of time says why and drops the buttons',
      (tester) async {
    when(() => changes.approve('r1')).thenThrow(
      const ServerException('This edit request has expired', statusCode: 409),
    );
    await open(tester);

    when(() => changes.latest('b1')).thenAnswer(
      (_) async => _change(status: 'expired', canApprove: false),
    );
    await tester.tap(approve);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('This edit request has expired'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Ended. The booking stays as it was.'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    expect(approve, findsNothing);
  });

  testWidgets('someone who may not answer only reads it', (tester) async {
    when(() => changes.latest('b1'))
        .thenAnswer((_) async => _change(canApprove: false));
    await open(tester);
    expect(approve, findsNothing);
    expect(decline, findsNothing);
  });
}
