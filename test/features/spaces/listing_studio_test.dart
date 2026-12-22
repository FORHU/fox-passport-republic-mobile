import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/listing_draft.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/listing_studio_controller.dart';
import 'package:flutter_template/features/spaces/presentation/pages/listing_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/photos/photo_picker.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements SpacesRepository {}

class _FakePicker implements PhotoPicker {
  @override
  Future<PickedPhoto?> pick() async =>
      PickedPhoto(bytes: Uint8List.fromList([1]), name: 'a.jpg');
}

class _NoLocator implements DeviceLocator {
  @override
  Future<LocateResult> locate({bool prompt = true}) async =>
      const LocateResult(LocateOutcome.denied);

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace();
}

const _photo = VenuePhoto(fileId: 'f1', url: 'https://x.test/a.png');

const _service = ListingDraft(
  category: 'dj',
  name: 'Night DJ',
  description: 'Sets for any crowd',
  price: 2500,
  city: 'Manila',
  country: 'Philippines',
  willingToTravel: true,
  photos: [_photo],
);

const _gear = ListingDraft(
  category: 'sound_system',
  name: 'PA system',
  description: 'Two speakers and a mixer',
  price: 800,
  quantity: 4,
  condition: 'fair',
  photos: [_photo],
);

const ListingTarget _newService = (kind: ProviderKind.services, id: null);
const ListingTarget _newGear = (kind: ProviderKind.gear, id: null);

