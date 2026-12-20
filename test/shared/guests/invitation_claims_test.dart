import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#733: who may use a guest's invitation, the booker's side (api#840).

class _MockApi extends Mock implements ApiService {}

const _claims = '/bookings/b1/invitation-claims';

Map<String, Object?> _waiting({bool none = false}) => {
      'data': [
        if (!none)
          {
            'id': 'c1',
            'attendeeId': 'g1',
            'guestName': 'Ana Cruz',
            'requester': {
              'name': 'Maria Santos',
              'photo': null,
              'email': 'm***@x.io',
            },
          },
      ],
    };

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.get('/bookings/b1')).thenAnswer(
      (_) async => {
        'data': {
          'id': 'b1',
          'userId': 'me',
          'guestCount': 5,
          'status': 'confirmed',
          'isGuestListLocked': true,
          'startAt': '2099-01-01T00:00:00.000Z',
          'attendees': <Object>[],
        },
      },
    );
    when(() => api.get(_claims)).thenAnswer((_) async => _waiting());
    when(() => api.patch(any(), any())).thenAnswer((_) async => null);
  });

  Future<void> open(WidgetTester tester, {String as = 'me'}) async {
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestsRepositoryProvider.overrideWithValue(GuestsRepository(api, as)),
          currentUserIdProvider.overrideWithValue(as),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BookingGuestsPage(bookingId: 'b1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  for (final (button, decision) in [
    ('Approve', 'approved'),
    ('Decline', 'declined'),
  ]) {
    testWidgets('$button sends it once, and the request goes away',
        (tester) async {
      await open(tester);
      expect(find.text('Is this Ana Cruz?'), findsOneWidget);
      expect(find.textContaining('Maria Santos (m***@x.io)'), findsOneWidget);
      when(() => api.get(_claims))
          .thenAnswer((_) async => _waiting(none: true));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      verify(
        () => api.patch(
          '/bookings/invitation-claims/c1',
          {'decision': decision},
        ),
      ).called(1);
      expect(find.text('Is this Ana Cruz?'), findsNothing);
      await close(tester);
    });
  }

  testWidgets('says why when it was answered already, and reads again',
      (tester) async {
    await open(tester);
    when(() => api.patch(any(), any())).thenThrow(
      const ServerException(
        'This request was already answered.',
        statusCode: 409,
      ),
    );
    when(() => api.get(_claims)).thenAnswer((_) async => _waiting(none: true));
    await tester.tap(find.text('Approve'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('This request was already answered.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Is this Ana Cruz?'), findsNothing);
    await close(tester);
  });

  testWidgets('a new request shows while the list is open', (tester) async {
    when(() => api.get(_claims)).thenAnswer((_) async => _waiting(none: true));
    await open(tester);
    when(() => api.get(_claims)).thenAnswer((_) async => _waiting());
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Is this Ana Cruz?'), findsOneWidget);
    await close(tester);
  });

  testWidgets('nothing on an API without it, or for anyone else',
      (tester) async {
    when(() => api.get(_claims))
        .thenThrow(const ServerException('nope', statusCode: 404));
    await open(tester);
    expect(find.text('Approve'), findsNothing);
    await close(tester);

    clearInteractions(api);
    await open(tester, as: 'host');
    verifyNever(() => api.get(_claims));
    await close(tester);
  });

  test("a request opens the guest list, the host's yes the invitation", () {
    String? link(String type) => UserNotification.fromJson({
          'id': 'n',
          'type': type,
          'createdAt': '2026-12-20T00:00:00.000Z',
          'metadata': const {'bookingId': 'b1', 'attendeeId': 'g1'},
        }).link;
    expect(
      notificationRoute(link('BOOKING_INVITATION_CLAIM')),
      '/booking-guests/b1',
    );
    expect(link('BOOKING_INVITATION_CLAIM_APPROVED'), '/invitation/g1');
    expect(link('BOOKING_INVITATION_CLAIM_DECLINED'), isNull);
  });
}
