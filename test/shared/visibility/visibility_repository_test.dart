import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockRepo extends Mock implements VisibilityRepository {}

const _public = EventVisibility(
  isPublic: true,
  name: ' Rooftop night ',
  description: ' Songs ',
  openSpots: 2,
);

void main() {
  test('sends what people would see, or only that it is private', () async {
    final api = _MockApi();
    when(() => api.put(any(), any())).thenAnswer((_) async => null);
    final repo = VisibilityRepository(api);
    await repo.save('b1', _public);
    await repo.save('b1', _public.copyWith(isPublic: false));
    verifyInOrder([
      () => api.put('/bookings/b1/visibility', {
            'visibility': 'public',
            'name': 'Rooftop night',
            'description': 'Songs',
            'openSpots': 2,
          }),
      () => api.put('/bookings/b1/visibility', {'visibility': 'private'}),
    ]);
  });

  test('a public event needs a name, a description and spots that fit', () {
    expect(_public.fits(2), isTrue);
    expect(_public.fits(1), isFalse);
    expect(_public.copyWith(name: ' a ').fits(2), isFalse);
    expect(_public.copyWith(description: '  ').fits(2), isFalse);
    expect(_public.copyWith(openSpots: 0).fits(2), isFalse);
    expect(const EventVisibility().fits(0), isTrue);
  });

  test('public events are off by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(publicEventsEnabledProvider), isFalse);
  });

  group('an unsaved choice', () {
    late _MockRepo repo;
    late ProviderContainer container;

    setUpAll(() => registerFallbackValue(_public));
    setUp(() {
      repo = _MockRepo();
      container = ProviderContainer(
        retry: (_, __) => null,
        overrides: [
          visibilityRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue('me'),
        ],
      );
      addTearDown(container.dispose);
    });

    test('is kept when saving fails, and can be tried again', () async {
      when(() => repo.save('b1', _public)).thenThrow(const NetworkException());
      final unsaved = container.read(unsavedVisibilityProvider.notifier);
      await unsaved.save('b1', _public);
      final kept = container.read(unsavedVisibilityProvider)['b1']!;
      expect(kept.visibility, _public);
      expect(kept.saving, isFalse);
      expect(kept.message, 'No internet connection');

      when(() => repo.save('b1', _public)).thenAnswer((_) async {});
      await unsaved.retry('b1');
      expect(container.read(unsavedVisibilityProvider), isEmpty);
    });

    test('private is not sent: a booking already is', () async {
      await container
          .read(unsavedVisibilityProvider.notifier)
          .save('b1', const EventVisibility());
      verifyNever(() => repo.save(any(), any()));
    });
  });
}