void main() {
  late _MockRepo repo;

  setUpAll(() {
    registerFallbackValue(const ListingDraft());
    registerFallbackValue(ProviderKind.gear);
    registerFallbackValue(PickedPhoto(bytes: Uint8List(0), name: ''));
  });

  setUp(() {
    repo = _MockRepo();
    when(() => repo.countries()).thenAnswer((_) async => const []);
  });

  ProviderContainer container(ListingTarget target) {
    final c = ProviderContainer(
      overrides: [
        spacesRepositoryProvider.overrideWithValue(repo),
        photoPickerProvider.overrideWithValue(_FakePicker()),
        deviceLocatorProvider.overrideWithValue(_NoLocator()),
      ],
    );
    addTearDown(c.dispose);
    // Kept alive, as the screen would, so the controller survives the test.
    c.listen(listingStudioProvider(target), (_, __) {});
    return c;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('ListingDraft', () {
    test('a service is sent with its travel flag, gear with a quantity', () {
      final service = _service.toJson(ProviderKind.services, status: 'draft');
      expect(service['isWillingToTravel'], isTrue);
      expect(service.containsKey('quantity'), isFalse);
      expect(service['imgIds'], ['f1']);
      expect(service['status'], 'draft');
      expect(service['currency'], 'PHP');

      final gear = _gear.toJson(ProviderKind.gear, status: 'pending');
      expect(gear['quantity'], 4);
      expect(gear['condition'], 'fair');
      expect(gear.containsKey('isWillingToTravel'), isFalse);
      // Gear's place is optional, so it is left out when empty.
      expect(gear.containsKey('city'), isFalse);
    });

    test('a video is read from the API and sent as videoFileId', () {
      final read = ListingDraft.fromJson(const {
        'name': 'PA system',
        'video': {'id': 'v1', 'url': 'https://x.test/v.mp4'},
      });
      expect(read.video?.fileId, 'v1');
      expect(read.video?.posterUrl, 'https://x.test/v.jpg');
      expect(read.toJson(ProviderKind.gear)['videoFileId'], 'v1');

      // Never had one: the key is left out. Removed: sent as null.
      expect(
        _gear.toJson(ProviderKind.gear).containsKey('videoFileId'),
        isFalse,
      );
      final removed = read.copyWith(clearVideo: true);
      expect(
        removed.toJson(ProviderKind.gear),
        containsPair('videoFileId', null),
      );
      // A new video after removing one is sent, not the removal.
      final replaced = removed.copyWith(
        video: const DraftVideo(fileId: 'v2', url: 'https://x.test/w.mp4'),
      );
      expect(replaced.toJson(ProviderKind.gear)['videoFileId'], 'v2');
    });

    test('an edit leaves out the photos and, when live, the status', () {
      final body = _service.toJson(ProviderKind.services, withPhotos: false);
      expect(body.containsKey('imgIds'), isFalse);
      expect(body.containsKey('status'), isFalse);
    });

    test('a service needs its town; gear does not', () {
      expect(_service.isComplete(ProviderKind.services), isTrue);
      expect(
        _service.copyWith(city: '').isComplete(ProviderKind.services),
        isFalse,
      );
      expect(_gear.isComplete(ProviderKind.gear), isTrue);
      expect(
        _gear.copyWith(photos: const []).isComplete(ProviderKind.gear),
        isFalse,
      );
      expect(const ListingDraft().isComplete(ProviderKind.gear), isFalse);
    });

    test('reads a saved listing, with its photos', () {
      final d = ListingDraft.fromJson(const {
        'category': 'sound_system',
        'name': 'PA',
        'description': 'Loud',
        'price': '800.00',
        'quantity': 2,
        'condition': 'new',
        'billingRate': 'daily',
        'city': 'Cebu',
        'images': [
          {'id': 'f9', 'url': 'https://x.test/p.png'},
          {'nope': 1},
        ],
      });

      expect(d.price, 800);
      expect(d.quantity, 2);
      expect(d.billingRate, 'daily');
      expect(d.city, 'Cebu');
      expect(d.photos.single.fileId, 'f9');
    });
  });

  group('the studio controller', () {
    test('sends a complete new service for review', () async {
      when(
        () => repo.createListing(any(), any(), submit: any(named: 'submit')),
      ).thenAnswer((_) async => 'new1');
      final c = container(_newService);
      await settle();
      final studio = c.read(listingStudioProvider(_newService).notifier)
        ..edit((_) => _service);

      final ok = await studio.save(submit: true);

      expect(ok, isTrue);
      verify(
        () => repo.createListing(ProviderKind.services, _service, submit: true),
      ).called(1);
    });

    test('will not save what is not complete', () async {
      final c = container(_newGear);
      await settle();

      final ok = await c
          .read(listingStudioProvider(_newGear).notifier)
          .save(submit: false);

      expect(ok, isFalse);
      verifyNever(
        () => repo.createListing(any(), any(), submit: any(named: 'submit')),
      );
    });

    test('says why the API refused', () async {
      when(
        () => repo.createListing(any(), any(), submit: any(named: 'submit')),
      ).thenThrow(const ServerException('You must be an approved Foxer'));
      final c = container(_newService);
      await settle();
      final studio = c.read(listingStudioProvider(_newService).notifier)
        ..edit((_) => _service);

      final ok = await studio.save(submit: false);

      expect(ok, isFalse);
      expect(
        c.read(listingStudioProvider(_newService)).errorDetail,
        'You must be an approved Foxer',
      );
    });

    test('opens a live listing to edit and keeps it live', () async {
      const ListingTarget target = (kind: ProviderKind.gear, id: 'g1');
      when(() => repo.listingDetail(ProviderKind.gear, 'g1'))
          .thenAnswer((_) async => (draft: _gear, status: 'available'));
      when(
        () => repo.updateListing(
          any(),
          any(),
          any(),
          live: any(named: 'live'),
          submit: any(named: 'submit'),
        ),
      ).thenAnswer((_) async {});
      final c = container(target);
      await settle();
      await settle();

      final state = c.read(listingStudioProvider(target));
      expect(state.live, isTrue);
      expect(state.draft.name, 'PA system');

      await c.read(listingStudioProvider(target).notifier).save(submit: true);
      verify(
        () => repo.updateListing(
          ProviderKind.gear,
          'g1',
          _gear,
          live: true,
          submit: true,
        ),
      ).called(1);
    });

    test('adds an uploaded photo', () async {
      when(() => repo.uploadVenuePhoto(any())).thenAnswer((_) async => _photo);
      final c = container(_newGear);
      await settle();

      await c
          .read(listingStudioProvider(_newGear).notifier)
          .addPhoto(PickedPhoto(bytes: Uint8List(1), name: 'a.jpg'));

      final photos = c.read(listingStudioProvider(_newGear)).draft.photos;
      expect(photos, hasLength(1));
    });
  });

  group('the form', () {
    Future<void> open(
      WidgetTester tester,
      ListingStudioPage page, {
      List<String> roles = const ['providerFoxer'],
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            spacesRepositoryProvider.overrideWithValue(repo),
            photoPickerProvider.overrideWithValue(_FakePicker()),
            deviceLocatorProvider.overrideWithValue(_NoLocator()),
            heldRolesProvider.overrideWithValue(roles),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    /// Opens a saved draft of [_gear], so every step can be reached.
    Future<void> openDraft(WidgetTester tester) async {
      when(() => repo.listingDetail(ProviderKind.gear, 'g1'))
          .thenAnswer((_) async => (draft: _gear, status: 'draft'));
      await open(
        tester,
        const ListingStudioPage(kind: ProviderKind.gear, listingId: 'g1'),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('gear asks how many and in what condition', (tester) async {
      await openDraft(tester);
      expect(find.text('I will travel to the event'), findsNothing);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('How many do you have?'), findsOneWidget);
      expect(find.text('Condition'), findsOneWidget);
    });

    testWidgets('goes through four steps to the review and back', (
      tester,
    ) async {
      await openDraft(tester);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        // The photo keeps loading, so the frames never settle.
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Continue'), findsNothing);
      expect(find.text('PA system'), findsOneWidget);
      final send = find.widgetWithText(FoxButton, 'Send for review');
      expect(tester.widget<FoxButton>(send).onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('studio-back')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Add a video'), findsOneWidget);
    });

    testWidgets('back on a later step goes to the step before, not out', (
      tester,
    ) async {
      await openDraft(tester);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('How many do you have?'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('studio-back')));
      await tester.pumpAndSettle();
      expect(find.text('How many do you have?'), findsNothing);
      expect(find.widgetWithText(StudioField, 'Name'), findsOneWidget);
    });

    testWidgets('the stepper counts and the rate is one tap', (tester) async {
      when(
        () => repo.updateListing(
          any(),
          any(),
          any(),
          live: any(named: 'live'),
          submit: any(named: 'submit'),
        ),
      ).thenAnswer((_) async {});
      await openDraft(tester);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('listing-quantity-more')));
      await tester.pump();
      expect(find.text('5'), findsOneWidget);
      await tester.tap(find.text('Per day'));
      await tester.pump();

      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      verify(
        () => repo.updateListing(
          ProviderKind.gear,
          'g1',
          any(
            that: isA<ListingDraft>()
                .having((d) => d.quantity, 'quantity', 5)
                .having((d) => d.billingRate, 'billingRate', 'daily'),
          ),
          live: false,
          submit: false,
        ),
      ).called(1);
    });

    testWidgets('Next on an empty step stays and lists what it needs', (
      tester,
    ) async {
      await open(tester, const ListingStudioPage(kind: ProviderKind.gear));
      expect(find.text('Add gear'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Category, Name, Description'),
        findsOneWidget,
      );
      expect(find.text('How many do you have?'), findsNothing);
    });

    testWidgets('a draft saves with only a name and a category', (
      tester,
    ) async {
      when(
        () => repo.createListing(any(), any(), submit: any(named: 'submit')),
      ).thenAnswer((_) async => 'n1');
      await open(tester, const ListingStudioPage(kind: ProviderKind.gear));

      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(
        find.text('Add a name and a category to save a draft.'),
        findsOneWidget,
      );
      verifyNever(
        () => repo.createListing(any(), any(), submit: any(named: 'submit')),
      );

      final category = find.byType(FoxChip).last;
      await tester.ensureVisible(category);
      await tester.tap(category);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(StudioField, 'Name'), 'Mixer');
      await tester.pump();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();

      verify(
        () => repo.createListing(
          ProviderKind.gear,
          any(that: isA<ListingDraft>().having((d) => d.name, 'name', 'Mixer')),
          submit: false,
        ),
      ).called(1);
    });

    testWidgets('a service asks whether you travel, not how many', (
      tester,
    ) async {
      await open(tester, const ListingStudioPage(kind: ProviderKind.services));

      expect(find.text('Add a service'), findsOneWidget);
      expect(find.text('I will travel to the event'), findsOneWidget);
      expect(find.text('How many do you have?'), findsNothing);
    });

    testWidgets('jumping to the review stops at the first step not done', (
      tester,
    ) async {
      when(() => repo.listingDetail(ProviderKind.gear, 'g2')).thenAnswer(
        (_) async => (
          draft: _gear.copyWith(description: '', photos: const []),
          status: 'draft',
        ),
      );
      await open(
        tester,
        const ListingStudioPage(kind: ProviderKind.gear, listingId: 'g2'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('studio-step-3')));
      await tester.pumpAndSettle();
      // Stopped on Basics, which lacks the description.
      expect(find.textContaining('Description'), findsWidgets);
      expect(find.text('Send for review'), findsNothing);
    });

    testWidgets('fits a narrow screen', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, const ListingStudioPage(kind: ProviderKind.gear));

      expect(tester.takeException(), isNull);
    });
  });
}
