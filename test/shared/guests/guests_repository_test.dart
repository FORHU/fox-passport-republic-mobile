import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockRepo extends Mock implements GuestsRepository {}

const _mika = Guest(
  firstName: 'Mika',
  lastName: 'Santos',
  email: 'mika@example.com',
);
const _jo = Guest(firstName: 'Jo', lastName: 'Reyes');

Map<String, dynamic> _booking({
  List<Map<String, dynamic>> attendees = const [],
  bool locked = false,
  String userId = 'me',
}) =>
    {
      'success': true,
      'data': {
        'id': 'b1',
        'userId': userId,
        'guestCount': 3,
        'isGuestListLocked': locked,
        'attendees': attendees,
      },
    };

void main() {
  group('GuestsRepository', () {
    late _MockApi api;
    late GuestsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = GuestsRepository(api, 'me');
      when(() => api.put(any(), any())).thenAnswer((_) async => null);
      when(() => api.post(any(), any())).thenAnswer((_) async => null);
      when(() => api.delete(any())).thenAnswer((_) async => null);
    });

    test('reads the list, who booked, and whether it is closed', () async {
      when(() => api.get('/bookings/b1')).thenAnswer(
        (_) async => _booking(
          attendees: [
            {
              'id': 'a1',
              'firstName': 'Mika',
              'lastName': 'Santos',
              'email': null,
            },
          ],
        ),
      );
      final list = await repo.fetch('b1');
      expect(list.guests.single.name, 'Mika Santos');
      expect(list.guests.single.email, isNull);
      expect(list.capacity, 3);
      expect(list.canEdit, isTrue);
    });

    test("someone else's booking and a closed list can't be changed", () async {
      when(() => api.get('/bookings/b1'))
          .thenAnswer((_) async => _booking(userId: 'other'));
      expect((await repo.fetch('b1')).canEdit, isFalse);

      when(() => api.get('/bookings/b1'))
          .thenAnswer((_) async => _booking(locked: true));
      final closed = await repo.fetch('b1');
      expect(closed.isMine, isTrue);
      expect(closed.canEdit, isFalse);
    });

    test('a booking with nobody signed in is nobody’s', () async {
      when(() => api.get('/bookings/b1')).thenAnswer((_) async => _booking());
      expect((await GuestsRepository(api, null).fetch('b1')).isMine, isFalse);
    });

    test('adds and removes one guest, leaving out an empty email', () async {
      await repo.add('b1', _jo);
      verify(
        () => api.post('/bookings/b1/attendees', {
          'firstName': 'Jo',
          'lastName': 'Reyes',
        }),
      ).called(1);
      await repo.remove('a1');
      verify(() => api.delete('/bookings/attendees/a1')).called(1);
    });

    test('sends the whole list first, without reading it', () async {
      await repo.addAll('b1', [_mika, _jo]);
      verify(
        () => api.put('/bookings/b1/attendees', {
          'attendees': [_mika.toJson(), _jo.toJson()],
        }),
      ).called(1);
      verifyNever(() => api.get(any()));
    });

    test('a retry sends only what the server does not have', () async {
      when(() => api.get('/bookings/b1')).thenAnswer(
        (_) async => _booking(
          attendees: [
            {'id': 'a1', ..._mika.toJson()},
          ],
        ),
      );
      await repo.addAll('b1', [_mika, _jo], retry: true);
      verify(
        () => api.put('/bookings/b1/attendees', {
          'attendees': [_jo.toJson()],
        }),
      ).called(1);

      await repo.addAll('b1', [_mika], retry: true);
      verifyNever(() => api.put(any(), any()));
    });
  });

  test('two guests with the same name are two entries', () {
    expect(guestsNotIn([_jo], [_jo, _jo]), [_jo]);
    expect(
      guestsNotIn(
        [const Guest(id: 'a', firstName: ' JO ', lastName: 'reyes')],
        [_jo],
      ),
      isEmpty,
    );
  });

  group('unsaved guests', () {
    late _MockRepo repo;
    late ProviderContainer container;

    setUpAll(() => registerFallbackValue(<Guest>[]));

    setUp(() {
      repo = _MockRepo();
      container = ProviderContainer(
        retry: (_, __) => null,
        overrides: [
          guestsRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue('me'),
        ],
      );
      addTearDown(container.dispose);
    });

    void answer(Future<void> Function() result, {bool retry = false}) => when(
          () => repo.addAll('b1', any(), retry: retry),
        ).thenAnswer((_) => result());

    test('are forgotten once saved', () async {
      final done = Completer<void>();
      answer(() => done.future);
      final saving =
          container.read(unsavedGuestsProvider.notifier).save('b1', [_mika]);
      expect(container.read(unsavedGuestsProvider)['b1']!.saving, isTrue);
      done.complete();
      await saving;
      expect(container.read(unsavedGuestsProvider), isEmpty);
    });

    test('are kept when saving fails, and can be tried again', () async {
      answer(() async => throw const NetworkException());
      final unsaved = container.read(unsavedGuestsProvider.notifier);
      await unsaved.save('b1', [_mika, _jo]);
      final kept = container.read(unsavedGuestsProvider)['b1']!;
      expect(kept.guests, [_mika, _jo]);
      expect(kept.saving, isFalse);
      expect(kept.message, 'No internet connection');

      answer(() async {}, retry: true);
      await unsaved.retry('b1');
      verify(() => repo.addAll('b1', [_mika, _jo], retry: true)).called(1);
      expect(container.read(unsavedGuestsProvider), isEmpty);
    });

    test('an empty list saves nothing', () async {
      await container.read(unsavedGuestsProvider.notifier).save('b1', const []);
      verifyNever(() => repo.addAll(any(), any()));
      expect(container.read(unsavedGuestsProvider), isEmpty);
    });
  });
}
