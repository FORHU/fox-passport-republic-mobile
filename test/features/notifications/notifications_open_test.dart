import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/config/environment.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/features/notifications/presentation/pages/notifications_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

UserNotification _note(
  String id, {
  String? link,
  bool read = false,
  String title = 'Something happened',
  String type = 'booking_update',
}) =>
    UserNotification(
      id: id,
      type: type,
      title: title,
      message: '',
      createdAt: DateTime(2026, 10, 19, 9),
      isRead: read,
      link: link,
    );

/// Serves a fixed list and records what was marked read.
class _FakeNotifications extends NotificationsRepository {
  _FakeNotifications(this.items, {this.failMarkRead = false})
      : super(_MockApi());

  final List<UserNotification> items;
  final bool failMarkRead;
  final marked = <String>[];
  int loads = 0;

  @override
  Future<NotificationInbox> load() async {
    loads++;
    return NotificationInbox(
      notifications: items,
      unreadCount: items.where((n) => !n.isRead).length,
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    if (failMarkRead) throw Exception('offline');
    marked.add(id);
  }
}

Future<void> _open(WidgetTester tester, _FakeNotifications repo) async {
  final router = GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsPage(),
      ),
      GoRoute(path: '/tickets', builder: (_, __) => const Text('TICKETS')),
      GoRoute(path: '/messages', builder: (_, __) => const Text('MESSAGES')),
      GoRoute(
        path: '/messages/:id',
        builder: (_, s) => Text('CHAT ${s.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/event/:id',
        builder: (_, s) => Text('EVENT ${s.pathParameters['id']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null,
      overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('notificationRoute', () {
    test('a booking goes to Tickets', () {
      expect(notificationRoute('/booking/b1'), '/tickets');
      expect(notificationRoute('/bookings/b1'), '/tickets');
      // Gear and services open that booking's own page.
      expect(
        notificationRoute('/booking/fulfillment/asset/b1'),
        '/bookings/item/asset/b1',
      );
    });

    test('a change to answer opens it, not Tickets (mobile#746)', () {
      String? routeOf(String type, String link) => notificationRoute(
            UserNotification.fromJson({
              'id': 'n1',
              'type': type,
              'createdAt': '2026-12-21T00:00:00Z',
              'metadata': {'link': link},
            }).link,
          );
      expect(
        routeOf('booking_edit_requested', '/booking/b1'),
        '/venue-booking-change/b1',
      );
      // Gear and services are answered on their own booking's page.
      expect(
        routeOf('booking_edit_requested', '/booking/fulfillment/asset/a1'),
        '/bookings/item/asset/a1',
      );
      // The citizen's own news about it stays in Tickets.
      expect(routeOf('booking_edit_approved', '/booking/b1'), '/tickets');
      expect(routeOf('booking_edit_expired', '/booking/b1'), '/tickets');
    });

    test('a conversation opens that chat, other message links the list', () {
      expect(notificationRoute('/messages?conversationId=c9'), '/messages/c9');
      expect(notificationRoute('/messages?userId=u2'), '/messages');
      expect(notificationRoute('/messages'), '/messages');
    });

    test('the passport and the calendar open their tabs', () {
      expect(notificationRoute('/user/passport'), '/passport');
      expect(notificationRoute('/user/agreements/a1'), isNull);
      expect(notificationRoute('/calendar'), '/tickets?segment=calendar');
    });

    test('an event, a person and the web app pages under /user (api#600)', () {
      expect(notificationRoute('/event/t1'), '/event/t1');
      expect(notificationRoute('/user/u123'), '/citizen/u123');
      expect(notificationRoute('/user/rewards'), RouteNames.rewards);
      expect(notificationRoute('/user/settings'), RouteNames.settings);
    });

    test('verification and role applications (api#600)', () {
      expect(notificationRoute('/kyc'), RouteNames.identity);
      expect(notificationRoute('/foxer/apply'), RouteNames.roles);
      expect(notificationRoute('/foxer/resubmit/r1'), '/roles/resubmit/r1');
    });

    test('a package and the Space lists (api#600)', () {
      expect(
        notificationRoute('/creator-dashboard/events/t1/edit'),
        RouteNames.packageStatus('t1'),
      );
      expect(
        notificationRoute('/creator-dashboard/events'),
        RouteNames.spaceEventList,
      );
      expect(
        notificationRoute('/creator-dashboard/venues'),
        RouteNames.spaceVenueVenues,
      );
      expect(
        notificationRoute('/creator-dashboard/events?eventId=e1'),
        RouteNames.bookedEvent('e1'),
      );
    });

    test('links with no screen in the app map to nothing', () {
      expect(notificationRoute(null), isNull);
      expect(notificationRoute(''), isNull);
      expect(notificationRoute('/host/bookings/b1'), isNull);
      expect(notificationRoute('/invoices/i1'), isNull);
      // A screen that depends on the user's role, or none here (api#600).
      expect(notificationRoute('/foxer/affiliations'), isNull);
      expect(notificationRoute('/foxer/marketplace-requests'), isNull);
      expect(notificationRoute('/creator-dashboard'), isNull);
      expect(notificationRoute('/creator-dashboard/partnerships'), isNull);
      expect(notificationRoute('/creator-dashboard/services'), isNull);
      expect(notificationRoute('/republic/investments'), isNull);
    });
  });

  group('UserNotification', () {
    Map<String, dynamic> json(Object? metadata) => {
          'id': 'n1',
          'type': 't',
          'title': 'T',
          'message': 'M',
          'isRead': false,
          'createdAt': '2026-10-19T09:00:00.000Z',
          'metadata': metadata,
        };

    test('reads the link from metadata', () {
      final n = UserNotification.fromJson(json({'link': '/booking/b1'}));
      expect(n.link, '/booking/b1');
    });

    test('has no link without metadata or with a blank one', () {
      expect(UserNotification.fromJson(json(null)).link, isNull);
      expect(UserNotification.fromJson(json({'link': ''})).link, isNull);
      expect(UserNotification.fromJson(json({'link': 7})).link, isNull);
    });
  });

  group('a Republic notification', () {
    UserNotification note(String type, Map<String, Object?> metadata) =>
        UserNotification.fromJson({
          'id': 'n1',
          'type': type,
          'title': 'T',
          'message': 'M',
          'isRead': false,
          'createdAt': '2026-10-19T09:00:00.000Z',
          'metadata': metadata,
        });

    test('a reaction opens the post', () {
      final n = note('feed:like', {'postId': 'p1', 'reactorId': 'u2'});
      expect(n.link, '/republic?postId=p1');
      expect(notificationRoute(n.link), '/republic/post/p1');
    });

    test('a comment or a mention in one opens the post and its comments', () {
      final comment = note('feed:comment', {'postId': 'p1', 'commentId': 'c1'});
      expect(notificationRoute(comment.link), '/republic/post/p1?comments=1');
      final mention = note('feed:mention', {'postId': 'p1', 'commentId': 'c1'});
      expect(notificationRoute(mention.link), '/republic/post/p1?comments=1');
      // Mentioned in the post itself: no comment to look at.
      expect(
        notificationRoute(note('feed:mention', {'postId': 'p1'}).link),
        '/republic/post/p1',
      );
    });

    test('a link the server sends wins, and no post means no link', () {
      expect(
        note('feed:like', {'postId': 'p1', 'link': '/booking/b1'}).link,
        '/booking/b1',
      );
      expect(note('feed:like', {'reactorId': 'u2'}).link, isNull);
      expect(note('booking', {'postId': 'p1'}).link, isNull);
    });
  });

  group('NotificationsPage', () {
    testWidgets('opens Foxer agreement notifications on the web agreement page',
        (
      tester,
    ) async {
      AppConfig.instance = const AppConfig(
        environment: Environment.dev,
        appName: 'Test',
        baseUrl: 'http://localhost',
        webAppUrl: 'https://foxpassport.test',
      );
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      String? openedUrl;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async {
          if (call.method == 'launch') {
            openedUrl =
                (call.arguments as Map<Object?, Object?>)['url'] as String?;
          }
          return true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      final repo = _FakeNotifications([
        _note('n1', link: '/user/agreements/agreement-1', read: true),
      ]);
      await _open(tester, repo);
      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();

      expect(openedUrl, 'https://foxpassport.test/user/agreements/agreement-1');
    });

    testWidgets('tapping an unread chat notification marks it and opens it', (
      tester,
    ) async {
      final repo = _FakeNotifications([
        _note('n1', link: '/messages?conversationId=c9'),
      ]);
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();

      expect(repo.marked, ['n1']);
      expect(find.text('CHAT c9'), findsOneWidget);
    });

    testWidgets('a booking notification opens Tickets, even when read', (
      tester,
    ) async {
      final repo = _FakeNotifications([
        _note('n1', link: '/booking/b1', read: true),
      ]);
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();

      expect(repo.marked, isEmpty);
      expect(find.text('TICKETS'), findsOneWidget);
    });

    testWidgets('an event opens over the list, and Back returns to it', (
      tester,
    ) async {
      final repo = _FakeNotifications([_note('n1', link: '/event/t1')]);
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();
      expect(find.text('EVENT t1'), findsOneWidget);

      final context = tester.element(find.text('EVENT t1'));
      GoRouter.of(context).pop();
      await tester.pumpAndSettle();
      expect(find.text('Something happened'), findsOneWidget);
    });

    testWidgets('a guest taken off an event is told why nothing opens', (
      tester,
    ) async {
      final repo = _FakeNotifications([
        _note('n1', type: UserNotification.publicEventRemovedType),
      ]);
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pump();

      expect(repo.marked, ['n1']);
      expect(
        find.text("You're no longer on this event's guest list."),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('one with no screen is only marked read', (tester) async {
      final repo = _FakeNotifications([
        _note('n1', link: '/foxer/affiliations'),
      ]);
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();

      expect(repo.marked, ['n1']);
      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('a failed mark-as-read is shown and does not navigate', (
      tester,
    ) async {
      final repo = _FakeNotifications(
        [
          _note('n1', link: '/booking/b1'),
        ],
        failMarkRead: true,
      );
      await _open(tester, repo);

      await tester.tap(find.text('Something happened'));
      await tester.pumpAndSettle();

      expect(
        find.text("We couldn't update your notifications. Try again."),
        findsOneWidget,
      );
      expect(find.text('TICKETS'), findsNothing);
    });

    testWidgets('an empty inbox can still be pulled to refresh', (
      tester,
    ) async {
      final repo = _FakeNotifications([]);
      await _open(tester, repo);
      expect(find.text("You're all caught up."), findsOneWidget);
      final before = repo.loads;

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(repo.loads, greaterThan(before));
    });
  });
}
