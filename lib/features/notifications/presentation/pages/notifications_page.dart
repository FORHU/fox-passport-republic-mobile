import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_category.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The notifications, filtered by kind (mobile#587): All, Invitations,
/// Bookings, Payments, Messages, Social and Account. Each chip keeps its own
/// unread count, so a guest looking for an invitation sees at a glance where
/// it is. Light look (`FlowNotifs`): back + title, a chip row, then rows.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  NotificationCategory _category = NotificationCategory.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final inbox = ref.watch(notificationInboxProvider);
    final all = inbox.value?.notifications ?? const <UserNotification>[];

    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
                children: [
                  if (Navigator.canPop(context)) ...[
                    FoxIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      l10n.notifications,
                      style: AppTypography.display(size: 22, color: fox.ink),
                    ),
                  ),
                  if ((inbox.value?.unreadCount ?? 0) > 0)
                    TextButton(
                      onPressed: () => _markAllRead(context, ref),
                      child: Text(l10n.notificationsMarkAllRead),
                    ),
                ],
              ),
            ),
            // A Row, not a lazy list, so every chip (and its count) is built.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  for (final category in NotificationCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FoxChip(
                        label: _tabName(l10n, category),
                        selected: _category == category,
                        count: _unreadIn(all, category) > 0
                            ? _unreadIn(all, category)
                            : null,
                        onTap: () => setState(() => _category = category),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: inbox.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: fox.primary),
                ),
                error: (_, __) => _ErrorState(
                  message: l10n.apiLoadFailed,
                  retryLabel: l10n.retry,
                  onRetry: () => ref.invalidate(notificationInboxProvider),
                ),
                data: (value) => _tabList(context, ref, _category, [
                  for (final n in value.notifications)
                    if (_category.includes(n.category)) n,
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One tab's list, pulled to refresh like the whole page was.
  Widget _tabList(
    BuildContext context,
    WidgetRef ref,
    NotificationCategory category,
    List<UserNotification> items,
  ) {
    final l10n = context.l10n;
    final fox = context.fox;
    return RefreshIndicator(
      color: fox.primary,
      onRefresh: () => _refresh(ref),
      child: items.isEmpty
          // Scrollable even when empty, so it can still be pulled down.
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.5,
                  child: Center(
                    child: Text(
                      category == NotificationCategory.all
                          ? l10n.notificationsEmpty
                          : l10n.notificationsEmptyInTab(
                              _tabName(l10n, category).toLowerCase(),
                            ),
                      style: AppTypography.body(color: fox.muted),
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                16,
                4,
                16,
                FoxBottomNav.overlap,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) => _NotificationTile(
                notification: items[index],
                onTap: () => _open(context, ref, items[index]),
              ),
            ),
    );
  }

  static int _unreadIn(
    List<UserNotification> all,
    NotificationCategory category,
  ) =>
      all.where((n) => !n.isRead && category.includes(n.category)).length;

  static String _tabName(AppLocalizations l10n, NotificationCategory c) =>
      switch (c) {
        NotificationCategory.all => l10n.notificationsTabAll,
        NotificationCategory.invitations => l10n.notificationsTabInvitations,
        NotificationCategory.bookings => l10n.notificationsTabBookings,
        NotificationCategory.payments => l10n.notificationsTabPayments,
        NotificationCategory.messages => l10n.notificationsTabMessages,
        NotificationCategory.social => l10n.notificationsTabSocial,
        NotificationCategory.account => l10n.notificationsTabAccount,
      };

  /// Pull to refresh holds the spinner until the new list has arrived.
  Future<void> _refresh(WidgetRef ref) async {
    try {
      ref.invalidate(notificationInboxProvider);
      await ref.read(notificationInboxProvider.future);
    } on Object {
      // The page shows its own error state; nothing more to do here.
    }
  }

  /// Marks the notification read, then opens what it is about when this app
  /// has a screen for it.
  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    UserNotification notification,
  ) async {
    final route = notificationRoute(notification.link);
    if (!notification.isRead) {
      final done = await _guard(
        context,
        () => ref
            .read(notificationsRepositoryProvider)
            .markAsRead(notification.id),
      );
      ref.invalidate(notificationInboxProvider);
      // A failed mark-as-read must not trap the user on this page.
      if (!done) return;
    }
    if (!context.mounted) return;
    // Taken off a public event: the booking isn't theirs any more, so there
    // is nothing to open; say so instead of doing nothing (api#600).
    if (notification.type == UserNotification.publicEventRemovedType) {
      showTopToast(context, context.l10n.notificationsRemovedFromEvent);
      return;
    }
    // A spot opened on a full event: open the event so it can be booked.
    final templateId = notification.eventTemplateId;
    if (route == null && templateId != null) {
      unawaited(
        context.push(
          RouteNames.eventDetail,
          extra: CatalogItem(
            id: templateId,
            kind: CatalogKind.events,
            title: notification.title,
          ),
        ),
      );
      return;
    }
    if (route == null) {
      final link = notification.link;
      if (link != null && _isAgreementLink(link)) {
        final opened = await openWebApp(link);
        if (!context.mounted) return;
        if (!opened) {
          showTopToast(context, context.l10n.notificationsUpdateFailed);
        }
      }
      return;
    }
    // A tab, or a list inside a Space, is switched to; any other screen is
    // pushed over this page, so Back returns here.
    final path = Uri.parse(route).path;
    if (RouteNames.shellTabs.contains(path) || _spaceLists.contains(path)) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
  }

  bool _isAgreementLink(String link) {
    final uri = Uri.tryParse(link);
    final segments = uri?.pathSegments;
    return uri != null &&
        !uri.hasScheme &&
        !uri.hasAuthority &&
        uri.path.startsWith('/') &&
        segments != null &&
        segments.length == 3 &&
        segments[0] == 'user' &&
        segments[1] == 'agreements' &&
        segments[2].isNotEmpty;
  }

  /// Lists inside a Space's own tabs, which can only be switched to.
  static const Set<String> _spaceLists = {
    RouteNames.spaceEventList,
    RouteNames.spaceVenueVenues,
  };

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    await _guard(
      context,
      () => ref.read(notificationsRepositoryProvider).markAllAsRead(),
    );
    ref.invalidate(notificationInboxProvider);
  }

  /// Runs [action]; a failure of any kind is shown, never thrown.
  Future<bool> _guard(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final failed = context.l10n.notificationsUpdateFailed;
    try {
      await action();
      return true;
    } on Object catch (error) {
      if (context.mounted) {
        showTopToast(context, error is AppException ? error.message : failed);
      }
      return false;
    }
  }
}

/// What each kind of notification looks like in the list.
IconData _categoryIcon(NotificationCategory category) => switch (category) {
      NotificationCategory.invitations => Icons.mail_outline_rounded,
      NotificationCategory.bookings => Icons.event_outlined,
      NotificationCategory.payments => Icons.payments_outlined,
      NotificationCategory.messages => Icons.chat_bubble_outline_rounded,
      NotificationCategory.social => Icons.favorite_border_rounded,
      NotificationCategory.account => Icons.person_outline_rounded,
      NotificationCategory.all => Icons.notifications_none_rounded,
    };

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, this.onTap});

  final UserNotification notification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final unread = !notification.isRead;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: fox.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: unread ? fox.primarySoft : fox.chip,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _categoryIcon(notification.category),
                size: 20,
                color: unread ? fox.primaryText : fox.muted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: AppTypography.display(size: 14, color: fox.ink),
                  ),
                  if (notification.message.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      notification.message,
                      style: AppTypography.body(size: 13, color: fox.ink),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.yMMMd(
                      locale,
                    ).add_jm().format(notification.createdAt),
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
                ],
              ),
            ),
            if (unread)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6),
                child: CircleAvatar(radius: 4, backgroundColor: fox.primary),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: AppTypography.body()),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      );
}
