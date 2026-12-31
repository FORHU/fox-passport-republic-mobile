import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockGateway extends Mock implements PaymentGateway {}

Map<String, dynamic> requestJson({
  String state = 'quoted',
  String kind = 'own_idea',
  String? bookingId,
  String? mayorId,
}) =>
    {
      'id': 'mr1',
      'clientId': 'citizen',
      'foxerId': 'foxer',
      'mayorId': mayorId,
      'kind': kind,
      'state': state,
      'startAt': '2030-03-01T02:00:00.000Z',
      'endAt': '2030-03-01T15:59:59.000Z',
      'guestCount': 40,
      'note': 'Garden party',
      'bookingId': bookingId,
      'client': {'id': 'citizen', 'name': 'Ana'},
      'foxer': {'id': 'foxer', 'name': 'Maria', 'imgId': null},
      'place': {'id': 'p1', 'name': "Lola's garden", 'city': 'Davao City'},
      'history': [
        {'toState': 'awaiting_foxer', 'createdAt': '2030-01-01T00:00:00Z'},
        {'toState': 'quoted', 'createdAt': '2030-01-02T00:00:00Z'},
      ],
      'quotes': [
        {
          'id': 'q2',
          'status': 'sent',
          'expiresAt': '2030-01-05T00:00:00Z',
          'itemsTotal': '1500.00',
          'platformFeeAmount': '75.00',
          'processingFeeAmount': '45.00',
          'totalAmount': '1620.00',
          'note': 'All in',
          'lines': [
            {
              'kind': 'service',
              'quantity': 2,
              'agreedPrice': '1500.00',
              'service': {'id': 's1', 'name': 'Host'},
            },
          ],
        },
        {
          'id': 'q1',
          'status': 'declined',
          'expiresAt': '2030-01-03T00:00:00Z',
          'itemsTotal': '2000',
          'platformFeeAmount': '0',
          'processingFeeAmount': '0',
          'totalAmount': '2000',
          'declineReason': 'Too much',
          'lines': <Object>[],
        },
      ],
    };

