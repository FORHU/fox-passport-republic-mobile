import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/invitation/data/invitation_repository.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';
import 'package:flutter_template/features/invitation/presentation/pages/invitation_page.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_category.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#569: a guest's invitation, from the in-app notice or the email link.

class _MockApi extends Mock implements ApiService {}

/// Someone who isn't signed in: a guest opening the email's link.
class _SignedOut extends AuthController {
  @override
  AuthState build() => const AuthState();
}

Map<String, dynamic> _json({
  String status = 'pending',
  bool cancelled = false,
  String? address,
  bool hasAccount = false,
  String? inviteEmail = 'g***@yopmail.com',
  List<Map<String, Object?>>? doorTeam,
}) =>
    {
      'success': true,
      'data': {
        'event': {
          'name': 'Beach Sunset Party',
          'startAt': '2026-12-13T08:00:00.000Z',
          'city': 'Makati',
          'placeName': 'Garden Hall',
          'photoUrl': null,
          'category': 'social',
        },
        'hostFirstName': 'Rina',
        'guestFirstName': 'Gavi',
        'status': status,
        'eventCancelled': cancelled,
        'hasAccount': hasAccount,
        'inviteEmail': inviteEmail,
        'address': address,
        if (doorTeam != null) 'doorTeam': doorTeam,
      },
    };

const _byToken = InvitationSource.token('tok');
const _byGuest = InvitationSource.guest('g1');

