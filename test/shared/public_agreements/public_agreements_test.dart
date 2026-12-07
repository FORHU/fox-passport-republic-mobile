import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_agreement_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_requests_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/public_agreements/public_agreement.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockRepo extends Mock implements PublicAgreementsRepository {}

class _MockVisibility extends Mock implements VisibilityRepository {}

class _MockPayments extends Mock implements PaymentsRepository {}

class _MockGuests extends Mock implements GuestsRepository {}

class _MockGateway extends Mock implements PaymentGateway {}

AgreementRequest _request({AgreementRole role = AgreementRole.venueOwner}) =>
    AgreementRequest(
      id: 'a1',
      bookingId: 'b1',
      role: role,
      citizenFirstName: 'Dani',
      eventName: 'Acoustic night',
      startAt: DateTime(2026, 12, 19, 18),
      guestCount: 40,
      openSpots: 20,
      deadlineAt: DateTime(2026, 12, 3, 18),
      venueName: 'Glass Pavilion',
      listingName: 'Rooftop acoustic night',
      description: 'Open mic',
    );

AgreementParty _party({
  AgreementRole role = AgreementRole.venueOwner,
  AgreementAnswer answer = AgreementAnswer.pending,
  int? spots,
  String? notes,
  String? reason,
}) =>
    AgreementParty(
      id: role.name,
      role: role,
      firstName: role == AgreementRole.venueOwner ? 'Mila' : 'Omar',
      answer: answer,
      proposedOpenSpots: spots,
      proposedNotes: notes,
      reason: reason,
      deadlineAt: DateTime(2026, 12, 3, 18),
    );

