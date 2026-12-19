import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/event/data/event_repository.dart';
import 'package:flutter_template/features/event/data/waitlist_repository.dart';
import 'package:flutter_template/features/event/domain/waitlist_status.dart';
import 'package:flutter_template/features/event/presentation/pages/event_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// A package's booking windows on mobile (mobile#646, api#675).

class _MockApi extends Mock implements ApiService {}

class _Verified extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'me',
          email: 'a@b.co',
          name: 'Ada',
          isIdentityVerified: true,
        ),
      );
}

class _Unverified extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

class _NoWaitlist extends WaitlistRepository {
  _NoWaitlist() : super(_MockApi());

  @override
  Future<WaitlistStatus> status(String templateId) async =>
      const WaitlistStatus();
}

final _priority = DateTime.utc(2027, 6);
final _public = DateTime.utc(2027, 6, 8);

EventPackage _package({DateTime? priority, DateTime? public}) =>
    EventPackage.fromJson({
      'id': 'ev1',
      'name': 'Garden Birthday',
      'estimatedTotal': 21000,
      'platformFeeAmount': 1000,
      if (priority != null) 'priorityOpenAt': priority.toIso8601String(),
      if (public != null) 'publicOpenAt': public.toIso8601String(),
    });

void main() {
  // The event page reads the config for its save and share buttons.
  setUpAll(() => AppConfig.instance = const AppConfig.dev());

  group('EventPackage.fromJson', () {
    test('reads both opening dates in UTC', () {
      final p = _package(priority: _priority, public: _public);
      expect(p.priorityOpenAt, _priority);
      expect(p.publicOpenAt, _public);
    });

    test('leaves them null when the package has none', () {
      final p = _package();
      expect(p.priorityOpenAt, isNull);
      expect(p.publicOpenAt, isNull);
    });
  });

  group('bookingOpening mirrors the API rule', () {
    final both = _package(priority: _priority, public: _public);
    BookingOpening at(
      EventPackage p,
      DateTime now, {
      required bool verified,
    }) =>
        p.bookingOpening(identityVerified: verified, now: now);

    test('no window: open to everyone, verified or not', () {
      final none = _package();
      expect(at(none, _priority, verified: false).isOpen, isTrue);
      expect(at(none, _priority, verified: true).isOpen, isTrue);
    });

    test('public date only: closed before it, open from it exactly', () {
      final publicOnly = _package(public: _public);
      final before = _public.subtract(const Duration(minutes: 1));
      expect(
        at(publicOnly, before, verified: true),
        BookingOpening.closed(opensAt: _public),
      );
      expect(at(publicOnly, _public, verified: false).isOpen, isTrue);
    });

    test('before the priority date: closed for both, each from their date', () {
      final before = _priority.subtract(const Duration(days: 1));
      expect(
        at(both, before, verified: true),
        BookingOpening.closed(opensAt: _priority),
      );
      expect(
        at(both, before, verified: false),
        BookingOpening.closed(opensAt: _public),
      );
    });

    test('exactly at the priority date: a verified Citizen can book', () {
      expect(
        at(both, _priority, verified: true),
        const BookingOpening.open(earlyAccess: true),
      );
      expect(
        at(both, _priority, verified: false),
        BookingOpening.closed(opensAt: _public, verifiedCanBookNow: true),
      );
    });

    test('in the priority window: verified open, unverified waits', () {
      final during = _priority.add(const Duration(days: 2));
      expect(at(both, during, verified: true).isOpen, isTrue);
      expect(at(both, during, verified: false).isOpen, isFalse);
    });

    test('exactly at the public date, and after: open to everyone', () {
      expect(at(both, _public, verified: false), const BookingOpening.open());
      final after = _public.add(const Duration(days: 1));
      expect(at(both, after, verified: false).isOpen, isTrue);
      expect(at(both, after, verified: true).earlyAccess, isFalse);
    });

    test('a local time is compared as the same instant', () {
      expect(at(both, _public.toLocal(), verified: false).isOpen, isTrue);
    });
  });

  group('UserModel identity verification', () {
    test('is read from identityVerifiedAt (/profile)', () {
      final verified = UserModel.fromJson(const {
        'id': 'u1',
        'email': 'a@b.co',
        'name': 'Ada',
        'identityVerifiedAt': '2026-11-01T00:00:00.000Z',
      });
      expect(verified.isIdentityVerified, isTrue);

      final not = UserModel.fromJson(const {
        'id': 'u1',
        'email': 'a@b.co',
        'name': 'Ada',
        'identityVerifiedAt': null,
      });
      expect(not.isIdentityVerified, isFalse);
    });

    test('is not inferred from a verified email', () {
      final emailOnly = UserModel.fromJson(const {
        'id': 'u1',
        'email': 'a@b.co',
        'name': 'Ada',
        'isEmailVerified': true,
      });
      expect(emailOnly.isIdentityVerified, isFalse);
    });

    test('survives being stored and read back', () {
      final stored = UserModel.fromJson(const {
        'id': 'u1',
        'email': 'a@b.co',
        'name': 'Ada',
        'identityVerifiedAt': '2026-11-01T00:00:00.000Z',
      }).withToken('t').toJson();
      expect(UserModel.fromJson(stored).isIdentityVerified, isTrue);
    });
  });

  group('the package page', () {
    Future<void> open(
      WidgetTester tester, {
      required EventPackage package,
      required bool verified,
    }) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            eventPackageProvider.overrideWith((ref, item) async => package),
            waitlistRepositoryProvider.overrideWithValue(_NoWaitlist()),
            authControllerProvider
                .overrideWith(verified ? _Verified.new : _Unverified.new),
            displayCurrencyProvider.overrideWithValue('PHP'),
            fxRatesProvider.overrideWith((ref) async => null),
            profileLocationProvider
                .overrideWith((ref) async => const ProfileLocation()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: EventDetailPage(
              item: CatalogItem(
                id: 'ev1',
                kind: CatalogKind.events,
                title: 'Garden Birthday',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    VoidCallback? bookButton(WidgetTester tester) => tester
        .widget<FoxButton>(
          find.ancestor(
            of: find.textContaining("I'm in"),
            matching: find.byType(FoxButton),
          ),
        )
        .onPressed;

    // The page uses the clock, so the window is placed around now.
    final now = DateTime.now().toUtc();
    final inPriorityWindow = _package(
      priority: now.subtract(const Duration(days: 1)),
      public: now.add(const Duration(days: 3)),
    );

    testWidgets('no window: books as before, nothing said about opening', (
      tester,
    ) async {
      await open(tester, package: _package(), verified: false);
      expect(find.textContaining('Booking opens'), findsNothing);
      expect(find.textContaining('verified ID'), findsNothing);
      expect(bookButton(tester), isNotNull);
    });

    testWidgets('unverified in the priority window: waits, button disabled', (
      tester,
    ) async {
      await open(tester, package: inPriorityWindow, verified: false);
      expect(
        find.textContaining('Citizens with a verified ID can book now.'),
        findsOneWidget,
      );
      expect(bookButton(tester), isNull);
    });

    testWidgets('verified in the priority window: can book now', (
      tester,
    ) async {
      await open(tester, package: inPriorityWindow, verified: true);
      expect(
        find.textContaining('Your ID is verified, so you can book now.'),
        findsOneWidget,
      );
      expect(bookButton(tester), isNotNull);
    });

    testWidgets('before the priority date: unverified sees both dates', (
      tester,
    ) async {
      await open(
        tester,
        package: _package(
          priority: now.add(const Duration(days: 2)),
          public: now.add(const Duration(days: 5)),
        ),
        verified: false,
      );
      expect(
        find.textContaining('Citizens with a verified ID can book from'),
        findsOneWidget,
      );
      expect(bookButton(tester), isNull);
    });

    testWidgets('before the priority date: verified sees their date', (
      tester,
    ) async {
      await open(
        tester,
        package: _package(
          priority: now.add(const Duration(days: 2)),
          public: now.add(const Duration(days: 5)),
        ),
        verified: true,
      );
      expect(find.textContaining('Booking opens for you on'), findsOneWidget);
      expect(bookButton(tester), isNull);
    });

    testWidgets('after the public date: open to everyone', (tester) async {
      await open(
        tester,
        package: _package(
          priority: now.subtract(const Duration(days: 5)),
          public: now.subtract(const Duration(days: 1)),
        ),
        verified: false,
      );
      expect(find.textContaining('Booking opens'), findsNothing);
      expect(bookButton(tester), isNotNull);
    });
  });
}