void main() {
  group('MatchRequestDetail', () {
    final detail = MatchRequestDetail.fromJson(requestJson());

    test('reads the request, its history and its quotations', () {
      final r = detail.request;
      expect(r.kind, MatchRequestKind.ownIdea);
      expect(r.state, MatchRequestState.quoted);
      expect(r.guests, 40);
      expect(r.subject?.label, "Lola's garden, Davao City");
      expect(r.foxer?.name, 'Maria');
      expect(detail.history.map((h) => h.state), [
        MatchRequestState.awaitingFoxer,
        MatchRequestState.quoted,
      ]);
      expect(detail.quotes, hasLength(2));
      final open = detail.openQuote!;
      expect(open.total, 1620);
      expect(open.lines.single.name, 'Host');
      expect(open.lines.single.quantity, 2);
      expect(open.lines.single.price, 1500);
      expect(detail.quotes.last.declineReason, 'Too much');
    });

    test('an unknown state or kind does not break the read', () {
      final r = MatchRequest.fromJson(
        requestJson(state: 'something_new', kind: 'other'),
      );
      expect(r.state, MatchRequestState.awaitingFoxer);
      expect(r.kind, MatchRequestKind.ownIdea);
    });

    test('a request without an id is refused', () {
      expect(
        () => MatchRequest.fromJson(const {'startAt': '2030-01-01T00:00:00Z'}),
        throwsFormatException,
      );
    });
  });

  group('MatchActions', () {
    MatchActions of(String state, String user, {String? bookingId}) =>
        MatchActions.of(
          MatchRequestDetail.fromJson(
            requestJson(state: state, bookingId: bookingId, mayorId: 'mayor'),
          ),
          user,
        );

    test('the Citizen answers a quotation and may cancel', () {
      expect(
        of('quoted', 'citizen'),
        const MatchActions(answerQuote: true, cancel: true),
      );
    });

    test('the Citizen pays once accepted; not after payment has started', () {
      expect(of('accepted', 'citizen').pay, isTrue);
      expect(of('accepted', 'citizen').cancel, isTrue);
      expect(of('accepted', 'citizen', bookingId: 'b1').cancel, isFalse);
    });

    test('the Event Foxer answers, then quotes', () {
      expect(of('awaiting_foxer', 'foxer').foxerRespond, isTrue);
      expect(of('awaiting_quote', 'foxer').sendQuote, isTrue);
      expect(of('quoted', 'foxer').any, isFalse);
    });

    test('the Mayor answers only while it waits for the venue', () {
      expect(of('awaiting_mayor', 'mayor').mayorRespond, isTrue);
      expect(of('awaiting_foxer', 'mayor').any, isFalse);
    });

    test('nobody acts on a finished request, or on one they are not on', () {
      for (final s in ['paid', 'declined', 'expired', 'cancelled']) {
        expect(of(s, 'citizen').any, isFalse, reason: s);
        expect(of(s, 'foxer').any, isFalse, reason: s);
      }
      expect(of('quoted', 'stranger').any, isFalse);
      expect(of('quoted', '').any, isFalse);
    });
  });

  group('buildMatchRequestBody', () {
    final now = DateTime(2030, 3, 1, 14, 20);

    test('a later day starts at its midnight and ends at its last second', () {
      final body = buildMatchRequestBody(
        foxerId: 'f1',
        kind: MatchRequestKind.package,
        templateId: 't1',
        day: DateTime(2030, 3, 5),
        guests: 12,
        note: '  Warm  ',
        now: now,
      )!;
      expect(body['kind'], 'package');
      expect(body['templateId'], 't1');
      expect(body['guestCount'], 12);
      expect(body['note'], 'Warm');
      expect(
        DateTime.parse(body['startAt'] as String).toLocal(),
        DateTime(2030, 3, 5),
      );
      expect(
        DateTime.parse(body['endAt'] as String).toLocal(),
        DateTime(2030, 3, 5, 23, 59, 59),
      );
    });

    test('today starts at the next full hour, not at midnight, which passed',
        () {
      final body = buildMatchRequestBody(
        foxerId: 'f1',
        kind: MatchRequestKind.venue,
        venueId: 'v1',
        day: DateTime(2030, 3),
        guests: 2,
        now: now,
      )!;
      expect(
        DateTime.parse(body['startAt'] as String).toLocal(),
        DateTime(2030, 3, 1, 15),
      );
      expect(body['venueId'], 'v1');
      expect(body.containsKey('note'), isFalse);
    });

    test('exactly one location, or nothing to send', () {
      Map<String, dynamic>? build(MatchRequestKind kind, {String? place}) =>
          buildMatchRequestBody(
            foxerId: 'f1',
            kind: kind,
            day: DateTime(2030, 3, 5),
            guests: 2,
            placeId: place,
            now: now,
          );
      expect(build(MatchRequestKind.ownIdea), isNull);
      expect(build(MatchRequestKind.package), isNull);
      final own = build(MatchRequestKind.ownIdea, place: 'p1')!;
      expect(own['placeId'], 'p1');
      expect(own.containsKey('templateId'), isFalse);
      expect(own.containsKey('venueId'), isFalse);
    });
  });

  group('MatchRequestsRepository.pay', () {
    late _MockApi api;
    late _MockGateway gateway;
    late MatchRequestsRepository repo;

    setUp(() {
      api = _MockApi();
      gateway = _MockGateway();
      repo = MatchRequestsRepository(api, gateway);
      when(() => api.post(ApiEndpoints.bookingConfirm('b1'), any()))
          .thenAnswer((_) async => <String, dynamic>{});
    });

    test('takes the card for what the API says, then hands back the intent',
        () async {
      when(() => api.post(ApiEndpoints.matchRequestPay('mr1'), any()))
          .thenAnswer(
        (_) async => {
          'data': {
            'bookingId': 'b1',
            'total': 1620,
            'clientSecret': 'pi_9_secret_x',
          },
        },
      );
      when(
        () => gateway.pay(
          clientSecret: any(named: 'clientSecret'),
          amount: any(named: 'amount'),
          currency: any(named: 'currency'),
        ),
      ).thenAnswer((_) async => 'pi_9');

      await repo.pay('mr1');

      verify(
        () => gateway.pay(
          clientSecret: 'pi_9_secret_x',
          amount: 1620,
          currency: '',
        ),
      ).called(1);
      final confirm = verify(
        () => api.post(ApiEndpoints.bookingConfirm('b1'), captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(confirm['transactionId'], 'pi_9');
      expect(confirm['method'], 'stripe');
      expect(confirm['amount'], 1620);
    });

    test('nothing due: no card and no confirm', () async {
      when(() => api.post(ApiEndpoints.matchRequestPay('mr1'), any()))
          .thenAnswer(
        (_) async => {
          'data': {'bookingId': 'b1', 'total': 0, 'clientSecret': null},
        },
      );
      await repo.pay('mr1');
      verifyZeroInteractions(gateway);
      verifyNever(() => api.post(ApiEndpoints.bookingConfirm('b1'), any()));
    });

    test('a closed card sheet confirms nothing', () async {
      when(() => api.post(ApiEndpoints.matchRequestPay('mr1'), any()))
          .thenAnswer(
        (_) async => {
          'data': {'bookingId': 'b1', 'total': 10, 'clientSecret': 'pi_1_s'},
        },
      );
      when(
        () => gateway.pay(
          clientSecret: any(named: 'clientSecret'),
          amount: any(named: 'amount'),
          currency: any(named: 'currency'),
        ),
      ).thenThrow(const PaymentCancelled());

      await expectLater(repo.pay('mr1'), throwsA(isA<PaymentCancelled>()));
      verifyNever(() => api.post(ApiEndpoints.bookingConfirm('b1'), any()));
    });
  });

  group('MatchRequestsRepository', () {
    test('only available services and gear can be quoted', () async {
      final api = _MockApi();
      when(
        () => api.get(ApiEndpoints.services, query: any(named: 'query')),
      ).thenAnswer(
        (_) async => {
          'services': [
            {'id': 's1', 'name': 'Host', 'price': '750', 'status': 'available'},
            {'id': 's2', 'name': 'Old', 'price': 10, 'status': 'archived'},
          ],
        },
      );
      when(
        () => api.get(ApiEndpoints.assets, query: any(named: 'query')),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': 'a1', 'name': 'Tent', 'price': 300, 'status': 'available'},
          ],
        },
      );

      final list = await MatchRequestsRepository(api, _MockGateway())
          .quotableListings('foxer');

      expect(list.map((l) => '${l.kind}:${l.id}:${l.price}'), [
        'service:s1:750',
        'asset:a1:300',
      ]);
    });

    test('a decline sends its reason; an accept sends none', () async {
      final api = _MockApi();
      when(() => api.post(any(), any()))
          .thenAnswer((_) async => <String, dynamic>{});
      final repo = MatchRequestsRepository(api, _MockGateway());

      await repo.respond('mr1', asMayor: true, accept: false, reason: ' No ');
      await repo.respond('mr1', asMayor: false, accept: true, reason: 'x');

      expect(
        verify(
          () => api.post(
            ApiEndpoints.matchRequestMayorResponse('mr1'),
            captureAny(),
          ),
        ).captured.single,
        {'accept': false, 'reason': 'No'},
      );
      expect(
        verify(
          () => api.post(
            ApiEndpoints.matchRequestFoxerResponse('mr1'),
            captureAny(),
          ),
        ).captured.single,
        {'accept': true},
      );
    });
  });

  group('notifications', () {
    test('a match-request notification opens the request', () {
      final n = UserNotification.fromJson(const {
        'id': 'n1',
        'type': 'MATCH_REQUEST_STATE_CHANGED',
        'title': 'Quotation sent',
        'message': '',
        'createdAt': '2030-01-01T00:00:00Z',
        'metadata': {'link': '/user/passport', 'matchRequestId': 'mr1'},
      });
      expect(n.link, '/match-requests/mr1');
      expect(notificationRoute(n.link), '/match-requests/mr1');
      expect(notificationRoute('/match-requests'), '/match-requests');
    });
  });
}