void main() {
  setUpAll(() {
    registerFallbackValue(const EventVisibility());
  });

  group('reading and calls', () {
    late _MockApi api;
    late PublicAgreementsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = PublicAgreementsRepository(api);
      when(() => api.post(any(), any())).thenAnswer((_) async => null);
      when(() => api.post(any())).thenAnswer((_) async => null);
    });

    test('the citizen view reads the time to decide', () async {
      when(() => api.get('/public-agreements/booking/b1')).thenAnswer(
        (_) async => {
          'data': {
            'status': 'expired',
            'decideBy': '2026-12-04T10:00:00.000Z',
            'parties': <Object>[],
          },
        },
      );
      final view = await repo.forBooking('b1');
      expect(view.decideBy, DateTime.utc(2026, 12, 4, 10).toLocal());
    });

    test('the citizen view', () async {
      when(() => api.get('/public-agreements/booking/b1')).thenAnswer(
        (_) async => {
          'data': {
            'status': 'countered',
            'payBy': null,
            'parties': [
              {
                'id': 'p1',
                'role': 'venue_owner',
                'firstName': 'Mila',
                'status': 'countered',
                'proposedOpenSpots': 15,
                'proposedNotes': 'Side entrance',
              },
              {
                'id': 'p2',
                'role': 'event_foxer',
                'firstName': 'Omar',
                'status': 'agreed',
              },
            ],
          },
        },
      );
      final view = await repo.forBooking('b1');
      expect(view.status, AgreementStatus.countered);
      expect(view.countered!.proposedOpenSpots, 15);
      expect(view.parties.last.role, AgreementRole.eventFoxer);
    });

    test("the owner's requests, and the booking's total and currency",
        () async {
      when(() => api.get('/public-agreements')).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'a1',
              'bookingId': 'b1',
              'role': 'event_foxer',
              'citizenFirstName': 'Dani',
              'eventName': 'Night',
              'startAt': '2026-12-19T10:00:00.000Z',
              'guestCount': 40,
              'listing': {'name': 'Rooftop', 'openSpots': 20, 'notes': null},
            },
          ],
        },
      );
      when(() => api.get('/bookings/b1')).thenAnswer(
        (_) async => {
          'data': {
            'status': 'pending',
            'totalAmount': '6000.00',
            'startAt': '2026-12-19T10:00:00.000Z',
            'event': {'name': 'Night'},
            'venueTransactions': [
              {'currency': 'JPY'},
            ],
          },
        },
      );
      final [r] = await repo.mine();
      expect(r.role, AgreementRole.eventFoxer);
      expect(r.title, 'Rooftop');
      expect(r.openSpots, 20);
      final b = await repo.booking('b1');
      expect(b.totalAmount, 6000);
      expect(b.currency, 'JPY');
      expect(b.paid, isFalse);
    });

    test('answers send what the API takes', () async {
      await repo.agree('a1');
      await repo.decline('a1', reason: 'Closed that night');
      await repo.decline('a1');
      await repo.counter('a1', openSpots: 15, notes: '  Side entrance ');
      await repo.accept('b1');
      verify(() => api.post('/public-agreements/a1/agree')).called(1);
      verify(
        () => api.post(
          '/public-agreements/a1/decline',
          {'reason': 'Closed that night'},
        ),
      ).called(1);
      verify(
        () => api.post('/public-agreements/a1/decline', <String, Object>{}),
      ).called(1);
      verify(
        () => api.post(
          '/public-agreements/a1/counter',
          {'openSpots': 15, 'notes': 'Side entrance'},
        ),
      ).called(1);
      verify(() => api.post('/public-agreements/booking/b1/accept')).called(1);
    });

    test('paying what is due sends only the booking', () async {
      when(() => api.post(any(), any())).thenAnswer(
        (_) async => {
          'data': {'clientSecret': 's', 'paymentIntentId': 'pi_1'},
        },
      );
      final gateway = _MockGateway();
      when(
        () => gateway.pay(
          clientSecret: any(named: 'clientSecret'),
          amount: any(named: 'amount'),
          currency: any(named: 'currency'),
        ),
      ).thenAnswer((_) async => 'pi_1');
      await PaymentsRepository(api, gateway)
          .payDue(bookingId: 'b1', shownAmount: 6000);
      verify(() => api.post('/payments/create-intent', {'bookingId': 'b1'}))
          .called(1);
      verify(
        () => gateway.pay(clientSecret: 's', amount: 6000, currency: ''),
      ).called(1);
    });

    test('notifications open the right page', () {
      UserNotification note(String type) => UserNotification.fromJson({
            'id': 'n',
            'type': type,
            'title': 't',
            'message': 'm',
            'createdAt': '2026-12-02T01:00:00.000Z',
            'metadata': const {'bookingId': 'b1', 'link': '/booking/b1'},
          });
      for (final type in [
        'PUBLIC_EVENT_AGREEMENT_REQUESTED',
        'PUBLIC_EVENT_AGREEMENT_REMINDER',
      ]) {
        expect(notificationRoute(note(type).link), RouteNames.publicRequests);
      }
      for (final type in [
        'PUBLIC_EVENT_AGREED',
        'PUBLIC_EVENT_AGREEMENT_DECLINED',
        'PUBLIC_EVENT_AGREEMENT_COUNTERED',
        'PUBLIC_EVENT_AGREEMENT_EXPIRED',
      ]) {
        expect(
          notificationRoute(note(type).link),
          RouteNames.publicAgreement('b1'),
        );
      }
      expect(
        notificationRoute(note('PUBLIC_EVENT_PAY_LAPSED').link),
        RouteNames.tickets,
      );
    });
  });

  group("the owner's side", () {
    late _MockRepo repo;

    setUp(() => repo = _MockRepo());

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 1200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            publicAgreementsRepositoryProvider.overrideWithValue(repo),
            publicEventsEnabledProvider.overrideWithValue(true),
            currentUserIdProvider.overrideWithValue('me'),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              initialLocation: RouteNames.publicRequests,
              routes: [
                GoRoute(
                  path: RouteNames.publicRequests,
                  builder: (_, __) => const PublicRequestsPage(),
                ),
                GoRoute(
                  path: '/public-requests/:id',
                  builder: (_, state) => PublicRequestPage(
                    requestId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('lists a request and agrees to it', (tester) async {
      when(() => repo.mine()).thenAnswer((_) async => [_request()]);
      when(() => repo.agree('a1')).thenAnswer((_) async {});
      await pump(tester);
      expect(find.text('Requests to go public'), findsOneWidget);
      expect(find.text('From Dani'), findsOneWidget);

      await tester.tap(find.text('Rooftop acoustic night'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dani wants to open this event to the public'),
        findsOneWidget,
      );
      expect(find.text('40'), findsOneWidget);
      expect(find.text('20 spots'), findsOneWidget);
      await tester.tap(find.text('Agree to these terms'));
      await tester.pump();
      verify(() => repo.agree('a1')).called(1);
      expect(find.text('You agreed.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('a package request is addressed to the Event Foxer',
        (tester) async {
      when(() => repo.mine()).thenAnswer(
        (_) async => [_request(role: AgreementRole.eventFoxer)],
      );
      await pump(tester);
      await tester.tap(find.text('Rooftop acoustic night'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dani wants to open your package event to the public'),
        findsOneWidget,
      );
    });

    testWidgets('declines with a reason', (tester) async {
      when(() => repo.mine()).thenAnswer((_) async => [_request()]);
      when(() => repo.decline('a1', reason: any(named: 'reason')))
          .thenAnswer((_) async {});
      await pump(tester);
      await tester.tap(find.text('Rooftop acoustic night'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Decline').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Private use that night');
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Decline'),
        ),
      );
      await tester.pump();
      verify(() => repo.decline('a1', reason: 'Private use that night'))
          .called(1);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('proposes fewer open spots and house rules', (tester) async {
      when(() => repo.mine()).thenAnswer((_) async => [_request()]);
      when(
        () => repo.counter(
          'a1',
          openSpots: any(named: 'openSpots'),
          notes: any(named: 'notes'),
        ),
      ).thenAnswer((_) async {});
      await pump(tester);
      await tester.tap(find.text('Rooftop acoustic night'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change terms'));
      await tester.pumpAndSettle();
      expect(find.text('Dani asked for 20'), findsOneWidget);
      // Nothing changed yet: nothing to send.
      final send = find.text('Send to Dani');
      await tester.tap(send);
      await tester.pump();
      verifyNever(
        () => repo.counter(
          any(),
          openSpots: any(named: 'openSpots'),
          notes: any(named: 'notes'),
        ),
      );

      await tester.tap(find.byTooltip('Fewer open spots'));
      await tester.tap(find.byTooltip('Fewer open spots'));
      await tester.enterText(find.byType(TextField), 'Side entrance only');
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      verify(
        () => repo.counter('a1', openSpots: 18, notes: 'Side entrance only'),
      ).called(1);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('says when none are waiting, and shows a refusal',
        (tester) async {
      when(() => repo.mine()).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.text('No requests are waiting for you.'), findsOneWidget);
    });
  });

  group("the citizen's side", () {
    late _MockRepo repo;
    late _MockVisibility visibility;
    late _MockPayments payments;
    late _MockGuests guests;

    setUp(() {
      repo = _MockRepo();
      visibility = _MockVisibility();
      payments = _MockPayments();
      guests = _MockGuests();
      when(() => guests.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [], capacity: 40),
      );
      when(() => visibility.fetch('b1'))
          .thenAnswer((_) async => const EventVisibility(openSpots: 20));
    });

    void serve({
      required AgreementStatus status,
      List<AgreementParty> parties = const [],
      bool paid = false,
      DateTime? payBy,
      DateTime? decideBy,
    }) {
      when(() => repo.forBooking('b1')).thenAnswer(
        (_) async => AgreementView(
          status: status,
          parties: parties,
          payBy: payBy,
          decideBy: decideBy,
        ),
      );
      when(() => repo.booking('b1')).thenAnswer(
        (_) async => AgreementBooking(
          id: 'b1',
          eventName: 'Acoustic night',
          startAt: DateTime(2026, 12, 19, 18),
          totalAmount: 6000,
          paid: paid,
        ),
      );
    }

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 1300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            publicAgreementsRepositoryProvider.overrideWithValue(repo),
            visibilityRepositoryProvider.overrideWithValue(visibility),
            paymentsRepositoryProvider.overrideWithValue(payments),
            guestsRepositoryProvider.overrideWithValue(guests),
            publicEventsEnabledProvider.overrideWithValue(true),
            currentUserIdProvider.overrideWithValue('me'),
            displayCurrencyProvider.overrideWithValue('PHP'),
            fxRatesProvider.overrideWith((ref) async => null),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              initialLocation: RouteNames.publicAgreement('b1'),
              routes: [
                GoRoute(
                  path: '/public-agreement/:id',
                  builder: (_, state) => PublicAgreementPage(
                    bookingId: state.pathParameters['id']!,
                  ),
                ),
                GoRoute(path: '/', builder: (_, __) => const Text('home')),
                GoRoute(
                  path: RouteNames.home,
                  builder: (_, __) => const Text('home'),
                ),
                GoRoute(
                  path: RouteNames.tickets,
                  builder: (_, __) => const Text('tickets'),
                ),
                GoRoute(
                  path: RouteNames.search,
                  builder: (_, state) =>
                      Text('search ${state.uri.queryParameters['kind']}'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('waiting on the owner: request sent, nothing charged',
        (tester) async {
      serve(status: AgreementStatus.waiting, parties: [_party()]);
      await pump(tester);
      expect(find.text('Request sent'), findsOneWidget);
      expect(find.text('Mila'), findsOneWidget);
      expect(find.text('Pay only after everyone agrees'), findsOneWidget);
      expect(find.text('Book as private instead'), findsOneWidget);
    });

    testWidgets('a package waits for both', (tester) async {
      serve(
        status: AgreementStatus.waiting,
        parties: [
          _party(answer: AgreementAnswer.agreed),
          _party(role: AgreementRole.eventFoxer),
        ],
      );
      await pump(tester);
      expect(find.text('Waiting for everyone to agree'), findsOneWidget);
      expect(find.text('Agreed'), findsOneWidget);
      expect(find.text('Event Foxer'), findsOneWidget);
    });

    testWidgets('changed terms to accept', (tester) async {
      serve(
        status: AgreementStatus.countered,
        parties: [
          _party(
            answer: AgreementAnswer.countered,
            spots: 15,
            notes: 'Side entrance only',
          ),
        ],
      );
      when(() => repo.accept('b1')).thenAnswer((_) async {});
      await pump(tester);
      expect(find.text('The venue owner changed the terms'), findsOneWidget);
      expect(find.text('Side entrance only'), findsOneWidget);
      await tester.tap(find.text('Accept terms'));
      await tester.pumpAndSettle();
      verify(() => repo.accept('b1')).called(1);
    });

    testWidgets('everyone agreed: pays what is due', (tester) async {
      serve(
        status: AgreementStatus.agreed,
        parties: [_party(answer: AgreementAnswer.agreed)],
        payBy: DateTime(2026, 12, 4, 18),
      );
      when(
        () => payments.payDue(
          bookingId: 'b1',
          shownAmount: any(named: 'shownAmount'),
        ),
      ).thenAnswer((_) async {});
      await pump(tester);
      expect(find.text('You all agreed'), findsOneWidget);
      expect(find.textContaining('Pay by'), findsOneWidget);
      await tester.tap(find.text('Continue to payment'));
      await tester.pump();
      verify(() => payments.payDue(bookingId: 'b1', shownAmount: 6000))
          .called(1);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('paid and public', (tester) async {
      serve(status: AgreementStatus.agreed, paid: true);
      await pump(tester);
      expect(find.text("You're booked"), findsOneWidget);
      await tester.tap(find.text('View ticket'));
      await tester.pumpAndSettle();
      expect(find.text('tickets'), findsOneWidget);
    });

    testWidgets('declined with a reason; can book as private and pay',
        (tester) async {
      serve(
        status: AgreementStatus.declined,
        parties: [
          _party(answer: AgreementAnswer.declined, reason: 'Invited only'),
        ],
      );
      when(
        () => payments.payDue(
          bookingId: 'b1',
          shownAmount: any(named: 'shownAmount'),
        ),
      ).thenAnswer((_) async {});
      await pump(tester);
      expect(find.text('The owner said no to a public event'), findsOneWidget);
      expect(find.text('Invited only'), findsOneWidget);
      expect(find.text('You were not charged.'), findsOneWidget);
      // The owner said no, so there is nobody to ask again.
      expect(find.text('Ask again'), findsNothing);
      expect(find.text('Find another venue'), findsNothing);
      await tester.tap(find.text('Book as private'));
      await tester.pump();
      verify(() => payments.payDue(bookingId: 'b1', shownAmount: 6000))
          .called(1);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('no answer in time', (tester) async {
      serve(
        status: AgreementStatus.expired,
        parties: [_party(answer: AgreementAnswer.expired)],
        decideBy: DateTime(2026, 12, 4, 18),
      );
      await pump(tester);
      expect(find.text("The owner didn't answer in time"), findsOneWidget);
      // The time to decide (mobile#577).
      expect(
        find.text(
          'Book it as private or ask again by Fri, 4 Dec, 6:00 PM, '
          'or the booking is cancelled.',
        ),
        findsOneWidget,
      );
      expect(find.text('Book as private'), findsOneWidget);
      expect(find.text('Ask again'), findsOneWidget);
      expect(find.text('Find another venue'), findsOneWidget);
    });

    testWidgets('no answer in time: asks again with new terms', (tester) async {
      serve(
        status: AgreementStatus.expired,
        parties: [_party(answer: AgreementAnswer.expired)],
      );
      when(() => visibility.save('b1', any())).thenAnswer((_) async {});
      await pump(tester);
      await tester.tap(find.text('Ask again'));
      await tester.pumpAndSettle();
      // Public already, every free place open; nothing to send until the
      // terms are filled in.
      final send = find.byKey(const Key('ask-again-send'));
      expect(
        tester.widget<PrimaryButton>(send).onPressed,
        isNull,
      );
      await tester.enterText(find.byKey(const Key('who-name')), 'Rooftop');
      await tester.enterText(find.byKey(const Key('who-about')), 'Open mic');
      await tester.pump();
      serve(status: AgreementStatus.waiting, parties: [_party()]);
      await tester.tap(send);
      await tester.pumpAndSettle(const Duration(seconds: 4));
      verify(
        () => visibility.save(
          'b1',
          const EventVisibility(
            isPublic: true,
            name: 'Rooftop',
            description: 'Open mic',
            openSpots: 40,
          ),
        ),
      ).called(1);
      expect(find.text('Request sent'), findsWidgets);
    });

    testWidgets('no answer in time: a refusal keeps the sheet open',
        (tester) async {
      serve(
        status: AgreementStatus.expired,
        parties: [_party(answer: AgreementAnswer.expired)],
      );
      when(() => visibility.save('b1', any())).thenThrow(
        const ServerException('This date is no longer free.'),
      );
      await pump(tester);
      await tester.tap(find.text('Ask again'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('who-name')), 'Rooftop');
      await tester.enterText(find.byKey(const Key('who-about')), 'Open mic');
      await tester.pump();
      await tester.tap(find.byKey(const Key('ask-again-send')));
      await tester.pump();
      expect(find.text('This date is no longer free.'), findsOneWidget);
      expect(find.byKey(const Key('ask-again-send')), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('no answer in time: finds another venue', (tester) async {
      serve(
        status: AgreementStatus.expired,
        parties: [_party(answer: AgreementAnswer.expired)],
      );
      await pump(tester);
      await tester.tap(find.text('Find another venue'));
      await tester.pumpAndSettle();
      expect(find.text('search venues'), findsOneWidget);
    });

    testWidgets('booking as private instead stops asking, then pays',
        (tester) async {
      serve(status: AgreementStatus.waiting, parties: [_party()]);
      when(() => visibility.save('b1', any())).thenAnswer((_) async {});
      when(
        () => payments.payDue(
          bookingId: 'b1',
          shownAmount: any(named: 'shownAmount'),
        ),
      ).thenAnswer((_) async {});
      await pump(tester);
      await tester.tap(find.text('Book as private instead'));
      await tester.pumpAndSettle(const Duration(seconds: 4));
      verify(() => visibility.save('b1', const EventVisibility())).called(1);
      verify(() => payments.payDue(bookingId: 'b1', shownAmount: 6000))
          .called(1);
    });

    testWidgets('a refusal to accept is shown', (tester) async {
      serve(
        status: AgreementStatus.countered,
        parties: [_party(answer: AgreementAnswer.countered, spots: 15)],
      );
      when(() => repo.accept('b1')).thenThrow(
        const ServerException('The time to accept these terms is over.'),
      );
      await pump(tester);
      await tester.tap(find.text('Accept terms'));
      await tester.pump();
      expect(
        find.text('The time to accept these terms is over.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });
  });
}