void main() {
  group('Invitation.tryParse', () {
    test('reads the API invitation', () {
      final i = Invitation.tryParse(_json(status: 'accepted')['data'])!;
      expect(i.eventName, 'Beach Sunset Party');
      expect(i.status, InvitationStatus.accepted);
      expect(i.hostFirstName, 'Rina');
      expect(i.placeName, 'Garden Hall');
      expect(i.address.line, isNull);
    });

    test('is null for anything that is not an invitation', () {
      expect(Invitation.tryParse(null), isNull);
      expect(Invitation.tryParse({'status': 'pending'}), isNull);
      expect(
        Invitation.tryParse({
          'event': {'startAt': '2026-12-13T08:00:00.000Z'},
          'status': 'maybe',
        }),
        isNull,
      );
    });
  });

  group('InvitationRepository', () {
    late _MockApi api;
    late InvitationRepository repo;
    setUp(() {
      api = _MockApi();
      repo = InvitationRepository(api);
    });

    test('reads by the link, or by the guest id', () async {
      when(() => api.get(any())).thenAnswer((_) async => _json());
      await repo.load(_byToken);
      verify(() => api.get('/invitations/tok')).called(1);
      await repo.load(_byGuest);
      verify(() => api.get('/bookings/attendees/g1/invitation')).called(1);
    });

    test('answers by the link and gets the whole invitation back', () async {
      when(() => api.patch(any(), any()))
          .thenAnswer((_) async => _json(status: 'accepted'));
      final i = await repo.answer(_byToken, accept: true);
      verify(
        () => api.patch('/invitations/tok/respond', {'status': 'accepted'}),
      ).called(1);
      expect(i.status, InvitationStatus.accepted);
    });

    test('answers by the guest id, then reads what it now says', () async {
      when(() => api.patch(any(), any())).thenAnswer((_) async => {'x': 1});
      when(() => api.get(any()))
          .thenAnswer((_) async => _json(status: 'declined'));
      final i = await repo.answer(_byGuest, accept: false);
      verify(
        () => api.patch(
          '/bookings/attendees/g1/respond',
          {'status': 'declined'},
        ),
      ).called(1);
      verify(() => api.get('/bookings/attendees/g1/invitation')).called(1);
      expect(i.status, InvitationStatus.declined);
    });

    test('refuses a body that is not an invitation', () async {
      when(() => api.get(any())).thenAnswer((_) async => {'data': 1});
      expect(() => repo.load(_byToken), throwsFormatException);
    });
  });

  group('the in-app notice', () {
    test('opens the invitation by the guest id it holds', () {
      final note = UserNotification.fromJson(const {
        'id': 'n1',
        'type': 'BOOKING_INVITATION',
        'title': "You're invited",
        'message': 'Rina invited you',
        'createdAt': '2026-12-07T01:00:00.000Z',
        'isRead': false,
        'metadata': {'bookingId': 'b1', 'attendeeId': 'g1'},
      });
      expect(note.link, '/invitation/g1');
      expect(notificationRoute(note.link), '/invitation/g1');
    });

    test('"checked you in" opens the booking, under the Bookings tab', () {
      final note = UserNotification.fromJson(const {
        'id': 'n2',
        'type': 'BOOKING_CHECKED_IN',
        'title': "You're checked in",
        'message': 'Rina checked you in at Beach Sunset Party.',
        'createdAt': '2026-12-13T08:05:00.000Z',
        'isRead': false,
        'metadata': {'bookingId': 'b1', 'link': '/booking/b1'},
      });
      expect(note.category, NotificationCategory.bookings);
      expect(notificationRoute(note.link), RouteNames.tickets);
    });

    test('a notice without a guest id opens nothing', () {
      final note = UserNotification.fromJson(const {
        'id': 'n1',
        'type': 'BOOKING_INVITATION',
        'title': 't',
        'message': 'm',
        'createdAt': '2026-12-07T01:00:00.000Z',
        'isRead': false,
        'metadata': {'bookingId': 'b1'},
      });
      expect(note.link, isNull);
    });
  });

  group('InvitationPage', () {
    late _MockApi api;
    setUp(() => api = _MockApi());

    Future<void> open(
      WidgetTester tester, {
      InvitationSource source = _byToken,
      VoidCallback? onAnswered,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            apiServiceProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(_SignedOut.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InvitationPage(source: source, onAnswered: onAnswered),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a pending invitation asks, and answering shows the stamp',
        (tester) async {
      var answered = 0;
      when(() => api.get(any())).thenAnswer((_) async => _json());
      when(() => api.patch(any(), any())).thenAnswer(
        (_) async => _json(status: 'accepted', address: '12 Sample St'),
      );
      await open(tester, onAnswered: () => answered++);

      expect(find.text('Rina invited you'), findsOneWidget);
      expect(find.text('Beach Sunset Party'), findsOneWidget);
      expect(find.text('NOT GOING'), findsNothing);

      // The server now says yes: the refetch after the answer shows it.
      when(() => api.get(any())).thenAnswer(
        (_) async => _json(status: 'accepted', address: '12 Sample St'),
      );
      await tester.tap(find.text("I'm going"));
      await tester.pumpAndSettle();

      verify(
        () => api.patch('/invitations/tok/respond', {'status': 'accepted'}),
      ).called(1);
      expect(answered, 1);
      expect(find.text("You're going"), findsOneWidget);
      expect(find.text('GOING'), findsOneWidget);
      expect(find.textContaining('12 Sample St'), findsOneWidget);
    });

    testWidgets('shows who runs the door, and nothing when nobody is sent',
        (tester) async {
      when(() => api.get(any())).thenAnswer(
        (_) async => _json(
          doorTeam: [
            {'name': 'Rina Cruz', 'photo': null, 'role': 'owner'},
            {'name': 'Mara Lim', 'photo': null, 'role': 'check_in_helper'},
          ],
        ),
      );
      await open(tester);

      expect(find.text('Who runs the door'), findsOneWidget);
      expect(find.text('Rina Cruz'), findsOneWidget);
      expect(find.text('Host'), findsOneWidget);
      expect(find.text('Mara Lim'), findsOneWidget);
      expect(find.text('Door helper'), findsOneWidget);
    });

    testWidgets('has no door team section when the list is empty',
        (tester) async {
      when(() => api.get(any())).thenAnswer((_) async => _json(doorTeam: []));
      await open(tester);

      expect(find.text('Who runs the door'), findsNothing);
    });

    testWidgets('an answered invitation shows the answer and lets them change',
        (tester) async {
      when(() => api.get(any()))
          .thenAnswer((_) async => _json(status: 'declined'));
      await open(tester, source: _byGuest);

      expect(find.text('We let Rina know'), findsOneWidget);
      expect(find.text('NOT GOING'), findsOneWidget);
      expect(find.text("I'm going after all"), findsOneWidget);
      expect(find.text("I'm going"), findsNothing);
    });

    testWidgets(
        'comes back from the background with what was answered elsewhere',
        (tester) async {
      when(() => api.get(any())).thenAnswer((_) async => _json());
      await open(tester);
      expect(find.text("I'm going"), findsOneWidget);

      // The guest answered in Gmail while the app was in the background.
      when(() => api.get(any())).thenAnswer(
        (_) async => _json(status: 'accepted', address: '12 Sample St'),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text("I'm going"), findsNothing);
      expect(find.text("You're going"), findsOneWidget);
    });

    testWidgets(
        'says plainly when the link no longer works, or the event began',
        (tester) async {
      when(() => api.get(any()))
          .thenThrow(const ServerException('nope', statusCode: 404));
      await open(tester);
      expect(find.textContaining("doesn't work any more"), findsOneWidget);

      when(() => api.get(any()))
          .thenThrow(const ServerException('started', statusCode: 409));
      await open(tester, source: _byGuest);
      expect(find.textContaining('already started'), findsOneWidget);
    });

    testWidgets('a started event still shows who runs the door',
        (tester) async {
      when(() => api.get(any())).thenThrow(
        const ServerException(
          'started',
          statusCode: 409,
          body: {
            'code': 'INVITATION_CLOSED',
            'doorTeam': [
              {'name': 'Rina Cruz', 'photo': null, 'role': 'owner'},
            ],
          },
        ),
      );
      await open(tester);

      expect(find.textContaining('already started'), findsOneWidget);
      expect(find.text('Who runs the door'), findsOneWidget);
      expect(find.text('Rina Cruz'), findsOneWidget);
      expect(find.text("I'm going"), findsNothing);
    });

    testWidgets('a cancelled event says so', (tester) async {
      when(() => api.get(any()))
          .thenAnswer((_) async => _json(cancelled: true));
      await open(tester);
      expect(find.text('This event was cancelled.'), findsOneWidget);
    });

    testWidgets('a failed answer says so and can be tried again',
        (tester) async {
      when(() => api.get(any())).thenAnswer((_) async => _json());
      when(() => api.patch(any(), any())).thenThrow(const NetworkException());
      await open(tester);
      await tester.tap(find.text("I'm going"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text("Couldn't send your answer. Try again."),
        findsOneWidget,
      );
      // Still asking: nothing was recorded.
      expect(find.text("I'm going"), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
