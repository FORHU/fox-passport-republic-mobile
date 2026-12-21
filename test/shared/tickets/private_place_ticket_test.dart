import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/tickets/presentation/pages/booking_detail_page.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_cache.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// mobile#733: a ticket at a private Place (api#840). `event.place` is the one
/// source, and where it is never reaches the phone's storage.

class _MockSecure extends Mock implements FlutterSecureStorage {}

const _public = {
  'type': 'place',
  'id': 'p1',
  'name': 'Our garden',
  'city': 'Makati',
  'state': 'Metro Manila',
  'country': 'Philippines',
};
const Map<String, Object> _full = {
  ..._public,
  'addressLine': '12 Sample Street',
  'lat': 14.5547,
  'lng': 121.0244,
  'notes': 'Gate code 99',
  'archived': false,
};

Ticket _ticket(Map<String, Object?> event, {String status = 'confirmed'}) {
  final at = DateTime.now().add(const Duration(days: 2));
  return Ticket.fromBooking({
    'id': 'b1',
    'startAt': at.toUtc().toIso8601String(),
    'endAt': at.add(const Duration(hours: 4)).toUtc().toIso8601String(),
    'status': status,
    'ticketCode': 'FXP-1',
    'event': {'name': 'Garden Party', ...event},
  });
}

const _private = ['12 Sample Street', '14.55', '121.02', 'Gate code'];

Widget _card(Ticket ticket) => ProviderScope(
      retry: (_, __) => null,
      overrides: [
        displayCurrencyProvider.overrideWithValue('PHP'),
        fxRatesProvider.overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: TicketCard(ticket: ticket)),
        ),
      ),
    );

void main() {
  late SharedPreferences prefs;
  late TicketsCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = TicketsCache(StorageService(prefs, secure: _MockSecure()), 'u1');
  });

  String stored() => prefs.getString('${TicketsCache.keyPrefix}u1')!;

  group('reading a booking', () {
    test('takes everything from event.place, whatever else is sent', () {
      final t = _ticket({
        'place': _full,
        'lat': 1.0,
        'lng': 2.0,
        'venueName': 'Elsewhere',
        'venueAddress': 'Elsewhere Road',
      });
      expect((t.lat, t.lng), (14.5547, 121.0244));
      expect(t.venueName, 'Our garden');
      expect(t.venueAddress, '12 Sample Street, Makati');
      expect(t.placeNotes, 'Gate code 99');
      expect(t.isPrivatePlace, isTrue);
    });

    test('has no spot when the API leaves the private keys out', () {
      final t = _ticket({'place': _public, 'lat': 1.0, 'lng': 2.0});
      expect(t.hasPin, isFalse);
      expect(t.venueAddress, isNull);
      expect(t.placeNotes, isNull);
      expect(t.venueName, 'Our garden');
      expect(t.city, 'Makati');
    });

    test('a Venue reads as before', () {
      final venue = {
        'lat': 14.0,
        'lng': 121.0,
        'venueName': 'Sky Hall',
        'venueAddress': '1 High Street, Makati',
      };
      for (final event in [
        venue,
        {...venue, 'place': null, 'placeId': null},
      ]) {
        final t = _ticket(event);
        expect(t.hasPin, isTrue);
        expect(t.venueAddress, '1 High Street, Makati');
        expect(t.isPrivatePlace, isFalse);
      }
    });
  });

  group('what the phone keeps', () {
    test('nothing of where a private Place is', () async {
      await cache.save([
        _ticket({'place': _full}),
      ]);
      for (final secret in _private) {
        expect(stored(), isNot(contains(secret)));
      }
      final back = cache.read()!.single;
      expect(back.ticketCode, 'FXP-1');
      expect(back.venueName, 'Our garden');
      expect(back.hasPin, isFalse);
      expect(back.isPlaceWithheldOffline, isTrue);
    });

    test('nor the package pin an older API sends with a Place', () async {
      await cache.save([
        _ticket({'placeId': 'p1', 'lat': 14.5547, 'lng': 121.0244}),
      ]);
      expect(stored(), isNot(contains('14.55')));
    });

    test('a Venue whole, so directions still work offline', () async {
      await cache.save([
        _ticket({
          'lat': 14.0,
          'lng': 121.0,
          'venueName': 'Sky Hall',
          'venueAddress': '1 High Street, Makati',
        }),
      ]);
      final back = cache.read()!.single;
      expect(back.hasPin, isTrue);
      expect(back.venueAddress, '1 High Street, Makati');
      expect(back.isPlaceWithheldOffline, isFalse);
    });

    test('a copy from an older version: no spot unless it was a Venue',
        () async {
      Map<String, Object?> old(String id, String? venue) => {
            'id': id,
            'eventName': 'Old',
            'startAt': DateTime.now().toUtc().toIso8601String(),
            'endAt': DateTime.now()
                .add(const Duration(days: 1))
                .toUtc()
                .toIso8601String(),
            'lat': 14.0,
            'lng': 121.0,
            'venueName': venue,
          };
      await prefs.setString(
        '${TicketsCache.keyPrefix}u1',
        jsonEncode({
          'savedAt': DateTime.now().toUtc().toIso8601String(),
          'tickets': [old('maybe-private', null), old('venue', 'Sky Hall')],
        }),
      );
      final [unknown, venue] = cache.read()!;
      expect(unknown.hasPin, isFalse);
      expect(venue.hasPin, isTrue);
    });
  });

  group('the ticket', () {
    Future<void> show(WidgetTester tester, Ticket ticket) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_card(ticket));
      await tester.pump();
    }

    testWidgets('shows the address, its notes and directions', (tester) async {
      await show(tester, _ticket({'place': _full}));
      expect(find.text('12 Sample Street, Makati'), findsOneWidget);
      expect(find.text('Gate code 99'), findsOneWidget);
      expect(find.text('Get directions'), findsOneWidget);
    });

    testWidgets('offline, says the place needs a connection', (tester) async {
      final saved = Ticket.fromCache(
        _ticket({'place': _full}).toCache(),
        DateTime.now(),
      );
      await show(tester, saved);
      expect(find.text('Our garden'), findsOneWidget);
      expect(
        find.textContaining("location isn't saved on your phone"),
        findsOneWidget,
      );
      expect(find.text('Get directions'), findsNothing);
      expect(find.byKey(const Key('ticket-map')), findsNothing);
    });

    testWidgets('pending, shows the name and when directions appear',
        (tester) async {
      await show(tester, _ticket({'place': _public}, status: 'pending'));
      expect(find.text('Our garden'), findsOneWidget);
      expect(
        find.text('Directions appear once this booking is confirmed.'),
        findsOneWidget,
      );
    });

    testWidgets('open on screen, loses the address when the API stops it',
        (tester) async {
      var now = [
        _ticket({'place': _full}),
      ];
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            displayCurrencyProvider.overrideWithValue('PHP'),
            fxRatesProvider.overrideWith((ref) async => null),
            upcomingTicketsProvider.overrideWith((ref) async => now),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BookingDetailPage(ticket: now.single),
          ),
        ),
      );
      await tester.pump();
      const address = '12 Sample Street, Makati';
      expect(find.text(address, skipOffstage: false), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(BookingDetailPage)),
      );
      for (final after in [
        [
          _ticket({'place': _public}),
        ],
        <Ticket>[],
      ]) {
        now = after;
        container.invalidate(upcomingTicketsProvider);
        await tester.pump();
        await tester.pump();
        expect(find.text(address, skipOffstage: false), findsNothing);
        expect(find.text('Our garden', skipOffstage: false), findsOneWidget);
      }
    });
  });
}
