import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/edit_request_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

Map<String, dynamic> _row({
  String status = 'pending',
  Object? appliedAt,
  bool canWithdraw = true,
  String? expiresAt,
  Map<String, dynamic>? quote,
  String? secret,
}) =>
    {
      'id': 'e1',
      'status': status,
      'currentTotalAmount': '1000.00',
      'proposedTotalAmount': '1500.00',
      'proposedGuestCount': 8,
      'reason': ' bigger party ',
      'declineReason': null,
      'appliedAt': appliedAt,
      'canWithdraw': canWithdraw,
      'expiresAt': expiresAt,
      'priceQuote': quote,
      'deltaClientSecret': secret,
    };

/// Four guests to five: one more at today's price.
Map<String, dynamic> _quote({num delta = 525, num newTotal = 1525}) => {
      'currency': 'PHP',
      'currentTotal': 1000,
      'added': {
        'itemsAmount': 500,
        'platformFeeAmount': 25,
        'totalAmount': 525,
      },
      'removed': {'refundPercent': 100, 'totalAmount': 0},
      'priceDelta': delta,
      'newTotal': newTotal,
      'lines': [
        {'kind': 'addition', 'item': 'extra_guest'},
      ],
    };

class _FakeGateway implements PaymentGateway {
  final paid = <num>[];

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    paid.add(amount);
    return 'pi_1';
  }
}

class _FakeRepo extends EditRequestsRepository {
  _FakeRepo({this.current, this.createFails = false, this.prices = const []})
      : super(_MockApi());

  EditRequest? current;
  final bool createFails;

  /// Answered in turn, the last one again; none means an API without prices.
  final List<BookingChangePrice> prices;
  int _previews = 0;
  final calls = <String>[];

  /// The dates last priced.
  (DateTime?, DateTime?)? asked;

  @override
  Future<EditRequest?> latest(
    String bookingId, {
    String kind = 'booking',
  }) async =>
      current;

  @override
  Future<BookingChangePrice?> preview(
    String bookingId, {
    int? guests,
    DateTime? start,
    DateTime? end,
  }) async {
    calls.add('preview guests=$guests');
    asked = (start, end);
    if (prices.isEmpty) return null;
    final i = _previews++;
    return prices[i < prices.length ? i : prices.length - 1];
  }

  @override
  Future<EditRequest> create(
    String bookingId, {
    int? guests,
    DateTime? start,
    DateTime? end,
    String? reason,
    num? quotedDelta,
  }) async {
    calls.add('create $bookingId guests=$guests reason=$reason'
        '${quotedDelta == null ? '' : ' quoted=$quotedDelta'}');
    if (prices.length > 1 && quotedDelta == prices.first.delta) {
      throw const ServerException(
        'The price has changed',
        statusCode: 409,
        body: {'code': 'PRICE_CHANGED'},
      );
    }
    if (createFails) throw const ServerException('Dates are not available');
    return current = EditRequest.fromJson(_row());
  }

  @override
  Future<void> confirmDeltaPayment(String requestId) async {
    calls.add('confirm $requestId');
    current = EditRequest.fromJson(
      _row(status: 'approved', appliedAt: '2030-01-01T00:00:00Z'),
    );
  }

  @override
  Future<void> withdraw(String requestId) async {
    calls.add('withdraw $requestId');
    current = EditRequest.fromJson(_row(status: 'withdrawn'));
  }
}

final _ticket = Ticket(
  id: 'b1',
  eventName: 'Rooftop',
  startAt: DateTime(2030, 5, 10, 18),
  endAt: DateTime(2030, 5, 10, 23),
  status: 'confirmed',
  guestCount: 4,
);

