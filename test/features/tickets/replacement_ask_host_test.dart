import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/replacement_proposal_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposals_repository.dart';
import 'package:flutter_template/shared/tickets/replacement_status.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _FakeChats extends DirectChatRepository {
  _FakeChats() : super(_MockApi());

  final asked = <String>[];
  bool fails = false;

  @override
  Future<String> startWithUser(String userId) async {
    asked.add(userId);
    if (fails) throw const FormatException('down');
    return 'c1';
  }
}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

void main() {
  late _MockApi api;
  late _FakeChats chats;

  setUp(() {
    api = _MockApi();
    chats = _FakeChats();
  });

  /// One item needs replacing; [proposal] sets whether the host's pick waits.
  void status({String? proposal}) {
    when(() => api.get(ApiEndpoints.bookingReplacement('b1'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          'items': [
            {
              'kind': 'service',
              'itemName': 'DJ set',
              'reason': 'declined',
              'replaceBy': '2099-01-01T12:00:00Z',
              'pendingProposalId': proposal,
            },
          ],
          'replaceBy': '2099-01-01T12:00:00Z',
          'fullRefund': false,
          'awaitingConfirmation': 0,
          'unpaid': false,
          'totalAmount': '21240.00',
        },
      },
    );
    when(
      () => api.get(
        ApiEndpoints.eventEditProposals,
        query: {'bookingId': 'b1', 'include': 'reschedule'},
      ),
    ).thenAnswer(
      (_) async => {
        'success': true,
        'data': [
          if (proposal != null)
            {
              'id': proposal,
              'bookingId': 'b1',
              'status': 'pending',
              'itemName': 'Nico Lim DJ set',
              'replacesName': 'DJ set',
              'currentPrice': '19440.00',
              'proposedPrice': '19440.00',
              'expiresAt': '2099-01-01T00:00:00Z',
            },
        ],
      },
    );
  }

  /// The booking's Supplier lines, as `GET /bookings/:id` returns them.
  Map<String, dynamic> booking() => {
        'id': 'b1',
        'venueTransactions': [
          {
            'status': 'approved',
            'included': true,
            'venue': {'name': 'Capitol Rooftop'},
          },
        ],
        'serviceTransactions': [
          // Declined, and still to be replaced.
          {
            'status': 'rejected',
            'included': true,
            'declineReason': 'already_booked',
            'declineNote': 'Away that weekend',
            'service': {'name': 'DJ set'},
          },
          // Declined before and replaced already.
          {
            'status': 'rejected',
            'included': true,
            'service': {'name': 'Photo booth'},
          },
          {
            'status': 'pending_provider_confirmation',
            'included': true,
            'service': {'name': 'Grazing table'},
          },
        ],
        'assetTransactions': [
          // Switched off by the citizen.
          {
            'status': 'pending',
            'included': false,
            'asset': {'name': 'Fog machine'},
          },
        ],
      };

  Future<void> show(WidgetTester tester, {String? hostId = 'host-1'}) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(
            body: ReplacementProposalCard(bookingId: 'b1', hostId: hostId),
          ),
        ),
        GoRoute(
          path: '/messages/:id',
          builder: (_, s) => Text('chat ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          authControllerProvider.overrideWith(_Session.new),
          eventEditProposalsRepositoryProvider.overrideWithValue(
            EventEditProposalsRepository(api),
          ),
          directChatRepositoryProvider.overrideWithValue(chats),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  group('Ask the host', () {
    testWidgets('opens the chat with the host from the notice', (
      tester,
    ) async {
      status();
      await show(tester);

      expect(find.text("A Supplier can't make it"), findsOneWidget);
      await tester.tap(find.text('Ask the host'));
      await tester.pumpAndSettle();

      expect(chats.asked, ['host-1']);
      expect(find.text('chat c1'), findsOneWidget);
    });

    testWidgets("shows on the host's proposal too", (tester) async {
      status(proposal: 'p1');
      await show(tester);

      expect(find.text('Your host proposes a change'), findsOneWidget);
      expect(find.text('Ask the host'), findsOneWidget);
    });

    testWidgets('is hidden when the host is unknown', (tester) async {
      status();
      await show(tester, hostId: null);

      expect(find.text("A Supplier can't make it"), findsOneWidget);
      expect(find.text('Ask the host'), findsNothing);
    });

    testWidgets('is hidden when the host is the one looking', (tester) async {
      status();
      await show(tester, hostId: 'me');

      expect(find.text('Ask the host'), findsNothing);
    });

    testWidgets('says so when the chat does not open', (tester) async {
      status();
      chats.fails = true;
      await show(tester);

      await tester.tap(find.text('Ask the host'));
      await tester.pump();

      expect(
        find.text("We couldn't open the chat. Try again."),
        findsOneWidget,
      );
      expect(find.text('chat c1'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('the Suppliers', () {
    testWidgets('lists each one and where it stands, with what comes next', (
      tester,
    ) async {
      status();
      when(() => api.get(ApiEndpoints.bookingById('b1')))
          .thenAnswer((_) async => {'success': true, 'data': booking()});
      await show(tester);

      expect(find.text('Suppliers'), findsOneWidget);
      expect(find.text('Capitol Rooftop'), findsOneWidget);
      expect(find.text('Agreed'), findsOneWidget);
      expect(find.text('DJ set'), findsOneWidget);
      expect(find.text("Can't make it"), findsOneWidget);
      expect(find.text('Grazing table'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
      expect(find.text('Photo booth'), findsNothing);
      expect(find.text('Fog machine'), findsNothing);
      // Why a Supplier declined stays between them and the host.
      expect(find.textContaining('Away that weekend'), findsNothing);
      expect(find.text('What happens next'), findsOneWidget);
    });

    testWidgets('are left out when the booking cannot be read', (
      tester,
    ) async {
      status();
      when(() => api.get(ApiEndpoints.bookingById('b1')))
          .thenThrow(Exception('down'));
      await show(tester);

      expect(find.text("A Supplier can't make it"), findsOneWidget);
      expect(find.text('Suppliers'), findsNothing);
    });

    testWidgets("the host's pick says what accepting does", (tester) async {
      status(proposal: 'p1');
      await show(tester);

      expect(find.text('If you accept'), findsOneWidget);
      expect(
        find.textContaining('The new Supplier is asked to confirm.'),
        findsOneWidget,
      );
    });

    test('reading the lines never keeps the decline reason', () {
      final lines = SupplierLine.fromBooking(booking(), {'DJ set'});

      expect(
        [for (final l in lines) '${l.name}: ${l.standing.name}'],
        [
          'Capitol Rooftop: agreed',
          'DJ set: cantMakeIt',
          'Grazing table: waiting',
        ],
      );
    });
  });

  group('a ticket', () {
    test('reads its host and keeps it in the saved copy', () {
      final ticket = Ticket.fromBooking(const {
        'id': 'b1',
        'startAt': '2099-01-01T10:00:00Z',
        'endAt': '2099-01-01T16:00:00Z',
        'status': 'pending',
        'event': {'name': 'Golden Hour Rooftop', 'organizerId': 'host-1'},
      });

      expect(ticket.hostId, 'host-1');
      expect(
        Ticket.fromCache(ticket.toCache(), DateTime(2098)).hostId,
        'host-1',
      );
    });
  });
}
