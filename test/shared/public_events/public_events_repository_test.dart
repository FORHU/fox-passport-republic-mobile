import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

Map<String, dynamic> _event({
  String id = 'b1',
  int spots = 3,
  bool joined = false,
}) =>
    {
      'id': id,
      'name': 'Rooftop party',
      'description': 'Come along',
      'startAt': '2026-12-19T10:00:00.000Z',
      'endAt': '2026-12-19T16:00:00.000Z',
      'placeName': 'Public hall',
      'city': 'Cebu City',
      'spotsLeft': spots,
      'hostFirstName': 'Olga',
      if (joined) ...{
        'joined': true,
        'ticketCode': 'TKT-ABCD1234',
        'address': '7 Secret Street',
      },
    };

void main() {
  late _MockApi api;
  late PublicEventsRepository repo;

  setUp(() {
    api = _MockApi();
    repo = PublicEventsRepository(api);
  });

  test('lists the free events, up to a page of 50', () async {
    when(() => api.get('/bookings/public', query: {'limit': 50})).thenAnswer(
      (_) async => {
        'data': [_event(), _event(id: 'b2', spots: 1)],
      },
    );
    final events = await repo.list();
    expect(events.map((e) => e.id), ['b1', 'b2']);
    final first = events.first;
    expect(first.name, 'Rooftop party');
    expect(first.where, 'Public hall, Cebu City');
    expect(first.spotsLeft, 3);
    expect(first.joined, isFalse);
    expect(first.address, isNull);
    expect(first.startAt.isUtc, isFalse);
  });

  test('refuses a list that is not a list', () async {
    when(() => api.get(any(), query: any(named: 'query')))
        .thenAnswer((_) async => {'data': 'nope'});
    expect(repo.list(), throwsFormatException);
  });

  test('reads one event, joins it and leaves it', () async {
    when(() => api.get('/bookings/public/b1'))
        .thenAnswer((_) async => {'data': _event()});
    when(() => api.post('/bookings/public/b1/join'))
        .thenAnswer((_) async => {'data': _event(spots: 2, joined: true)});
    when(() => api.delete('/bookings/public/b1/join'))
        .thenAnswer((_) async => null);

    expect((await repo.find('b1')).joined, isFalse);
    final joined = await repo.join('b1');
    expect(joined.joined, isTrue);
    expect(joined.ticketCode, 'TKT-ABCD1234');
    expect(joined.address, '7 Secret Street');
    expect(joined.spotsLeft, 2);
    await repo.leave('b1');
    verify(() => api.delete('/bookings/public/b1/join')).called(1);
  });

  group('providers', () {
    ProviderContainer container({required bool on}) {
      final c = ProviderContainer(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          publicEventsEnabledProvider.overrideWithValue(on),
          currentUserIdProvider.overrideWithValue('me'),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('the list is empty, with no call, while public events are off',
        () async {
      final events = await container(on: false).read(
        publicEventsProvider.future,
      );
      expect(events, isEmpty);
      verifyNever(() => api.get(any(), query: any(named: 'query')));
    });

    test("joining gives the server's refusal as the message", () async {
      when(() => api.post('/bookings/public/b1/join')).thenThrow(
        const ServerException('This event is full.', statusCode: 409),
      );
      when(() => api.get(any(), query: any(named: 'query')))
          .thenAnswer((_) async => {'data': <Object>[]});
      final result =
          await container(on: true).read(publicEventActionsProvider).join('b1');
      expect(result.event, isNull);
      expect(result.error, 'This event is full.');
    });

    test('leaving gives null when it worked', () async {
      when(() => api.delete('/bookings/public/b1/join'))
          .thenAnswer((_) async => null);
      expect(
        await container(on: true).read(publicEventActionsProvider).leave('b1'),
        isNull,
      );
    });
  });
}
