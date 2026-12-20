import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';
import 'package:flutter_template/features/invitation/presentation/pages/invitation_page.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/invited_events_section.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/invited_events/invited_event.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_box.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#738: the events a person is invited to, and their QR for the door.

class _MockApi extends Mock implements ApiService {}

class _Guest extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'me@x.io', name: 'Ana'),
      );
}

final DateTime _soon = DateTime.now().add(const Duration(days: 3));

Map<String, Object?> _row({
  String state = 'invited',
  String? attendeeId = 'g1',
  bool canAnswer = true,
  DateTime? endAt,
}) =>
    {
      'attendeeId': attendeeId,
      'bookingId': attendeeId == null ? null : 'b1',
      'state': state,
      'canAnswer': canAnswer,
      'startAt': _soon.toIso8601String(),
      'endAt': (endAt ?? _soon.add(const Duration(hours: 4))).toIso8601String(),
      'event': {'name': 'Garden lunch'},
      'place': {'name': 'The garden', 'city': 'Makati'},
      'hostFirstName': 'Bea',
    };

Map<String, Object?> _page(List<Object?> rows, {int pages = 1}) => {
      'data': rows,
      'pagination': {'totalPages': pages},
    };

void main() {
  late _MockApi api;

  setUp(() => api = _MockApi());

  void answer(Future<Object?> Function(Invocation) with_) => when(
        () => api.get(
          ApiEndpoints.bookingsInvited,
          query: any(named: 'query'),
        ),
      ).thenAnswer(with_);

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    String? qr = 'https://foxpassport.com/u/abc',
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(_Guest.new),
          myPersonalQrProvider.overrideWith((ref) async => qr),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, __) => Scaffold(body: home)),
              GoRoute(
                path: '/invitation/:id',
                builder: (_, s) => Text('invitation ${s.pathParameters['id']}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const upcoming = InvitedEventsSection(when: InvitedWhen.upcoming);
  const past = InvitedEventsSection(when: InvitedWhen.past);

  testWidgets('asks for an answer, on the invitation', (tester) async {
    answer((_) async => _page([_row()]));
    await show(tester, upcoming);
    expect(find.text('Garden lunch'), findsOneWidget);
    expect(find.text('The garden, Makati'), findsOneWidget);
    expect(find.text('Waiting for your answer'), findsOneWidget);
    expect(find.text('Show my QR'), findsNothing);
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    expect(find.text('invitation g1'), findsOneWidget);
  });

  testWidgets('shows the QR of a guest who is going', (tester) async {
    answer((_) async => _page([_row(state: 'going')]));
    await show(tester, upcoming);
    await tester.tap(find.text('Show my QR'));
    await tester.pumpAndSettle();
    expect(find.byType(PersonalQrBox), findsOneWidget);
    expect(find.textContaining('not one made for this event'), findsOneWidget);
  });

  testWidgets('says when the QR cannot be had', (tester) async {
    answer((_) async => _page([_row(state: 'going')]));
    await show(tester, upcoming, qr: null);
    await tester.tap(find.text('Show my QR'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your QR."), findsOneWidget);
    expect(find.byType(PersonalQrBox), findsNothing);
  });

  for (final (state, words) in [
    ('declined', "You can't make it"),
    ('checked_in', 'Checked in'),
    ('cancelled', 'Cancelled'),
    ('awaiting_host', 'Waiting for the host'),
    ('host_declined', 'Not approved'),
  ]) {
    testWidgets('$state has words and no QR', (tester) async {
      final asked = state.contains('host');
      answer(
        (_) async => _page([
          _row(
            state: state,
            canAnswer: false,
            attendeeId: asked ? null : 'g1',
          ),
        ]),
      );
      await show(tester, upcoming);
      expect(find.text(words), findsOneWidget);
      expect(find.text('Show my QR'), findsNothing);
      expect(find.text('Answer'), findsNothing);
      expect(
        find.byIcon(Icons.chevron_right_rounded),
        asked ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('a past yes shows no QR, and the next page loads', (
    tester,
  ) async {
    answer((call) async {
      final query = call.namedArguments[#query] as Map<String, dynamic>;
      expect(query['when'], 'past');
      return _page(
        [_row(state: 'going', canAnswer: false, endAt: DateTime(2020))],
        pages: 2,
      );
    });
    await show(tester, past);
    expect(find.text('You said yes'), findsOneWidget);
    expect(find.text('Show my QR'), findsNothing);
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(find.text('You said yes'), findsNWidgets(2));
    expect(find.text('Show more'), findsNothing);
  });

  testWidgets('stays out when the API has no such list yet', (tester) async {
    answer(
      (_) async => throw const ServerException('no', statusCode: 404),
    );
    await show(tester, upcoming);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('a failure offers another try', (tester) async {
    answer((_) async => throw const ServerException('no', statusCode: 500));
    await show(tester, upcoming);
    expect(find.text("Couldn't load your invitations."), findsOneWidget);
    answer((_) async => _page([_row()]));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Garden lunch'), findsOneWidget);
  });

  group('the invitation itself', () {
    const page = InvitationPage(source: InvitationSource.guest('g1'));

    Map<String, Object?> invitation(String status) => {
          'data': {
            'event': {
              'name': 'Garden lunch',
              'startAt': _soon.toIso8601String(),
            },
            'status': status,
            'hasAccount': true,
            'accountLink': 'linked',
            'addressStatus': 'unavailable',
          },
        };

    testWidgets('has the QR after a yes only', (tester) async {
      when(() => api.get(ApiEndpoints.invitationByGuest('g1')))
          .thenAnswer((_) async => invitation('accepted'));
      await show(tester, page);
      expect(find.byType(PersonalQrBox), findsOneWidget);

      when(() => api.get(ApiEndpoints.invitationByGuest('g1')))
          .thenAnswer((_) async => invitation('pending'));
      await tester.pumpWidget(const SizedBox());
      await show(tester, page);
      expect(find.byType(PersonalQrBox), findsNothing);
    });

    testWidgets('keeps the QR at the door, once the event is on', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.invitationByGuest('g1')))
          .thenThrow(const ServerException('started', statusCode: 409));
      answer((_) async => _page([_row(state: 'going')]));
      await show(tester, page);
      expect(find.byType(PersonalQrBox), findsOneWidget);
    });
  });
}
