import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_category.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The notifications, in tabs by kind (mobile#587): All, Invitations,
/// Bookings, Payments, Messages, Social and Account. Each tab keeps its own
/// unread count, so a guest looking for an invitation sees at a glance where
/// it is.
///
/// Gestalt: the tabs group like with like (similarity); an unread count sits
/// on the label it counts (proximity); the lime dot and count are the one
/// accent saying "new" (figure/ground).
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final inbox = ref.watch(notificationInboxProvider);
    final all = inbox.value?.notifications ?? const <UserNotification>[];

    return DefaultTabController(
      length: NotificationCategory.values.length,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          title: Text(l10n.notifications),
          actions: [
            inbox.maybeWhen(
              data: (value) => value.unreadCount == 0
                  ? const SizedBox.shrink()
                  : TextButton(
                      onPressed: () => _markAllRead(context, ref),
                      child: Text(l10n.notificationsMarkAllRead),
                    ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.accent,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textMuted,
            dividerColor: AppColors.border,
            tabs: [
              for (final category in NotificationCategory.values)
                Tab(
                  child: _TabLabel(
                    label: _tabName(l10n, category),
                    unread: _unreadIn(all, category),
                  ),
                ),
            ],
          ),
        ),
        body: inbox.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (_, __) => _ErrorState(
            message: l10n.apiLoadFailed,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(notificationInboxProvider),
          ),
          data: (value) => TabBarView(
            children: [
              for (final category in NotificationCategory.values)
                _tabList(
                  context,
                  ref,
                  category,
                  [
                    for (final n in value.notifications)
                      if (category.includes(n.category)) n,
                  ],
                ),
            ],
          ),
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
    return RefreshIndicator(
      color: AppColors.accent,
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
                      style: AppTypography.body(color: AppColors.textMuted),
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(16, 16, 16, FoxBottomNav.overlap),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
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
    if (route == null) return;
    // A tab, or a list inside a Space, is switched to; any other screen is
    // pushed over this page, so Back returns here.
    final path = Uri.parse(route).path;
    if (RouteNames.shellTabs.contains(path) || _spaceLists.contains(path)) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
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

/// A tab's name with its unread count beside it, when there is one.
class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.label, required this.unread});

  final String label;
  final int unread;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (unread > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                unread > 99 ? '99+' : '$unread',
                style: AppTypography.display(
                  size: 11,
                  color: AppColors.onAccent,
                ),
              ),
            ),
          ],
        ],
      );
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
    final locale = Localizations.localeOf(context).toString();
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.brMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _categoryIcon(notification.category),
                color: notification.isRead
                    ? AppColors.textMuted
                    : AppColors.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: AppTypography.display(),
                    ),
                    if (notification.message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: AppTypography.body(),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      DateFormat.yMMMd(locale).add_jm().format(
                            notification.createdAt,
                          ),
                      style: AppTypography.label(),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 6),
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.accent,
                  ),
                ),
            ],
          ),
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
            Text(
              message,
              style: AppTypography.body(),
            ),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      );
}
