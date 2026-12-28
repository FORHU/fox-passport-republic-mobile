import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/roles/data/role_application_repository.dart';
import 'package:flutter_template/features/roles/domain/provider_application.dart';
import 'package:flutter_template/features/roles/domain/role_application.dart';
import 'package:flutter_template/features/roles/domain/tax_id.dart';
import 'package:flutter_template/features/roles/presentation/controllers/provider_application_controller.dart';
import 'package:flutter_template/features/roles/presentation/controllers/role_application_controller.dart';
import 'package:flutter_template/features/roles/presentation/pages/role_wizard_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/photos/photo_picker.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'tax_id_test.dart' show caBody, phBody;

/// The Venue, Event and Event Coordinator applications in the Provider
/// wizard's layout (mobile#487): about, categories, documents, review, sent.

class _MockRepo extends Mock implements RoleApplicationRepository {}

class _FakeLocator implements DeviceLocator {
  LocateResult result = const LocateResult(
    LocateOutcome.ok,
    lat: 10.3157,
    lng: 123.8854,
  );

  @override
  Future<LocateResult> locate({bool prompt = true}) async => result;

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace(city: 'Cebu City', province: 'Cebu', countryCode: 'PH');
}

/// Signed in as [roles]: a Coordinator applicant is a Provider (api#527).
class _Session extends AuthController {
  _Session(this.roles);

  final List<String> roles;

  @override
  AuthState build() => AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'u1@example.com',
          name: 'Ada',
          roleType: roles,
        ),
      );
}

PickedPhoto _photo(String name) =>
    PickedPhoto(bytes: Uint8List.fromList([1, 2]), name: name);

