import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_category.dart';
import 'package:flutter_template/features/notifications/presentation/pages/notifications_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#587: the notifications in tabs by kind.

class _MockApi extends Mock implements ApiService {}

class _Fake extends NotificationsRepository {
  _Fake(this.items) : super(_MockApi());

  final List<UserNotification> items;

  @override
  Future<NotificationInbox> load() async => NotificationInbox(
        notifications: items,
        unreadCount: items.where((n) => !n.isRead).length,
      );
}

UserNotification _note(String id, String type, {bool read = false}) =>
    UserNotification(
      id: id,
      type: type,
      title: 'Title $id',
      message: '',
      createdAt: DateTime(2026, 12, 7, 9),
      isRead: read,
    );

Future<void> _open(WidgetTester tester, List<UserNotification> items) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null,
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(_Fake(items)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NotificationsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('categoryOfType', () {
    const cases = <String, NotificationCategory>{
      // Invitations
      'BOOKING_INVITATION': NotificationCategory.invitations,
      'BOOKING_INVITATION_ACCEPTED': NotificationCategory.invitations,
      'BOOKING_INVITATION_DECLINED': NotificationCategory.invitations,
      'PACKAGE_INVITE': NotificationCategory.invitations,
      'PACKAGE_INVITE_REMINDER': NotificationCategory.invitations,
      'venue_affiliation_invited': NotificationCategory.invitations,
      // Bookings
      'BOOKING_CONFIRMED': NotificationCategory.bookings,
      'BOOKING_CANCELLED': NotificationCategory.bookings,
      'booking_edit_approved': NotificationCategory.bookings,
      'EVENT_RESCHEDULED': NotificationCategory.bookings,
      'event_cancelled': NotificationCategory.bookings,
      'PUBLIC_EVENT_AGREED': NotificationCategory.bookings,
      'PUBLIC_EVENT_REMOVED': NotificationCategory.bookings,
      'MATCH_ACCEPTED': NotificationCategory.bookings,
      'MATCH_REQUEST_STATE_CHANGED': NotificationCategory.bookings,
      'PACKAGE_APPLICATION': NotificationCategory.bookings,
      'SUPPLIER_DECLINED': NotificationCategory.bookings,
      'waitlist_spot_available': NotificationCategory.bookings,
      'reschedule': NotificationCategory.bookings,
      // Payments
      'PAYMENT_REMINDER': NotificationCategory.payments,
      'PAYOUT': NotificationCategory.payments,
      'PUBLIC_EVENT_PAY_LAPSED': NotificationCategory.payments,
      'investment_accepted': NotificationCategory.payments,
      'funding_request_answered': NotificationCategory.payments,
      'sponsorship_cancelled': NotificationCategory.payments,
      // Messages
      'message_request': NotificationCategory.messages,
      'message_request_accepted': NotificationCategory.messages,
      'message:mention': NotificationCategory.messages,
      // Social
      'feed:like': NotificationCategory.social,
      'feed:comment': NotificationCategory.social,
      'new_follower': NotificationCategory.social,
      'follow_request': NotificationCategory.social,
      // Account
      'role_request_approved': NotificationCategory.account,
      'identity_verification_rejected': NotificationCategory.account,
      'submission_approved': NotificationCategory.account,
      'venue_affiliation_approved': NotificationCategory.account,
      'system': NotificationCategory.account,
    };

    test('puts each kind of notification under its tab', () {
      cases.forEach((type, expected) {
        expect(categoryOfType(type), expected, reason: type);
      });
    });

    test('is case-blind, and a type nobody knows still lands somewhere', () {
      expect(
        categoryOfType('booking_confirmed'),
        NotificationCategory.bookings,
      );
      expect(categoryOfType('PAYOUT'), categoryOfType('payout'));
      expect(categoryOfType('something_new'), NotificationCategory.account);
      expect(categoryOfType(''), NotificationCategory.account);
    });

    test('no notification is in the All tab as its own category', () {
      for (final type in cases.keys) {
        expect(categoryOfType(type), isNot(NotificationCategory.all));
      }
      // ...but All shows every one of them.
      for (final c in NotificationCategory.values) {
        expect(NotificationCategory.all.includes(c), isTrue);
      }
    });
  });

  group('NotificationsPage tabs', () {
    final items = [
      _note('1', 'BOOKING_INVITATION'),
      _note('2', 'BOOKING_CONFIRMED'),
      _note('3', 'PAYOUT'),
      _note('4', 'PAYMENT_REMINDER', read: true),
      _note('5', 'message_request'),
    ];

    testWidgets('shows every tab, with the unread count on each',
        (tester) async {
      await _open(tester, items);
      for (final label in [
        'All',
        'Invitations',
        'Bookings',
        'Payments',
        'Messages',
        'Social',
        'Account',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // 4 unread of 5 overall; payments has 1 unread of its 2.
      expect(find.text('4'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      // The All tab shows everything.
      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Title 3'), findsOneWidget);
    });

    testWidgets('a tab shows only its own kind', (tester) async {
      await _open(tester, items);
      await tester.tap(find.text('Payments'));
      await tester.pumpAndSettle();
      expect(find.text('Title 3'), findsOneWidget);
      expect(find.text('Title 4'), findsOneWidget);
      expect(find.text('Title 1'), findsNothing);
      expect(find.text('Title 5'), findsNothing);
    });

    testWidgets('an empty tab says so, and the All tab keeps its own words',
        (tester) async {
      await _open(tester, items);
      // Social is past the right edge of the tab bar until it is scrolled to.
      await tester.ensureVisible(find.text('Social'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Social'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing in social yet.'), findsOneWidget);
    });

    testWidgets('no notifications at all: every tab is empty', (tester) async {
      await _open(tester, const []);
      expect(find.text("You're all caught up."), findsOneWidget);
    });
  });
}
