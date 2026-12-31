import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/venue_detail.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/venue_studio_controller.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements SpacesRepository {}

class _FakeLocator implements DeviceLocator {
  LocateResult result =
      const LocateResult(LocateOutcome.ok, lat: 14.6, lng: 121);
  DevicePlace place = const DevicePlace(city: 'Quezon City', countryCode: 'PH');

  @override
  Future<LocateResult> locate({bool prompt = true}) async => result;

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async => place;
}

class _FakePicker implements PhotoPicker {
  @override
  Future<PickedPhoto?> pick() async =>
      PickedPhoto(bytes: Uint8List.fromList([1]), name: 'a.jpg');
}

/// Hands back [photos] when asked for several, and notes the limit it got.
class _FakeMultiPicker implements PhotoPicker, MultiPhotoPicker {
  _FakeMultiPicker(this.photos);

  final List<PickedPhoto> photos;
  int? limit;

  @override
  Future<PickedPhoto?> pick() async => photos.first;

  @override
  Future<List<PickedPhoto>> pickMany({required int limit}) async {
    this.limit = limit;
    return photos.take(limit).toList();
  }
}

const GeoPoint _pin = (lat: 14.5995, lng: 120.9842);

const _ready = VenueDraft(
  name: 'Sky Hall',
  category: 'indoor',
  description: 'A hall',
  capacity: 100,
  address: '1 Main St',
  city: 'Manila',
  state: 'Metro Manila',
  district: 'Ermita',
  country: 'Philippines',
  center: _pin,
  photos: [VenuePhoto(fileId: 'f1', url: 'https://x.test/a.png')],
  price: 5000,
);

