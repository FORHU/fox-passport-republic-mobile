import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#569: the booker sends a guest's invitation again.

class _MockRepo extends Mock implements GuestsRepository {}

class _MockApi extends Mock implements ApiService {}

final _sent = DateTime(2026, 12, 4, 9);

Guest _guest(
  String id,
  String first, {
  DateTime? invitedAt,
  GuestAnswer answer = GuestAnswer.pending,
}) =>
    Guest(
      id: id,
      firstName: first,
      lastName: 'Santos',
      email: '$id@example.com',
      invitedAt: invitedAt,
      answer: answer,
    );

void main() {
  group('Guest', () {
    test('reads when the invitation went, and who can be sent it again', () {
      final invited = Guest.fromJson(const {
        'id': 'a1',
        'firstName': 'Mika',
        'lastName': 'Santos',
        'inviteStatus': 'pending',
        'invitedAt': '2026-12-04T09:00:00.000Z',
      });
      expect(invited.invitedAt, isNotNull);
      expect(invited.awaitsAnswer, isTrue);

      // Answered, or never invited: nothing to send again.
      expect(
        _guest('a2', 'Jo', answer: GuestAnswer.accepted).awaitsAnswer,
        isFalse,
      );
      expect(_guest('a3', 'Ana').awaitsAnswer, isFalse);
      expect(
        _guest('a4', 'Lee', invitedAt: _sent, answer: GuestAnswer.declined)
            .awaitsAnswer,
        isFalse,
      );
    });
  });

  test('GuestsRepository.resend asks the API for a new link by guest id',
      () async {
    final api = _MockApi();
    when(() => api.post(any())).thenAnswer((_) async => {'success': true});
    await GuestsRepository(api, 'me').resend('a1');
    verify(() => api.post('/bookings/attendees/a1/invitation/resend'))
        .called(1);
  });

  group("the booker's guest list", () {
    late _MockRepo repo;
    var fetches = 0;

    void serve(List<Guest> guests) => when(() => repo.fetch('b1')).thenAnswer(
          (_) async {
            fetches++;
            return BookingGuests(
              guests: guests,
              capacity: 5,
              locked: true,
              isMine: true,
            );
          },
        );

    setUp(() {
      repo = _MockRepo();
      fetches = 0;
    });

    Future<void> open(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            guestsRepositoryProvider.overrideWithValue(repo),
            currentUserIdProvider.overrideWithValue('me'),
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

    testWidgets(
        'says where each invited guest stands, and only a waiting one '
        'can be sent again', (tester) async {
      serve([
        _guest('a1', 'Mika', invitedAt: _sent),
        _guest('a2', 'Jo', invitedAt: _sent, answer: GuestAnswer.accepted),
        _guest('a3', 'Lee', invitedAt: _sent, answer: GuestAnswer.declined),
        _guest('a4', 'Ana'),
      ]);
      await open(tester);

      expect(find.text('Waiting for an answer'), findsOneWidget);
      expect(find.text('Coming'), findsOneWidget);
      expect(find.text('Not coming'), findsOneWidget);
      // One button: Mika's. Jo and Lee answered; Ana was never invited.
      expect(find.text('Send again'), findsOneWidget);
    });

    testWidgets('sends the invitation again, says so, and reloads the list',
        (tester) async {
      serve([_guest('a1', 'Mika', invitedAt: _sent)]);
      when(() => repo.resend('a1')).thenAnswer((_) async {});
      await open(tester);
      expect(fetches, 1);

      await tester.tap(find.text('Send again'));
      await tester.pumpAndSettle();

      verify(() => repo.resend('a1')).called(1);
      expect(find.text('Invitation sent again to Mika'), findsOneWidget);
      expect(fetches, 2);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('says why when it could not', (tester) async {
      serve([_guest('a1', 'Mika', invitedAt: _sent)]);
      when(() => repo.resend('a1')).thenThrow(StateError('offline'));
      await open(tester);
      await tester.tap(find.text('Send again'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't send it again. Try again."), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      when(() => repo.resend('a1')).thenThrow(
        const ServerException('This guest was removed.', statusCode: 404),
      );
      await tester.tap(find.text('Send again'));
      await tester.pumpAndSettle();
      expect(find.text('This guest was removed.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
