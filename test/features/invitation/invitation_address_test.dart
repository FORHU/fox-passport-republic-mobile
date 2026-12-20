import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';
import 'package:flutter_template/features/invitation/presentation/pages/invitation_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/navigation/return_after_sign_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#733: a private Place's address on an invitation (api#840).

class _MockApi extends Mock implements ApiService {}

class _Auth extends AuthController {
  _Auth(this._id);

  final String? _id;

  static AuthState _as(String? id) => AuthState(
        user: id == null
            ? null
            : UserEntity(id: id, email: 'a@example.com', name: 'Gavi'),
      );

  @override
  AuthState build() => _as(_id);

  // A test's shorthand for signing in or out.
  // ignore: use_setters_to_change_properties
  void become(String? id) => state = _as(id);
}

const _address = '12 Sample Street';
const Object _unset = Object();

Map<String, Object?> _going({
  String? address,
  Object? status = _unset,
  String? link,
  bool hasAccount = true,
  String answer = 'accepted',
}) =>
    {
      'data': {
        'event': {
          'name': 'Garden Party',
          'startAt': '2026-12-13T08:00:00.000Z',
          'city': 'Makati',
          'placeName': 'Our garden',
        },
        'hostFirstName': 'Rina',
        'status': answer,
        'eventCancelled': false,
        'hasAccount': hasAccount,
        'inviteEmail': hasAccount ? null : 'g***@example.com',
        'address': address,
        if (status != _unset) 'addressStatus': status,
        if (link != null) 'accountLink': link,
      },
    };

ServerException _started([Map<String, Object?> body = const {}]) =>
    ServerException('started', statusCode: 409, body: body);

void main() {
  group('InvitationAddress', () {
    InvitationAddress read(Object? status, {bool accepted = true}) =>
        InvitationAddress.parse(
          {'address': _address, if (status != _unset) 'addressStatus': status},
          accepted: accepted,
        );

    test('knows the five answers, and the address only with "visible"', () {
      expect(read('visible').line, _address);
      for (final (name, status) in [
        ('accept', AddressStatus.accept),
        ('sign_in', AddressStatus.signIn),
        ('link_account', AddressStatus.linkAccount),
        ('unavailable', AddressStatus.unavailable),
        ('something_new', AddressStatus.unavailable),
      ]) {
        expect(read(name).status, status, reason: name);
        expect(read(name).line, isNull, reason: name);
      }
    });

    test('reads the API deployed today, which sends no status', () {
      expect(read(_unset).line, _address);
      expect(read(_unset, accepted: false).status, AddressStatus.accept);
      expect(
        InvitationAddress.parse(const {'address': null}, accepted: true).status,
        AddressStatus.unavailable,
      );
      expect(InvitationAddress.fromClosed(const {'code': 'X'}), isNull);
      expect(InvitationAddress.fromClosed(null), isNull);
    });
  });

  group('the invitation page', () {
    late _MockApi api;
    late ProviderContainer container;
    setUp(() => api = _MockApi());

    Future<void> open(
      WidgetTester tester, {
      String? as = 'u1',
      InvitationSource source = const InvitationSource.token('tok'),
    }) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      container = ProviderContainer(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(() => _Auth(as)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => InvitationPage(source: source),
                ),
                GoRoute(
                  path: '/login',
                  builder: (_, __) => const Text('the login page'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void answers(Map<String, Object?> body) =>
        when(() => api.get(any())).thenAnswer((_) async => body);

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 5));
    }

    testWidgets('visible: the address and a map link', (tester) async {
      answers(_going(address: _address, status: 'visible'));
      await open(tester);
      expect(find.textContaining(_address), findsOneWidget);
      expect(find.text('Open in Maps'), findsOneWidget);
      expect(find.textContaining('once you say yes'), findsNothing);
      await close(tester);
    });

    testWidgets('accept: comes with a yes', (tester) async {
      answers(_going(status: 'accept', answer: 'declined'));
      await open(tester);
      expect(find.text('Exact address once you say yes'), findsOneWidget);
    });

    testWidgets('sign_in: opens the login, and remembers the way back',
        (tester) async {
      answers(_going(status: 'sign_in'));
      await open(tester, as: null);
      await tester.tap(find.text('Sign in to see the address'));
      await tester.pumpAndSettle();
      expect(find.text('the login page'), findsOneWidget);
      expect(container.read(returnAfterSignInProvider).take(), '/invite/tok');
      expect(container.read(returnAfterSignInProvider).take(), isNull);
    });

    testWidgets('link_account: one tap links it, with no second yes asked',
        (tester) async {
      answers(_going(status: 'link_account', hasAccount: false));
      await open(tester);
      expect(find.textContaining("You've already said yes"), findsOneWidget);
      expect(find.text("I'm going"), findsNothing);

      final linked = _going(address: _address, status: 'visible');
      when(() => api.patch(any(), any())).thenAnswer((_) async => linked);
      answers(linked);
      await tester.tap(find.text('Link to my account'));
      await tester.pumpAndSettle();

      verify(
        () => api.patch('/invitations/tok/respond', {'status': 'accepted'}),
      ).called(1);
      expect(find.textContaining(_address), findsOneWidget);
      expect(find.text('Link to my account'), findsNothing);
      await close(tester);
    });

    testWidgets('link_account from the in-app notice links by the guest id',
        (tester) async {
      // The API says hasAccount here: the reader is signed in.
      answers(_going(status: 'link_account'));
      await open(tester, source: const InvitationSource.guest('g1'));
      when(() => api.patch(any(), any())).thenAnswer((_) async => {'x': 1});
      answers(_going(address: _address, status: 'visible'));
      await tester.tap(find.text('Link to my account'));
      await tester.pumpAndSettle();
      verify(
        () => api.patch(
          '/bookings/attendees/g1/respond',
          {'status': 'accepted'},
        ),
      ).called(1);
      expect(find.textContaining(_address), findsOneWidget);
      await close(tester);
    });

    testWidgets("link_account: says so when this account can't hold it",
        (tester) async {
      final still = _going(status: 'link_account', hasAccount: false);
      answers(still);
      await open(tester);
      when(() => api.patch(any(), any())).thenAnswer((_) async => still);
      await tester.tap(find.text('Link to my account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining("can't be linked"), findsOneWidget);
      await close(tester);
    });

    testWidgets('unavailable: the place and city, nothing promised',
        (tester) async {
      answers(_going(address: _address, status: 'unavailable'));
      await open(tester);
      expect(find.text('Our garden · Makati'), findsOneWidget);
      expect(find.textContaining(_address), findsNothing);
      expect(find.textContaining('xact address'), findsNothing);
    });

    testWidgets('the API deployed today: no address after a yes says nothing',
        (tester) async {
      answers(_going());
      await open(tester);
      expect(find.textContaining('xact address'), findsNothing);
    });

    testWidgets('once it has started, an accepted guest still gets there',
        (tester) async {
      when(() => api.get(any())).thenThrow(
        _started({'addressStatus': 'link_account'}),
      );
      await open(tester);
      expect(find.textContaining('already started'), findsOneWidget);
      expect(find.text("I'm going"), findsNothing);

      when(() => api.patch(any(), any())).thenAnswer(
        (_) async => _going(address: _address, status: 'visible'),
      );
      when(() => api.get(any())).thenThrow(
        _started({'address': _address, 'addressStatus': 'visible'}),
      );
      await tester.tap(find.text('Link to my account'));
      await tester.pumpAndSettle();
      expect(find.text(_address), findsOneWidget);
      expect(find.textContaining('already started'), findsOneWidget);
      await close(tester);
    });

    testWidgets('once it has started, a refusal is said plainly',
        (tester) async {
      when(() => api.get(any())).thenThrow(
        _started({'addressStatus': 'link_account'}),
      );
      when(() => api.patch(any(), any())).thenThrow(_started());
      await open(tester);
      await tester.tap(find.text('Link to my account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining("can't be linked"), findsOneWidget);
      await close(tester);
    });

    testWidgets('another account never sees what this one was sent',
        (tester) async {
      answers(_going(address: _address, status: 'visible'));
      await open(tester);
      expect(find.textContaining(_address), findsOneWidget);

      // The connection is slow: the old answer must not stay up meanwhile.
      when(() => api.get(any())).thenAnswer(
        (_) => Future.delayed(
          const Duration(seconds: 3),
          () => _going(status: 'sign_in'),
        ),
      );
      (container.read(authControllerProvider.notifier) as _Auth).become(null);
      await tester.pump();
      await tester.pump();
      expect(find.textContaining(_address), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see the address'), findsOneWidget);
    });

    testWidgets('drops an address the API stops sending', (tester) async {
      answers(_going(address: _address, status: 'visible'));
      await open(tester);
      answers(_going(status: 'unavailable'));
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining(_address), findsNothing);
      expect(find.text("You're going"), findsOneWidget);
    });

    testWidgets('a started event drops its address when the API does',
        (tester) async {
      when(() => api.get(any())).thenThrow(
        _started({'address': _address, 'addressStatus': 'visible'}),
      );
      await open(tester);
      expect(find.text(_address), findsOneWidget);

      when(() => api.get(any())).thenThrow(
        _started({'addressStatus': 'unavailable'}),
      );
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.text(_address), findsNothing);
      expect(find.textContaining('already started'), findsOneWidget);
    });

    testWidgets(
        'a removed guest loses the address at the next read, and is '
        'asked once', (tester) async {
      answers(_going(address: _address, status: 'visible'));
      await open(tester);
      clearInteractions(api);
      when(() => api.get(any())).thenAnswer(
        (_) async => throw const ServerException('nope', statusCode: 404),
      );
      await tester.pump(const Duration(minutes: 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining(_address), findsNothing);
      expect(find.textContaining("doesn't work any more"), findsOneWidget);
      await tester.pump(const Duration(minutes: 2));
      verify(() => api.get(any())).called(1);
    });

    testWidgets('another email: asks the host, then waits for the answer',
        (tester) async {
      Map<String, Object?> other(String link) =>
          _going(status: 'link_account', link: link, hasAccount: false);
      answers(other('needs_approval'));
      await open(tester);
      expect(find.text('Link to my account'), findsNothing);
      expect(find.textContaining('a different email'), findsOneWidget);

      when(() => api.patch(any(), any()))
          .thenAnswer((_) async => other('pending'));
      answers(other('pending'));
      await tester.tap(find.text('Ask the host'));
      await tester.pumpAndSettle();
      verify(
        () => api.patch('/invitations/tok/respond', {'status': 'accepted'}),
      ).called(1);
      expect(find.textContaining('once they do'), findsOneWidget);
      expect(find.text('Ask the host'), findsNothing);
      expect(find.textContaining(_address), findsNothing);

      // Approved while it is open.
      answers(_going(address: _address, status: 'visible', link: 'linked'));
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining(_address), findsOneWidget);
      await close(tester);
    });

    testWidgets('another email, declined: says so, nothing to press',
        (tester) async {
      answers(
        _going(status: 'link_account', link: 'declined', hasAccount: false),
      );
      await open(tester);
      expect(find.textContaining("didn't approve"), findsOneWidget);
      expect(find.text('Ask the host'), findsNothing);
      expect(find.text('Link to my account'), findsNothing);
    });

    testWidgets('another email can ask once the event has started',
        (tester) async {
      when(() => api.get(any())).thenThrow(
        _started(
          {'addressStatus': 'link_account', 'accountLink': 'needs_approval'},
        ),
      );
      await open(tester);
      when(() => api.patch(any(), any())).thenAnswer(
        (_) async => _going(
          status: 'link_account',
          link: 'pending',
          hasAccount: false,
        ),
      );
      when(() => api.get(any())).thenThrow(
        _started({'addressStatus': 'link_account', 'accountLink': 'pending'}),
      );
      await tester.tap(find.text('Ask the host'));
      await tester.pumpAndSettle();
      expect(find.textContaining('once they do'), findsOneWidget);
      expect(find.text('Ask the host'), findsNothing);
      await close(tester);
    });
  });
}
