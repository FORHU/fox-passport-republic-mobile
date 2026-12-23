import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Bookings extends Mock implements ItemBookingsRepository {}

class _Chats extends Mock implements DirectChatRepository {}

const _receipt = BookingReceipt(
  id: 's1',
  reference: 's1',
  totalAmount: 8000,
  currency: 'PHP',
  needsApproval: false,
);

ItemBookingRecord _booking({String ownerId = 'provider'}) => ItemBookingRecord(
      id: 's1',
      kind: 'service',
      title: 'Wedding photographer',
      start: DateTime(2030, 3, 5),
      end: DateTime(2030, 3, 5),
      status: 'confirmed',
      total: 8000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: ownerId,
    );

/// After paying for gear or a service, "You're booked" leads on: to the
/// booking itself or to a chat with its Provider.
void main() {
  late _Bookings bookings;
  late _Chats chats;

  setUp(() {
    bookings = _Bookings();
    chats = _Chats();
  });

  Future<void> open(
    WidgetTester tester, {
    BookingReceipt receipt = _receipt,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Text('started here'),
          routes: [
            GoRoute(
              path: 'booked',
              builder: (context, _) => ItemBookedView(
                receipt: receipt,
                kind: 'service',
                l10n: AppLocalizations.of(context)!,
                locale: 'en',
              ),
            ),
          ],
        ),
        GoRoute(
          path: '${RouteNames.itemBookingPass}/:kind/:id',
          builder: (_, state) {
            final p = state.pathParameters;
            return Text('pass ${p['kind']} ${p['id']}');
          },
        ),
        GoRoute(
          path: '${RouteNames.messages}/:id',
          builder: (_, state) => Text('chat ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemBookingsRepositoryProvider.overrideWithValue(bookings),
          directChatRepositoryProvider.overrideWithValue(chats),
        ],
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    unawaited(router.push('/booked'));
    await tester.pumpAndSettle();
  }

  testWidgets('See your booking opens its pass in place of this page', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('item-booked-pass')));
    await tester.pumpAndSettle();
    expect(find.text('pass service s1'), findsOneWidget);
  });

  testWidgets('Message the Provider opens the chat with its owner', (
    tester,
  ) async {
    when(() => bookings.byId('service', 's1'))
        .thenAnswer((_) async => _booking());
    when(() => chats.startWithUser('provider')).thenAnswer((_) async => 'c1');
    await open(tester);
    expect(find.text('Message the Provider'), findsOneWidget);
    await tester.tap(find.byKey(const Key('item-booked-message')));
    await tester.pumpAndSettle();
    expect(find.text('chat c1'), findsOneWidget);
  });

  testWidgets('a chat that will not open says so and stays on the screen', (
    tester,
  ) async {
    when(() => bookings.byId('service', 's1'))
        .thenAnswer((_) async => _booking(ownerId: ''));
    await open(tester);
    await tester.tap(find.byKey(const Key('item-booked-message')));
    await tester.pump();
    expect(find.text("We couldn't open the chat. Try again."), findsOneWidget);
    expect(find.byKey(const Key('item-booked-pass')), findsOneWidget);
    verifyNever(() => chats.startWithUser(any()));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('Done goes back to where the booking started', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('item-booked-done')));
    await tester.pumpAndSettle();
    expect(find.text('started here'), findsOneWidget);
  });

  testWidgets('a sample booking has only Done', (tester) async {
    await open(
      tester,
      receipt: const BookingReceipt(
        id: 'sample-item-booking',
        reference: '#0000SAMPLE',
        totalAmount: 500,
        currency: 'PHP',
        needsApproval: false,
        isSample: true,
      ),
    );
    expect(find.byKey(const Key('item-booked-pass')), findsNothing);
    expect(find.byKey(const Key('item-booked-message')), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await open(tester, size: const Size(320, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('item-booked-done')), findsOneWidget);
  });
}