void main() {
  late _MockRepo repo;
  late _FakeLocator locator;
  late ProviderContainer container;
  var roles = const ['providerFoxer'];

  setUpAll(
    () => registerFallbackValue(
      const RoleApplicationDraft(roleType: 'venueFoxer'),
    ),
  );

  setUp(() {
    repo = _MockRepo();
    when(() => repo.taxCountries()).thenAnswer((_) async => const []);
    when(() => repo.profileCountry()).thenAnswer((_) async => '');
    when(() => repo.tinFormats(any())).thenAnswer((_) async => null);
    locator = _FakeLocator();
    container = ProviderContainer(
      overrides: [
        roleApplicationRepositoryProvider.overrideWithValue(repo),
        deviceLocatorProvider.overrideWithValue(locator),
        authControllerProvider.overrideWith(() => _Session(roles)),
      ],
    );
    addTearDown(container.dispose);
  });

  RoleApplicationController c(String role) =>
      container.read(roleApplicationProvider(role).notifier);

  Future<void> open(WidgetTester tester, String role) async {
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RoleWizardPage(roleType: role),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text);
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> fillField(WidgetTester tester, String label, String value) {
    // The field sits under its label in the same column.
    final field = find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(Column))
          .first,
      matching: find.byType(TextFormField),
    );
    return tester.enterText(field, value);
  }

  ElevatedButton button(WidgetTester tester, String label) =>
      tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, label));

  testWidgets('a Venue Foxer goes through every step and sends', (
    tester,
  ) async {
    when(() => repo.submit(any())).thenAnswer((_) async {});
    await open(tester, 'venueFoxer');

    expect(find.text('List your venue for events'), findsOneWidget);
    expect(find.text('Provider Foxer'), findsNothing, reason: 'no switch');
    await tapText(tester, 'Start');
    expect(find.text('STEP 1 OF 3'), findsOneWidget);
    expect(button(tester, 'Next: categories').onPressed, isNull);

    await fillField(tester, 'Business or venue name', 'Garden Hall');
    await fillField(tester, 'Contact number', '09171234567');
    await fillField(tester, 'Complete address', '1 Main St, Cebu City');
    await tester.enterText(find.byKey(const Key('tax-id')), '123456789');
    await tester.pumpAndSettle();
    await tapText(tester, 'Next: categories');

    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    for (final name in ['Indoor', 'Outdoor', 'Hotel', 'Garden']) {
      await tapText(tester, name);
    }
    expect(find.text('3 of 3 picked'), findsOneWidget);
    await tapText(tester, 'Next: documents');

    expect(find.text('4 documents still to add'), findsOneWidget);
    // Neutral names, not tied to any country (mobile#529).
    for (final name in [
      'Police or background clearance',
      'Tax ID document',
      'Business registration or permit',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    final countrySpecific = RegExp(
      r'\b(NBI|TIN|BIR)\b|Philippines',
      caseSensitive: false,
    );
    expect(find.textContaining(countrySpecific), findsNothing);
    for (final doc in KycDocument.values.take(5)) {
      c('venueFoxer').setDocument(doc, _photo('${doc.name}.jpg'));
    }
    await tester.pumpAndSettle();
    await tapText(tester, 'Review application');

    expect(find.text('Garden Hall'), findsOneWidget);
    expect(find.text('5 documents added'), findsOneWidget);
    expect(button(tester, 'Send application').onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tapText(tester, 'Send application');

    final sent = verify(() => repo.submit(captureAny())).captured.single
        as RoleApplicationDraft;
    expect(sent.specializations, ['indoor', 'outdoor', 'hotel']);
    expect(sent.toData()['tinCountry'], 'PH', reason: 'no profile country');
    expect(find.text('Application sent'), findsOneWidget);
    expect(find.text('UNDER REVIEW'), findsOneWidget);
  });

  testWidgets(
      'a Venue tax ID can be from any country, checked as the API '
      'checks it', (tester) async {
    final countries = Completer<List<TaxCountry>>();
    when(() => repo.taxCountries()).thenAnswer((_) => countries.future);
    when(() => repo.profileCountry()).thenAnswer((_) async => 'Canada');
    when(
      () => repo.tinFormats('CA'),
    ).thenAnswer((_) async => TinFormats.tryParse(caBody));
    when(
      () => repo.tinFormats('PH'),
    ).thenAnswer((_) async => TinFormats.tryParse(phBody));
    // Start before the countries arrive: the dropdown still shows the
    // profile's country once they do.
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RoleWizardPage(roleType: 'venueFoxer'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tax-country')), findsNothing);

    countries.complete(const [
      TaxCountry(code: 'CA', name: 'Canada', phoneCode: '1'),
      TaxCountry(code: 'PH', name: 'Philippines', phoneCode: '63'),
    ]);
    await tester.pumpAndSettle();

    // Starts on the profile's country.
    expect(find.text('Canada'), findsOneWidget);
    expect(find.text('Tax ID (SIN)'), findsOneWidget);
    expect(find.text('For example 12345678-9'), findsOneWidget);

    await fillField(tester, 'Business or venue name', 'Maple Hall');
    // The contact number takes the country's code (mobile#537).
    expect(find.text('+1 '), findsOneWidget);
    await fillField(tester, 'Contact number', '416 555 0100');
    await fillField(tester, 'Complete address', '1 King St, Toronto');
    final tin = find.byKey(const Key('tax-id'));
    await tester.enterText(tin, 'ABC');
    await tester.pumpAndSettle();
    expect(
      find.text(
        "That doesn't look like a tax ID from this country. "
        'For example 12345678-9',
      ),
      findsOneWidget,
    );
    expect(button(tester, 'Next: categories').onPressed, isNull);

    await tester.enterText(tin, '12345678-9');
    await tester.pumpAndSettle();
    expect(button(tester, 'Next: categories').onPressed, isNotNull);
    expect(
      container
          .read(roleApplicationProvider('venueFoxer'))
          .draft
          .toData()['contactNumber'],
      '+14165550100',
    );

    // Another country checks the same number by its own formats.
    await tester.tap(find.byKey(const Key('tax-country')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Philippines').last);
    await tester.pumpAndSettle();
    expect(find.text('Tax ID (TIN)'), findsOneWidget);
    expect(button(tester, 'Next: categories').onPressed, isNull);
    final draft = container.read(roleApplicationProvider('venueFoxer')).draft;
    expect(draft.tinCountry, 'PH');
    expect(draft.toData()['contactNumber'], '+634165550100');
    expect(find.text('+63 '), findsOneWidget);
  });

  testWidgets('an Event Foxer can fill the city from the location', (
    tester,
  ) async {
    await open(tester, 'eventFoxer');
    await tapText(tester, 'Start');

    await tester.tap(find.byTooltip('Use my current location'));
    await tester.pumpAndSettle();

    final draft = container.read(roleApplicationProvider('eventFoxer')).draft;
    expect(draft.city, 'Cebu City');
    expect(draft.state, 'Cebu');
    expect(find.text('Cebu City'), findsOneWidget);
    expect(find.text('Cebu'), findsOneWidget);
  });

  testWidgets('a refused location says how to turn it on', (tester) async {
    locator.result = const LocateResult(LocateOutcome.denied);
    await open(tester, 'eventFoxer');
    await tapText(tester, 'Start');

    await tester.tap(find.byTooltip('Use my current location'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location is off for this app. Turn it on in Settings to use it.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('an Event Foxer documents step offers an optional portfolio', (
    tester,
  ) async {
    await open(tester, 'eventFoxer');
    await tapText(tester, 'Start');
    await fillField(
      tester,
      'About you and your event experience',
      'I run '
          'weddings',
    );
    await fillField(tester, 'City', 'Cebu City');
    await fillField(tester, 'Country', 'Philippines');
    await tester.pumpAndSettle();
    await tapText(tester, 'Next: categories');
    await tapText(tester, 'Wedding');
    await tapText(tester, 'Next: documents');

    expect(find.text('Portfolio or resume'), findsOneWidget);
    expect(
      find.text('Optional'),
      findsNWidgets(2),
      reason: 'portfolio and business registration',
    );
    expect(find.text('4 documents still to add'), findsOneWidget);
  });

  testWidgets('an Event Foxer claiming over 30 years must give a PDF CV', (
    tester,
  ) async {
    await open(tester, 'eventFoxer');
    await tapText(tester, 'Start');
    await fillField(tester, 'About you and your event experience', 'Weddings');
    await fillField(tester, 'City', 'Cebu City');
    await fillField(tester, 'Country', 'Philippines');

    final years = find.byKey(const Key('years-of-experience'));
    await tester.ensureVisible(years);
    await tester.enterText(years, '38');
    await tester.pumpAndSettle();
    await tapText(tester, 'I have more than 30 years of experience');
    await tester.enterText(years, '38');
    await tester.pumpAndSettle();
    expect(find.textContaining('38 years counts as 35+.'), findsOneWidget);
    expect(button(tester, 'Next: categories').onPressed, isNull);

    c('eventFoxer').edit((d) => d.copyWith(portfolioFile: _photo('cv.pdf')));
    await tester.pumpAndSettle();
    expect(button(tester, 'Next: categories').onPressed, isNotNull);
    await tapText(tester, 'Next: categories');
    await tapText(tester, 'Wedding');
    await tapText(tester, 'Next: documents');

    // The portfolio slot is the CV now: named so, and required.
    expect(find.text('CV with references (PDF)'), findsOneWidget);
    expect(find.text('Portfolio or resume'), findsNothing);
    expect(find.text('Optional'), findsOneWidget, reason: 'only business');
    final sent = container.read(roleApplicationProvider('eventFoxer')).draft;
    expect(sent.toData()['experience'], 38);
  });

  testWidgets('an Event Coordinator sees the Provider switch and needs years', (
    tester,
  ) async {
    await open(tester, 'eventCoordinator');

    // Reached from Provider Foxer, so the switch names kinds of work and the
    // eyebrow stays Provider Foxer (mobile#526).
    expect(find.text('What kind of work do you do?'), findsOneWidget);
    expect(find.text('Gear & services'), findsOneWidget);
    expect(find.text('Event coordination'), findsOneWidget);
    expect(find.text('PROVIDER FOXER'), findsOneWidget, reason: 'eyebrow');
    final roleTitle = RegExp('event coordinator', caseSensitive: false);
    expect(find.textContaining(roleTitle), findsNothing);
    expect(find.text('Run the logistics on event day'), findsOneWidget);

    await tapText(tester, 'Start');
    await fillField(tester, 'About you and your event experience', 'Logistics');
    await fillField(tester, 'City', 'Cebu City');
    await fillField(tester, 'Country', 'Philippines');
    await tester.pumpAndSettle();
    expect(button(tester, 'Next: categories').onPressed, isNull);

    await fillField(tester, 'Years doing events', '4');
    await tester.pumpAndSettle();
    expect(button(tester, 'Next: categories').onPressed, isNotNull);
  });

  // api#527: event coordination is a Provider specialty.
  testWidgets('someone who is not a Provider is sent to the Provider path', (
    tester,
  ) async {
    roles = const [];
    addTearDown(() => roles = const ['providerFoxer']);
    container.dispose();
    container = ProviderContainer(
      overrides: [
        roleApplicationRepositoryProvider.overrideWithValue(repo),
        deviceLocatorProvider.overrideWithValue(locator),
        authControllerProvider.overrideWith(() => _Session(roles)),
      ],
    );
    await open(tester, 'eventCoordinator');

    expect(
      find.textContaining(
        'Apply as a Provider Foxer and pick Event coordinators',
      ),
      findsOneWidget,
    );
    expect(find.text('Run the logistics on event day'), findsOneWidget);
  });

  testWidgets(
    'Start opens the Provider application with Event coordinators picked',
    (tester) async {
      roles = const [];
      addTearDown(() => roles = const ['providerFoxer']);
      container.dispose();
      container = ProviderContainer(
        overrides: [
          roleApplicationRepositoryProvider.overrideWithValue(repo),
          deviceLocatorProvider.overrideWithValue(locator),
          authControllerProvider.overrideWith(() => _Session(roles)),
        ],
      );
      tester.view
        ..physicalSize = const Size(400, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) =>
                const RoleWizardPage(roleType: 'eventCoordinator'),
          ),
          GoRoute(
            path: '/roles/apply/providerFoxer',
            builder: (_, __) => const Text('Provider application'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tapText(tester, 'Start');

      expect(find.text('Provider application'), findsOneWidget);
      final draft = container.read(providerApplicationProvider).draft;
      expect(
        draft.specializations,
        contains(ProviderApplicationDraft.coordinatorSpecialty),
      );
      expect(draft.picksCoordinator, isTrue, reason: 'asks for the clearance');
    },
  );
}