void main() {
  late _MockRepo repo;
  late _FakeLocator locator;

  setUpAll(() {
    registerFallbackValue(const VenueDraft());
    registerFallbackValue(PickedPhoto(bytes: Uint8List(0), name: ''));
  });

  setUp(() {
    repo = _MockRepo();
    when(() => repo.neighbourBoundaries(excludeId: any(named: 'excludeId')))
        .thenAnswer((_) async => const []);
    when(() => repo.cancellationPolicies()).thenAnswer((_) async => const []);
    locator = _FakeLocator();
    when(() => repo.countries()).thenAnswer(
      (_) async => const [
        PlaceOption(code: 'PH', name: 'Philippines'),
        PlaceOption(code: 'US', name: 'United States'),
      ],
    );
    when(() => repo.states('PH')).thenAnswer(
      (_) async => const [PlaceOption(code: 'NCR', name: 'Metro Manila')],
    );
    when(() => repo.states('US')).thenAnswer((_) async => const []);
    when(() => repo.cities('PH', stateCode: 'NCR'))
        .thenAnswer((_) async => ['Manila', 'Quezon City']);
    when(() => repo.cities('US')).thenAnswer((_) async => ['Austin']);
  });

  ProviderContainer container(String? venueId) {
    final c = ProviderContainer(
      overrides: [
        spacesRepositoryProvider.overrideWithValue(repo),
        photoPickerProvider.overrideWithValue(_FakePicker()),
        deviceLocatorProvider.overrideWithValue(locator),
      ],
    );
    addTearDown(c.dispose);
    // Kept alive, as the screen would, so the controller survives the test.
    c.listen(venueStudioProvider(venueId), (_, __) {});
    return c;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('the studio controller', () {
    test('starts empty for a new venue and cannot be submitted', () async {
      final c = container(null);
      await settle();

      final state = c.read(venueStudioProvider(null));
      expect(state.loading, isFalse);
      expect(state.canSubmit, isFalse);
      expect(state.step, StudioStep.basics);
    });

    test('leaving the screen while a venue loads does not crash', () async {
      final loaded = Completer<VenueDetail>();
      when(() => repo.venueDetail('v1')).thenAnswer((_) => loaded.future);
      final c = container('v1');
      await settle();

      // The host backs out before the answer arrives.
      c.dispose();
      loaded.complete(
        const VenueDetail(id: 'v1', status: 'available', draft: _ready),
      );
      await settle();
      await settle();
    });

    test('steps forward and back, and not past either end', () async {
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..back()
        ..next()
        ..next();
      expect(c.read(venueStudioProvider(null)).step, StudioStep.media);

      for (var i = 0; i < 10; i++) {
        studio.next();
      }
      expect(c.read(venueStudioProvider(null)).step, StudioStep.review);
    });

    test('Next stops on a step that lacks something, and says so', () async {
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier)..next();

      var state = c.read(venueStudioProvider(null));
      expect(state.step, StudioStep.basics);
      expect(state.showErrors, isTrue);
      expect(
        state.missingIn(StudioStep.basics),
        ['name', 'category', 'description', 'capacity'],
      );

      // Filling the step in lets it go on, with the flags cleared.
      studio
        ..edit(
          (d) => d.copyWith(
            name: 'Sky Hall',
            category: 'indoor',
            description: 'A hall',
            capacity: 100,
          ),
        )
        ..next();
      state = c.read(venueStudioProvider(null));
      expect(state.step, StudioStep.location);
      expect(state.showErrors, isFalse);
    });

    test('the header cannot jump past an incomplete step, but back is free',
        () async {
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier)
        ..goTo(StudioStep.offer);
      expect(c.read(venueStudioProvider(null)).step, StudioStep.basics);

      studio
        ..edit((_) => _ready)
        ..goTo(StudioStep.offer);
      expect(c.read(venueStudioProvider(null)).step, StudioStep.offer);

      studio.goTo(StudioStep.basics);
      expect(c.read(venueStudioProvider(null)).step, StudioStep.basics);
      expect(c.read(venueStudioProvider(null)).showErrors, isFalse);
    });

    test('loads a saved venue to edit, remembering that it is live', () async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async => const VenueDetail(
          id: 'v1',
          status: 'available',
          draft: _ready,
        ),
      );
      final c = container('v1');
      expect(c.read(venueStudioProvider('v1')).loading, isTrue);
      await settle();

      final state = c.read(venueStudioProvider('v1'));
      expect(state.loading, isFalse);
      expect(state.live, isTrue);
      expect(state.draft.name, 'Sky Hall');
    });

    test('says so when the venue cannot be loaded', () async {
      when(() => repo.venueDetail('v1')).thenThrow(Exception('down'));
      final c = container('v1');
      await settle();

      final s = c.read(venueStudioProvider('v1'));
      expect(s.loadFailed, isTrue);
    });

    test('a photo that uploads is added; five is the most', () async {
      when(() => repo.uploadVenuePhoto(any())).thenAnswer(
        (_) async => const VenuePhoto(fileId: 'f2', url: 'https://x.test/2'),
      );
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);
      final photo = PickedPhoto(bytes: Uint8List(1), name: 'a.jpg');

      for (var i = 0; i < 7; i++) {
        await studio.addPhoto(photo);
      }

      expect(c.read(venueStudioProvider(null)).draft.photos, hasLength(5));
      verify(() => repo.uploadVenuePhoto(any())).called(5);
    });

    // mobile#499: several photos picked at once.
    group('several photos at once', () {
      var n = 0;
      PickedPhoto named(String name) =>
          PickedPhoto(bytes: Uint8List(1), name: name);

      setUp(() {
        n = 0;
        when(() => repo.uploadVenuePhoto(any())).thenAnswer((inv) async {
          final p = inv.positionalArguments.first as PickedPhoto;
          if (p.name.startsWith('bad')) {
            throw const ServerException('Too big');
          }
          n++;
          return VenuePhoto(fileId: p.name, url: 'https://x.test/$n');
        });
      });

      test('all go in, in the order picked, the first the cover', () async {
        final c = container(null);
        await c
            .read(venueStudioProvider(null).notifier)
            .addPhotos([named('a'), named('b'), named('c')]);

        final s = c.read(venueStudioProvider(null));
        expect(s.draft.photos.map((p) => p.fileId), ['a', 'b', 'c']);
        expect(s.uploading, isFalse);
        expect(s.pendingPhotos, isEmpty);
        expect(s.error, isNull);
      });

      test('only as many as there is room for, keeping the ones there',
          () async {
        final c = container(null);
        final studio = c.read(venueStudioProvider(null).notifier)
          ..edit(
            (d) => d.copyWith(
              photos: [
                for (final id in ['x1', 'x2', 'x3', 'x4'])
                  VenuePhoto(fileId: id, url: 'https://x.test/$id'),
              ],
            ),
          );
        expect(studio.photoRoom, 1);

        await studio.addPhotos([named('a'), named('b'), named('c')]);

        final s = c.read(venueStudioProvider(null));
        expect(
          s.draft.photos.map((p) => p.fileId),
          ['x1', 'x2', 'x3', 'x4', 'a'],
        );
        verify(() => repo.uploadVenuePhoto(any())).called(1);
        expect(studio.photoRoom, 0);
      });

      test('one that fails is left out and said; the rest still go in',
          () async {
        final c = container(null);
        await c
            .read(venueStudioProvider(null).notifier)
            .addPhotos([named('a'), named('bad1'), named('c')]);

        final s = c.read(venueStudioProvider(null));
        expect(s.draft.photos.map((p) => p.fileId), ['a', 'c']);
        expect(s.error, 'photo');
        expect(s.errorDetail, 'Too big');
        expect(s.failedPhotos, 1);
        expect(s.uploading, isFalse);
      });

      test('says how many did not upload', () async {
        final c = container(null);
        await c
            .read(venueStudioProvider(null).notifier)
            .addPhotos([named('bad1'), named('a'), named('bad2')]);

        final s = c.read(venueStudioProvider(null));
        expect(s.draft.photos.map((p) => p.fileId), ['a']);
        expect(s.failedPhotos, 2);
      });
    });

    test('a photo that fails to upload leaves the draft as it was', () async {
      when(() => repo.uploadVenuePhoto(any())).thenThrow(Exception('no'));
      final c = container(null);

      await c
          .read(venueStudioProvider(null).notifier)
          .addPhoto(PickedPhoto(bytes: Uint8List(1), name: 'a.jpg'));

      final state = c.read(venueStudioProvider(null));
      expect(state.draft.photos, isEmpty);
      expect(state.error, 'photo');
      expect(state.uploading, isFalse);
    });

    // mobile#498: venues no longer draw an area, so one beside another is not
    // held back; each keeps its pin and picks a coverage area.
    test('a pin beside a neighbour no longer blocks submitting', () async {
      when(() => repo.neighbourBoundaries(excludeId: any(named: 'excludeId')))
          .thenAnswer(
        (_) async => [
          VenueBoundary(
            id: 'n1',
            name: 'Next Door',
            ring: circlePolygon(_pin, 300),
          ),
        ],
      );
      when(() => repo.createVenue(any(), submit: any(named: 'submit')))
          .thenAnswer((_) async => 'v9');
      final c = container(null);
      await settle();
      c.read(venueStudioProvider(null).notifier).edit((_) => _ready);

      final state = c.read(venueStudioProvider(null));
      expect(state.overlapping, isEmpty);
      expect(state.canSubmit, isTrue);
      expect(
        await c.read(venueStudioProvider(null).notifier).save(submit: true),
        isTrue,
      );
    });

    test('moving the pin away clears the overlap', () async {
      when(() => repo.neighbourBoundaries(excludeId: any(named: 'excludeId')))
          .thenAnswer(
        (_) async => [
          VenueBoundary(
            id: 'n1',
            name: 'Next Door',
            ring: circlePolygon(_pin, 300),
          ),
        ],
      );
      final c = container(null);
      await settle();
      final studio = c.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..edit((d) => d.copyWith(center: (lat: 14.8, lng: 121.3)));

      expect(c.read(venueStudioProvider(null)).overlapping, isEmpty);
      expect(c.read(venueStudioProvider(null)).canSubmit, isTrue);
      expect(studio, isNotNull);
    });

    test('saves a new venue as a draft or for review', () async {
      when(() => repo.createVenue(any(), submit: any(named: 'submit')))
          .thenAnswer((_) async => 'v9');
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready);

      expect(await studio.save(submit: false), isTrue);
      expect(await studio.save(submit: true), isTrue);

      verifyInOrder([
        () => repo.createVenue(any(), submit: false),
        () => repo.createVenue(any(), submit: true),
      ]);
    });

    test('a draft with gaps can be saved but not submitted', () async {
      when(() => repo.createVenue(any(), submit: any(named: 'submit')))
          .thenAnswer((_) async => 'v9');
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);

      expect(await studio.save(submit: true), isFalse);
      expect(await studio.save(submit: false), isTrue);
    });

    test('editing a live venue keeps it live', () async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async =>
            const VenueDetail(id: 'v1', status: 'available', draft: _ready),
      );
      when(
        () => repo.updateVenue(
          any(),
          any(),
          live: any(named: 'live'),
          submit: any(named: 'submit'),
        ),
      ).thenAnswer((_) async {});
      final c = container('v1');
      await settle();

      await c.read(venueStudioProvider('v1').notifier).save(submit: true);

      verify(
        () => repo.updateVenue('v1', any(), live: true, submit: true),
      ).called(1);
    });

    test('tells an overlap refused by the API from any other failure',
        () async {
      when(() => repo.createVenue(any(), submit: any(named: 'submit')))
          .thenThrow(Exception('Boundary overlaps an existing venue'));
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);

      expect(await studio.save(submit: false), isFalse);
      expect(c.read(venueStudioProvider(null)).error, 'overlap');
      expect(c.read(venueStudioProvider(null)).saving, isFalse);
    });
  });

  // mobile#498: six coverage areas in place of the radius slider.
  group('the coverage area', () {
    test('a saved venue shows the area it chose', () {
      final detail = VenueDetail.tryParse({
        'id': 'v1',
        'name': 'Sky Hall',
        'coverageArea': 'city',
      });
      expect(detail!.draft.coverageArea, 'city');
      // Nothing, or something that isn't text, is not chosen.
      expect(
        VenueDetail.tryParse({'id': 'v1', 'coverageArea': 3})!
            .draft
            .coverageArea,
        isNull,
      );
    });

    testWidgets('the location step offers the six areas, not a radius', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(900, 2600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            spacesRepositoryProvider.overrideWithValue(repo),
            photoPickerProvider.overrideWithValue(_FakePicker()),
            deviceLocatorProvider.overrideWithValue(locator),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VenueStudioPage(),
          ),
        ),
      );
      await tester.pump();
      final c = ProviderScope.containerOf(
        tester.element(find.byType(VenueStudioPage)),
      );
      c.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..goTo(StudioStep.location);
      await tester.pump();
      await tester.pump();

      expect(find.byType(Slider), findsNothing);
      expect(find.text('Radius'), findsNothing);
      expect(find.text('Where is it available?'), findsOneWidget);
      for (final name in [
        'Local',
        'Municipal',
        'City-wide',
        'Province-wide',
        'National',
        'International',
      ]) {
        expect(find.text(name), findsOneWidget);
      }

      await tester.ensureVisible(find.byKey(const Key('coverage-province')));
      await tester.tap(find.byKey(const Key('coverage-province')));
      await tester.pump();
      expect(c.read(venueStudioProvider(null)).draft.coverageArea, 'province');

      // One at a time.
      await tester.ensureVisible(find.byKey(const Key('coverage-national')));
      await tester.tap(find.byKey(const Key('coverage-national')));
      await tester.pump();
      expect(c.read(venueStudioProvider(null)).draft.coverageArea, 'national');
    });
  });

  group('the place of a venue', () {
    test('lists countries, and narrows to states and then cities', () async {
      final c = container(null);
      await settle();
      expect(
        c.read(venueStudioProvider(null)).countries.map((p) => p.name),
        ['Philippines', 'United States'],
      );

      final studio = c.read(venueStudioProvider(null).notifier);
      await studio.pickCountry(
        const PlaceOption(code: 'PH', name: 'Philippines'),
      );
      var state = c.read(venueStudioProvider(null));
      expect(state.draft.country, 'Philippines');
      expect(state.states.map((s) => s.name), ['Metro Manila']);
      // A country with states waits for one before listing cities.
      expect(state.cities, isEmpty);

      await studio.pickState(
        const PlaceOption(code: 'NCR', name: 'Metro Manila'),
      );
      state = c.read(venueStudioProvider(null));
      expect(state.draft.state, 'Metro Manila');
      expect(state.cities, ['Manila', 'Quezon City']);
    });

    test('a country without states lists its cities straight away', () async {
      final c = container(null);
      await settle();

      await c
          .read(venueStudioProvider(null).notifier)
          .pickCountry(const PlaceOption(code: 'US', name: 'United States'));

      expect(c.read(venueStudioProvider(null)).cities, ['Austin']);
    });

    test('changing the country clears the state and city', () async {
      final c = container(null);
      await settle();
      final studio = c.read(venueStudioProvider(null).notifier)
        ..edit((d) => d.copyWith(state: 'Metro Manila', city: 'Manila'));

      await studio.pickCountry(
        const PlaceOption(code: 'US', name: 'United States'),
      );

      final draft = c.read(venueStudioProvider(null)).draft;
      expect(draft.state, isEmpty);
      expect(draft.city, isEmpty);
    });

    test('a saved venue opens with its dropdowns narrowed down', () async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async => VenueDetail(
          id: 'v1',
          status: 'draft',
          draft: _ready.copyWith(
            country: 'Philippines',
            state: 'Metro Manila',
            city: 'Manila',
          ),
        ),
      );
      final c = container('v1');
      await settle();
      await settle();

      final state = c.read(venueStudioProvider('v1'));
      expect(state.countryCode, 'PH');
      expect(state.stateCode, 'NCR');
      expect(state.cities, contains('Manila'));
    });

    test('the lists failing leaves the venue editable', () async {
      when(() => repo.countries()).thenThrow(Exception('down'));
      final c = container(null);
      await settle();

      expect(c.read(venueStudioProvider(null)).countries, isEmpty);
      c.read(venueStudioProvider(null).notifier).pickCity('Cebu');
      expect(c.read(venueStudioProvider(null)).draft.city, 'Cebu');
    });
  });

  // mobile#502: Flexible with a refund and a deadline, or Non-refundable.
  group('the cancellation choice', () {
    Future<ProviderContainer> openPricing(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(900, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            spacesRepositoryProvider.overrideWithValue(repo),
            photoPickerProvider.overrideWithValue(_FakePicker()),
            deviceLocatorProvider.overrideWithValue(locator),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VenueStudioPage(),
          ),
        ),
      );
      await tester.pump();
      final c = ProviderScope.containerOf(
        tester.element(find.byType(VenueStudioPage)),
      );
      c.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..goTo(StudioStep.offer);
      await tester.pump();
      return c;
    }

    testWidgets('Flexible asks for a refund and a deadline', (tester) async {
      final c = await openPricing(tester);
      expect(find.text('Flexible'), findsOneWidget);
      expect(find.text('Non-refundable'), findsOneWidget);
      // Nothing chosen yet: no refund settings.
      expect(find.text('Refund'), findsNothing);

      await tester.tap(find.byKey(const Key('cancel-flexible')));
      await tester.pump();
      expect(find.text('Refund'), findsOneWidget);
      expect(
        c.read(venueStudioProvider(null)).draft.cancellation,
        const CancellationTerms.flexible(),
      );

      await tester.tap(find.text('50%'));
      await tester.pump();
      await tester.tap(find.text('7 days before'));
      await tester.pump();

      expect(
        c.read(venueStudioProvider(null)).draft.cancellation,
        const CancellationTerms.flexible(refundPercent: 50, hoursBefore: 168),
      );
      expect(
        find.text(
          'Guests will see: 50% refund if cancelled at least 7 days before '
          'the booking.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Non-refundable hides the refund settings', (tester) async {
      final c = await openPricing(tester);
      await tester.tap(find.byKey(const Key('cancel-flexible')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('cancel-non-refundable')));
      await tester.pump();

      expect(find.text('Refund'), findsNothing);
      expect(find.text('50%'), findsNothing);
      expect(
        c.read(venueStudioProvider(null)).draft.cancellation,
        const CancellationTerms.nonRefundable(),
      );
      expect(
        find.text(
          'Guests will see: Non-refundable: no refund if the booking is '
          'cancelled.',
        ),
        findsOneWidget,
      );
    });
  });

  group('using the phone location', () {
    test('drops the pin and fills in the country and city', () async {
      final c = container(null);
      await settle();

      await c.read(venueStudioProvider(null).notifier).useMyLocation();

      final state = c.read(venueStudioProvider(null));
      expect(state.draft.center, (lat: 14.6, lng: 121.0));
      expect(state.draft.country, 'Philippines');
      expect(state.draft.city, 'Quezon City');
      expect(state.locating, isFalse);
      expect(state.locateProblem, isNull);
    });

    test('still drops the pin when the town cannot be worked out', () async {
      locator.place = const DevicePlace();
      final c = container(null);
      await settle();

      await c.read(venueStudioProvider(null).notifier).useMyLocation();

      final state = c.read(venueStudioProvider(null));
      expect(state.draft.center, isNotNull);
      expect(state.draft.city, isEmpty);
    });

    test('says why when location is refused, off or failing', () async {
      final c = container(null);
      await settle();
      final studio = c.read(venueStudioProvider(null).notifier);

      locator.result = const LocateResult(LocateOutcome.denied);
      await studio.useMyLocation();
      expect(c.read(venueStudioProvider(null)).locateProblem, 'denied');

      locator.result = const LocateResult(LocateOutcome.serviceOff);
      await studio.useMyLocation();
      expect(c.read(venueStudioProvider(null)).locateProblem, 'off');

      locator.result = const LocateResult(LocateOutcome.failed);
      await studio.useMyLocation();
      final state = c.read(venueStudioProvider(null));
      expect(state.locateProblem, 'failed');
      expect(state.draft.center, isNull);
      expect(state.locating, isFalse);
    });
  });

  group('a photo that will not upload', () {
    test('keeps the reason the server gave', () async {
      when(() => repo.uploadVenuePhoto(any())).thenThrow(
        const ServerException('The storage keys are wrong'),
      );
      final c = container(null);

      await c
          .read(venueStudioProvider(null).notifier)
          .addPhoto(PickedPhoto(bytes: Uint8List(1), name: 'a.jpg'));

      final state = c.read(venueStudioProvider(null));
      expect(state.error, 'photo');
      expect(state.errorDetail, 'The storage keys are wrong');
    });
  });

  // mobile#506: the days the venue is closed, chosen while creating it.
  group('availability', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inThree = today.add(const Duration(days: 3));
    final inFive = today.add(const Duration(days: 5));
    final yesterday = today.subtract(const Duration(days: 1));

    test('a new venue keeps closed days in the draft, in order', () async {
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);

      await studio.toggleDay(inFive);
      await studio.toggleDay(inThree);
      expect(c.read(venueStudioProvider(null)).draft.closedDays, [
        inThree,
        inFive,
      ]);

      // Again opens it; a past day is left alone.
      await studio.toggleDay(inFive);
      await studio.toggleDay(yesterday);
      expect(c.read(venueStudioProvider(null)).draft.closedDays, [inThree]);
      expect(c.read(venueStudioProvider(null)).closedDays, {inThree});
      verifyNever(() => repo.blockDay(any(), any()));
    });

    test('they go with the venue as blockedDates, and only when chosen', () {
      final key = dayKey(inThree);
      expect(
        _ready.copyWith(closedDays: [inThree]).toJson()['blockedDates'],
        [key],
      );
      expect(_ready.toJson().containsKey('blockedDates'), isFalse);
      expect(dayKey(DateTime(2027, 3, 4)), '2027-03-04');
    });

    group('a saved venue', () {
      setUpAll(() => registerFallbackValue(DateTime(2000)));

      setUp(() {
        when(() => repo.venueDetail('v1')).thenAnswer(
          (_) async =>
              const VenueDetail(id: 'v1', status: 'available', draft: _ready),
        );
        when(() => repo.venueDays('v1', any())).thenAnswer(
          (_) async => (booked: {inFive}, closed: <DateTime>{}),
        );
      });

      test('shows its booked days and closes a day at once', () async {
        when(() => repo.blockDay('v1', any())).thenAnswer((_) async {});
        when(() => repo.unblockDay('v1', any())).thenAnswer((_) async {});
        final c = container('v1');
        await settle();
        await settle();
        final studio = c.read(venueStudioProvider('v1').notifier);
        expect(c.read(venueStudioProvider('v1')).bookedDays, {inFive});

        await studio.toggleDay(inThree);
        verify(() => repo.blockDay('v1', inThree)).called(1);
        expect(c.read(venueStudioProvider('v1')).closedDays, {inThree});
        // Never sent with the venue, so saving can't replace them.
        expect(c.read(venueStudioProvider('v1')).draft.closedDays, isEmpty);

        await studio.toggleDay(inThree);
        verify(() => repo.unblockDay('v1', inThree)).called(1);
        expect(c.read(venueStudioProvider('v1')).closedDays, isEmpty);

        // A booked day stays as it is.
        await studio.toggleDay(inFive);
        verifyNever(() => repo.blockDay('v1', inFive));
      });

      test('a day that will not close goes back and says so', () async {
        when(() => repo.blockDay('v1', any())).thenThrow(Exception('down'));
        final c = container('v1');
        await settle();
        await settle();

        await c.read(venueStudioProvider('v1').notifier).toggleDay(inThree);

        final s = c.read(venueStudioProvider('v1'));
        expect(s.closedDays, isEmpty);
        expect(s.daysFailed, isTrue);
      });
    });

    testWidgets('the Availability step closes a day with a tap', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(900, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            spacesRepositoryProvider.overrideWithValue(repo),
            photoPickerProvider.overrideWithValue(_FakePicker()),
            deviceLocatorProvider.overrideWithValue(locator),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VenueStudioPage(),
          ),
        ),
      );
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VenueStudioPage)),
      );
      container.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..goTo(StudioStep.availability);
      await tester.pump();

      expect(find.text('5 · Availability'), findsOneWidget);
      expect(find.text('No days closed'), findsOneWidget);

      // The day after tomorrow, on whichever month it falls.
      final day = today.add(const Duration(days: 2));
      if (day.month != today.month) {
        await tester.tap(find.byTooltip('Next month'));
        await tester.pump();
      }
      await tester.tap(find.byKey(Key('day-${dayKey(day)}')));
      await tester.pump();

      expect(find.text('1 day closed'), findsOneWidget);
      expect(
        container.read(venueStudioProvider(null)).draft.closedDays,
        [day],
      );
    });
  });

  group('the studio screen', () {
    Future<void> pump(
      WidgetTester tester, {
      String? venueId,
      PhotoPicker? picker,
    }) async {
      tester.view
        ..physicalSize = const Size(900, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            spacesRepositoryProvider.overrideWithValue(repo),
            photoPickerProvider.overrideWithValue(picker ?? _FakePicker()),
            deviceLocatorProvider.overrideWithValue(locator),
          ],
          child: MaterialApp(
            // The real theme: its buttons are as wide as their parent unless
            // told otherwise, which a plain theme would hide.
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: VenueStudioPage(venueId: venueId),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a new venue starts on the basics', (tester) async {
      await pump(tester);

      expect(find.text('New venue'), findsOneWidget);
      // Required fields carry an asterisk, and nothing is flagged yet.
      expect(find.text('Venue name *'), findsOneWidget);
      expect(find.text('Required'), findsNothing);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-back')), findsOneWidget);
    });

    testWidgets('Next on an empty step stays, flags and lists the gaps', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(find.text('New venue'), findsOneWidget);
      expect(find.text('Venue name *'), findsOneWidget);
      // Name, description and capacity, and the type of venue.
      expect(find.text('Required'), findsNWidgets(4));
      expect(
        find.text(
          'Fill in to continue: Venue name, Type of venue, Description, '
          'Capacity',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Next walks through a complete venue to the review', (
      tester,
    ) async {
      await pump(tester);
      final element = tester.element(find.byType(VenueStudioPage));
      ProviderScope.containerOf(element)
          .read(venueStudioProvider(null).notifier)
          .edit((_) => _ready);
      await tester.pump();

      for (var i = 0; i < StudioStep.values.length - 1; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pump();
      }

      expect(find.text('Ready to send for review'), findsOneWidget);
      expect(find.text('Save draft'), findsOneWidget);
      final submit = tester.widget<FoxButton>(
        find.widgetWithText(FoxButton, 'Send for review'),
      );
      expect(submit.onPressed, isNotNull);
    });

    testWidgets('the location step offers dropdowns and the phone location', (
      tester,
    ) async {
      await pump(tester);
      final element = tester.element(find.byType(VenueStudioPage));
      ProviderScope.containerOf(element)
          .read(venueStudioProvider(null).notifier)
          .edit(
            (d) => d.copyWith(
              name: 'Sky Hall',
              category: 'indoor',
              description: 'A hall',
              capacity: 100,
            ),
          );
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Use my current location'), findsOneWidget);
      expect(find.byType(DropdownMenu<String>), findsOneWidget);
      expect(find.text('Country'), findsOneWidget);
      // State and city wait for a country.
      expect(find.text('City'), findsNothing);

      await tester.tap(find.text('Use my current location'));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.text('City'), findsOneWidget);
    });

    // mobile#503: the field showed the draft's 15.0, so typing 1 then 5
    // became "1.05" and the price could not be typed as a whole number.
    testWidgets('a price types as a whole number, digit by digit', (
      tester,
    ) async {
      await pump(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VenueStudioPage)),
      );
      container.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready.copyWith(clearPrice: true))
        ..goTo(StudioStep.offer);
      await tester.pump();

      final price = find.widgetWithText(StudioField, 'Price *');
      for (final typed in ['1', '15', '150', '1500', '15000']) {
        await tester.enterText(price, typed);
        await tester.pump();
        expect(
          tester
              .widget<TextField>(
                find.descendant(of: price, matching: find.byType(TextField)),
              )
              .controller!
              .text,
          typed,
          reason: 'after typing $typed',
        );
      }
      expect(container.read(venueStudioProvider(null)).draft.price, 15000);

      // A decimal still types, its point included.
      for (final typed in ['15000.', '15000.5']) {
        await tester.enterText(price, typed);
        await tester.pump();
        expect(
          tester
              .widget<TextField>(
                find.descendant(of: price, matching: find.byType(TextField)),
              )
              .controller!
              .text,
          typed,
        );
      }
      expect(container.read(venueStudioProvider(null)).draft.price, 15000.5);
    });

    testWidgets('a saved price shows without a trailing .0', (tester) async {
      await pump(tester);
      ProviderScope.containerOf(tester.element(find.byType(VenueStudioPage)))
          .read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready)
        ..goTo(StudioStep.offer);
      await tester.pump();

      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.widgetWithText(StudioField, 'Price *'),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '5000',
      );
    });

    testWidgets('typing fills the draft', (tester) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField).first, 'Sky Hall');
      await tester.pump();

      final element = tester.element(find.byType(VenueStudioPage));
      final container = ProviderScope.containerOf(element);
      expect(container.read(venueStudioProvider(null)).draft.name, 'Sky Hall');
    });

    // mobile#499: one tap picks several; each shows as a preview while it
    // uploads, then joins the venue's photos.
    testWidgets('Add photos picks several and previews them while uploading', (
      tester,
    ) async {
      final uploads = <Completer<VenuePhoto>>[];
      when(() => repo.uploadVenuePhoto(any())).thenAnswer((_) {
        final c = Completer<VenuePhoto>();
        uploads.add(c);
        return c.future;
      });
      final picker = _FakeMultiPicker([
        for (final name in ['a', 'b', 'c'])
          PickedPhoto(bytes: Uint8List.fromList([1]), name: name),
      ]);
      await pump(tester, picker: picker);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VenueStudioPage)),
      );
      container.read(venueStudioProvider(null).notifier)
        ..edit((_) => _ready.copyWith(photos: const []))
        ..goTo(StudioStep.media);
      await tester.pump();

      expect(find.text('Add photos'), findsOneWidget);
      await tester.tap(find.text('Add photos'));
      await tester.pump();

      final uploading = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Uploading photo',
      );
      // As many as there is room for, all three waiting as previews.
      expect(picker.limit, 5);
      expect(uploading, findsNWidgets(3));

      for (var i = 0; i < 3; i++) {
        uploads[i].complete(
          VenuePhoto(fileId: 'f$i', url: 'https://x.test/$i.png'),
        );
        await tester.pump();
        await tester.pump();
      }

      expect(uploading, findsNothing);
      expect(find.text('3 of 5 photos'), findsOneWidget);
      expect(
        container
            .read(venueStudioProvider(null))
            .draft
            .photos
            .map((p) => p.fileId),
        ['f0', 'f1', 'f2'],
      );
    });

    testWidgets('a live venue shows a note and a Save changes button', (
      tester,
    ) async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async =>
            const VenueDetail(id: 'v1', status: 'available', draft: _ready),
      );
      await pump(tester, venueId: 'v1');

      expect(find.text('Edit venue'), findsOneWidget);
      expect(find.textContaining('This venue is live'), findsOneWidget);
      expect(find.text('Sky Hall'), findsWidgets);

      for (var i = 0; i < StudioStep.values.length - 1; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pump();
      }
      expect(find.text('Ready to send for review'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.text('Save as draft'), findsNothing);
    });

    testWidgets('says so when a venue to edit will not load', (tester) async {
      when(() => repo.venueDetail('v1')).thenThrow(Exception('down'));
      await pump(tester, venueId: 'v1');

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
    });
  });

  // mobile#501: unfinished venues are kept as drafts, and nothing is lost by
  // leaving without saving.
  group('drafts and leaving', () {
    test('a new studio has nothing unsaved; an edit does; a save clears it',
        () async {
      when(() => repo.createVenue(any(), submit: any(named: 'submit')))
          .thenAnswer((_) async => 'v9');
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);
      expect(c.read(venueStudioProvider(null)).dirty, isFalse);

      studio.goTo(StudioStep.location);
      expect(c.read(venueStudioProvider(null)).dirty, isFalse);

      studio.edit((d) => d.copyWith(name: 'Sky Hall'));
      expect(c.read(venueStudioProvider(null)).dirty, isTrue);

      expect(await studio.save(submit: false), isTrue);
      expect(c.read(venueStudioProvider(null)).dirty, isFalse);
    });

    test('a venue loaded to edit has nothing unsaved', () async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async =>
            const VenueDetail(id: 'v1', status: 'draft', draft: _ready),
      );
      final c = container('v1');
      await settle();

      final s = c.read(venueStudioProvider('v1'));
      expect(s.draft.name, 'Sky Hall');
      expect(s.dirty, isFalse);
    });

    test('a draft needs only a name', () {
      final c = container(null);
      final studio = c.read(venueStudioProvider(null).notifier);
      expect(c.read(venueStudioProvider(null)).canSaveDraft, isFalse);
      studio.edit((d) => d.copyWith(name: '  '));
      expect(c.read(venueStudioProvider(null)).canSaveDraft, isFalse);
      studio.edit((d) => d.copyWith(name: 'Sky Hall'));
      expect(c.read(venueStudioProvider(null)).canSaveDraft, isTrue);
    });

    test('saving a draft already kept updates it, never makes a copy',
        () async {
      when(() => repo.venueDetail('v1')).thenAnswer(
        (_) async =>
            const VenueDetail(id: 'v1', status: 'draft', draft: _ready),
      );
      when(
        () => repo.updateVenue(
          any(),
          any(),
          live: any(named: 'live'),
          submit: any(named: 'submit'),
        ),
      ).thenAnswer((_) async {});
      final c = container('v1');
      await settle();
      final studio = c.read(venueStudioProvider('v1').notifier)
        ..edit((d) => d.copyWith(description: 'Bigger hall'));

      expect(await studio.save(submit: false), isTrue);
      verify(
        () => repo.updateVenue('v1', any(), live: false, submit: false),
      ).called(1);
      verifyNever(() => repo.createVenue(any(), submit: any(named: 'submit')));
    });

    group('on screen', () {
      // The studio opened from a page, as the app does, so leaving and
      // saving have somewhere to go back to.
      Future<void> open(WidgetTester tester) async {
        tester.view
          ..physicalSize = const Size(900, 2400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.push('/studio'),
                  child: const Text('open'),
                ),
              ),
            ),
            GoRoute(
              path: '/studio',
              builder: (_, __) => const VenueStudioPage(),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              spacesRepositoryProvider.overrideWithValue(repo),
              photoPickerProvider.overrideWithValue(_FakePicker()),
              deviceLocatorProvider.overrideWithValue(locator),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.dark,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      // Lets a toast run out so no timer is left behind.
      Future<void> settleToasts(WidgetTester tester) async {
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      }

      Future<void> typeName(WidgetTester tester) async {
        await tester.enterText(find.byType(TextField).first, 'Sky Hall');
        await tester.pump();
      }

      Future<void> goBack(WidgetTester tester) async {
        await tester.tap(find.byKey(const ValueKey('studio-back')));
        await tester.pumpAndSettle();
      }

      testWidgets('leaving with nothing typed asks nothing', (tester) async {
        await open(tester);
        await goBack(tester);

        expect(find.text('Leave without saving?'), findsNothing);
        expect(find.text('open'), findsOneWidget);
      });

      testWidgets('leaving with changes asks; Keep editing stays', (
        tester,
      ) async {
        await open(tester);
        await typeName(tester);
        await goBack(tester);

        expect(find.text('Leave without saving?'), findsOneWidget);
        await tester.tap(find.text('Keep editing'));
        await tester.pumpAndSettle();

        expect(find.text('New venue'), findsOneWidget);
        expect(find.text('Sky Hall'), findsOneWidget);
      });

      testWidgets('Discard leaves and saves nothing', (tester) async {
        await open(tester);
        await typeName(tester);
        await goBack(tester);
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();

        expect(find.text('open'), findsOneWidget);
        verifyNever(
          () => repo.createVenue(any(), submit: any(named: 'submit')),
        );
      });

      testWidgets('Save as draft from the question keeps it, once', (
        tester,
      ) async {
        when(() => repo.createVenue(any(), submit: any(named: 'submit')))
            .thenAnswer((_) async => 'v9');
        await open(tester);
        await typeName(tester);
        await goBack(tester);
        await tester.tap(find.text('Save as draft'));
        await tester.pumpAndSettle();

        final saved =
            verify(() => repo.createVenue(captureAny(), submit: false))
              ..called(1);
        expect((saved.captured.single as VenueDraft).name, 'Sky Hall');
        expect(find.text('open'), findsOneWidget);
        expect(find.text('Draft saved.'), findsOneWidget);
        await settleToasts(tester);
      });

      testWidgets('Save draft is on every step and asks for a name first', (
        tester,
      ) async {
        when(() => repo.createVenue(any(), submit: any(named: 'submit')))
            .thenAnswer((_) async => 'v9');
        await open(tester);

        expect(find.text('Save draft'), findsOneWidget);
        await tester.tap(find.text('Save draft'));
        await tester.pump();
        expect(
          find.text(
            "Add the venue's name first, then you can save it as a draft.",
          ),
          findsOneWidget,
        );
        verifyNever(
          () => repo.createVenue(any(), submit: any(named: 'submit')),
        );
        await settleToasts(tester);

        await typeName(tester);
        await tester.tap(find.text('Save draft'));
        await tester.pumpAndSettle();

        verify(() => repo.createVenue(any(), submit: false)).called(1);
        expect(find.text('open'), findsOneWidget);
        await settleToasts(tester);
      });
    });
  });
}
