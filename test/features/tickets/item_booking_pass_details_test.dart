import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/pages/item_booking_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Bookings extends Mock implements ItemBookingsRepository {}

class _Changes extends Mock implements EditRequestsRepository {}

class _Chats extends Mock implements DirectChatRepository {}

ItemBookingRecord _gear({
  String? ownerName = 'Sound Co',
  bool delivery = false,
  String? place = 'Tagaytay',
  String? note = 'Ring the bell',
}) =>
    ItemBookingRecord(
      id: 'a1',
      kind: 'asset',
      title: 'PA system',
      start: DateTime(2030, 3, 5),
      end: DateTime(2030, 3, 6),
      status: 'confirmed',
      total: 3000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: 'supplier',
      citizenName: 'Mara',
      ownerName: ownerName,
      delivery: delivery,
      place: place,
      note: note,
    );

/// mobile#766: the item booking pass says who provides it, where, the note,
/// and opens a chat with the other side.
void main() {
  late _Bookings bookings;
  late _Changes changes;
  late _Chats chats;

  setUp(() {
    bookings = _Bookings();
    changes = _Changes();
    chats = _Chats();
    when(() => changes.latest('a1', kind: 'asset'))
        .thenAnswer((_) async => null);
  });

  Future<void> open(
    WidgetTester tester,
    String me,
    ItemBookingRecord booking,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => bookings.byId('asset', 'a1')).thenAnswer((_) async => booking);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) =>
              const ItemBookingDetailPage(kind: 'asset', bookingId: 'a1'),
        ),
        GoRoute(
          path: '${RouteNames.messages}/:id',
          builder: (_, state) => Text('chat ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: '${RouteNames.foxer}/:id',
          builder: (_, state) => Text('foxer ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          currentUserIdProvider.overrideWithValue(me),
          itemBookingsRepositoryProvider.overrideWithValue(bookings),
          editRequestsRepositoryProvider.overrideWithValue(changes),
          directChatRepositoryProvider.overrideWithValue(chats),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the citizen sees the Provider, where to pick up, and the note',
      (tester) async {
    await open(tester, 'citizen', _gear());
    expect(find.text('By Sound Co'), findsOneWidget);
    expect(find.text('Pick up in Tagaytay'), findsOneWidget);
    expect(find.text('Note: Ring the bell'), findsOneWidget);
    expect(find.text('Message Sound Co'), findsOneWidget);

    await tester.tap(find.byKey(const Key('item-pass-provider')));
    await tester.pumpAndSettle();
    expect(find.text('foxer supplier'), findsOneWidget);
  });

  testWidgets('a service of separate sessions lists each, not one span',
      (tester) async {
    final booking = ItemBookingRecord(
      id: 'a1',
      kind: 'service',
      title: 'Wedding band',
      start: DateTime(2030, 3, 5, 18),
      end: DateTime(2030, 3, 8, 21),
      status: 'confirmed',
      total: 6000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: 'supplier',
      sessions: [
        BookedSession(
          start: DateTime(2030, 3, 5, 18),
          end: DateTime(2030, 3, 5, 21),
        ),
        BookedSession(
          start: DateTime(2030, 3, 8, 18),
          end: DateTime(2030, 3, 8, 21),
        ),
      ],
    );
    await open(tester, 'citizen', booking);
    expect(find.byKey(const Key('item-pass-sessions')), findsOneWidget);
    expect(find.text('2 sessions'), findsOneWidget);
    expect(find.textContaining('Mar 5, 2030'), findsOneWidget);
    expect(find.textContaining('Mar 8, 2030'), findsOneWidget);
    // Never one span that reads as the days between booked too.
    expect(find.text('Mar 5, 2030 – Mar 8, 2030'), findsNothing);
  });

  testWidgets('delivered gear says where it is delivered', (tester) async {
    await open(
      tester,
      'citizen',
      _gear(delivery: true, place: '12 Mabini St, Silang', note: null),
    );
    expect(find.text('Delivered to 12 Mabini St, Silang'), findsOneWidget);
    expect(find.byKey(const Key('item-pass-note')), findsNothing);
  });

  testWidgets('Message opens the chat with the Provider', (tester) async {
    when(() => chats.startWithUser('supplier')).thenAnswer((_) async => 'c1');
    await open(tester, 'citizen', _gear());
    await tester.tap(find.byKey(const Key('item-pass-message')));
    await tester.pumpAndSettle();
    expect(find.text('chat c1'), findsOneWidget);
  });

  testWidgets('a chat that will not open says so and stays on the pass',
      (tester) async {
    when(() => chats.startWithUser('supplier'))
        .thenThrow(const ServerException('Try again later'));
    await open(tester, 'citizen', _gear());
    await tester.tap(find.byKey(const Key('item-pass-message')));
    await tester.pump();
    expect(find.text('Try again later'), findsOneWidget);
    expect(find.byKey(const Key('item-pass')), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('without a name it still offers the Provider', (tester) async {
    await open(tester, 'citizen', _gear(ownerName: null));
    expect(find.text('See the Provider'), findsOneWidget);
    expect(find.text('Message the Provider'), findsOneWidget);
  });

  testWidgets('the Provider messages the citizen, and sees no Provider row',
      (tester) async {
    when(() => chats.startWithUser('citizen')).thenAnswer((_) async => 'c2');
    await open(tester, 'supplier', _gear());
    expect(find.byKey(const Key('item-pass-provider')), findsNothing);
    expect(find.text('Message Mara'), findsOneWidget);
    await tester.tap(find.byKey(const Key('item-pass-message')));
    await tester.pumpAndSettle();
    expect(find.text('chat c2'), findsOneWidget);
  });
}