Future<void> _open(
  WidgetTester tester,
  _FakeRepo repo, {
  PaymentGateway? gateway,
  Ticket? ticket,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Session.new),
        editRequestsRepositoryProvider.overrideWithValue(repo),
        if (gateway != null) paymentGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showEditRequestSheet(context, ticket ?? _ticket),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('EditRequest', () {
    test('reads the API row', () {
      final r = EditRequest.fromJson(_row());
      expect(r.isPending, isTrue);
      expect(r.currentTotal, 1000);
      expect(r.proposedTotal, 1500);
      expect(r.proposedGuests, 8);
      expect(r.reason, 'bigger party');
      expect(r.declineReason, isNull);
      expect(r.canWithdraw, isTrue);
    });

    test('approved with a higher price waits for payment until applied', () {
      expect(
        EditRequest.fromJson(_row(status: 'approved')).awaitsPayment,
        isTrue,
      );
      expect(
        EditRequest.fromJson(
          _row(status: 'approved', appliedAt: '2030-01-01T00:00:00Z'),
        ).awaitsPayment,
        isFalse,
      );
    });
  });

  group('EditRequestsRepository', () {
    late _MockApi api;
    setUp(() => api = _MockApi());

    test('sends only what changed', () async {
      when(() => api.post(ApiEndpoints.bookingEditRequests, any()))
          .thenAnswer((_) async => {'data': _row()});
      await EditRequestsRepository(api)
          .create('b1', guests: 6, reason: ' party ');
      verify(
        () => api.post(ApiEndpoints.bookingEditRequests, {
          'bookingKind': 'booking',
          'bookingId': 'b1',
          'proposedGuestCount': 6,
          'reason': 'party',
        }),
      ).called(1);
    });

    test("an API that can't price a change yet answers null", () async {
      when(() => api.post(ApiEndpoints.bookingEditRequestPreview, any()))
          .thenThrow(const ServerException('Not found', statusCode: 404));
      expect(await EditRequestsRepository(api).preview('b1', guests: 6), null);
    });

    test('reads what the policy keeps', () {
      final price = BookingChangePrice.fromJson({
        ..._quote(delta: 0, newTotal: 1000),
        'removed': {'refundPercent': 0, 'totalAmount': 0},
        'lines': [
          {'kind': 'reduction'},
        ],
      })!;
      expect(price.takesOff, isTrue);
      expect(price.refund, 0);
      expect(BookingChangePrice.fromJson(null), isNull);
    });

    test('no request yet is null', () async {
      when(
        () => api.get(
          ApiEndpoints.bookingEditRequests,
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => {'success': true, 'data': null});
      expect(await EditRequestsRepository(api).latest('b1'), isNull);
    });
  });

  group('the sheet', () {
    testWidgets('sends a new guest count with the reason', (tester) async {
      final repo = _FakeRepo();
      await _open(tester, repo);

      final button = find.widgetWithText(ElevatedButton, 'Send request');
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.enterText(find.byType(TextField), 'bigger party');
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      // An API without prices: it is sent as before, with no price to check.
      expect(repo.calls, [
        'preview guests=5',
        'create b1 guests=5 reason=bigger party',
      ]);
      expect(find.text('Waiting for the venue'), findsOneWidget);
      expect(find.text('Withdraw request'), findsOneWidget);
    });

    testWidgets('one more day, on a booking that ends at midnight',
        (tester) async {
      final repo = _FakeRepo();
      final year = DateTime.now().year + 1;
      // May 10 and 11: it ends when the 11th does.
      await _open(
        tester,
        repo,
        ticket: Ticket(
          id: 'b1',
          eventName: 'Hall',
          startAt: DateTime(year, 5, 10),
          endAt: DateTime(year, 5, 12),
          status: 'confirmed',
          guestCount: 4,
        ),
      );
      await tester.tap(find.text('Change the dates'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10').first);
      await tester.tap(find.text('12').first);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repo.asked, (DateTime(year, 5, 10), DateTime(year, 5, 13)));
      expect(find.text('May 10 – May 12'), findsOneWidget);
    });

    testWidgets('a pending request can be withdrawn', (tester) async {
      final repo = _FakeRepo(current: EditRequest.fromJson(_row()));
      await _open(tester, repo);
      expect(find.text('Waiting for the venue'), findsOneWidget);

      await tester.tap(find.text('Withdraw request'));
      await tester.pumpAndSettle();

      expect(repo.calls, ['withdraw e1']);
      expect(find.text('You withdrew this request'), findsOneWidget);
      expect(find.text('Send request'), findsOneWidget);
    });

    testWidgets('a refusal is shown and nothing changes', (tester) async {
      await _open(tester, _FakeRepo(createFails: true));
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send request'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Dates are not available'), findsOneWidget);
      expect(find.text('Waiting for the venue'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('an approved change that needs paying says where to pay',
        (tester) async {
      await _open(
        tester,
        _FakeRepo(current: EditRequest.fromJson(_row(status: 'approved'))),
      );
      expect(
        find.text(
          'Approved. Pay the difference on the web to confirm the change.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows what a change costs, then sends that price back',
        (tester) async {
      final repo = _FakeRepo(prices: [BookingChangePrice.fromJson(_quote())!]);
      await _open(tester, repo);
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pump();
      final button = find.widgetWithText(ElevatedButton, 'Send request');
      // Nothing to agree to until the price is there.
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
      await tester.pumpAndSettle();

      expect(find.text('To pay once approved'), findsOneWidget);
      expect(find.textContaining('525'), findsWidgets);
      expect(find.textContaining('1,525'), findsOneWidget);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(repo.calls.last, 'create b1 guests=5 reason= quoted=525');
    });

    testWidgets('a price that moved is shown and nothing is sent',
        (tester) async {
      final repo = _FakeRepo(
        prices: [
          BookingChangePrice.fromJson(_quote())!,
          BookingChangePrice.fromJson(_quote(delta: 630, newTotal: 1630))!,
        ],
      );
      await _open(tester, repo);
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(ElevatedButton, 'Send request');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'The price has changed. Nothing was sent. Check it, then send again.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('1,630'), findsOneWidget);
      expect(find.text('Waiting for the venue'), findsNothing);
    });

    testWidgets('an approved change is paid for here', (tester) async {
      final gateway = _FakeGateway();
      final repo = _FakeRepo(
        current: EditRequest.fromJson(
          _row(
            status: 'approved',
            secret: 'cs',
            quote: _quote(),
            expiresAt: '2030-01-05T14:30:00',
          ),
        ),
      );
      await _open(tester, repo, gateway: gateway);
      expect(find.text('Withdraw request'), findsOneWidget);
      expect(find.text('To pay'), findsOneWidget);
      expect(find.textContaining('Pay by Jan 5, 2030'), findsOneWidget);
      final pay = find.byKey(const Key('edit-request-pay'));
      await tester.ensureVisible(pay);
      await tester.tap(pay);
      await tester.pumpAndSettle();

      expect(gateway.paid, [500]);
      expect(repo.calls, ['confirm e1']);
      expect(find.text('Approved. Your booking has changed.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
