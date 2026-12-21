import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_tile.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';

/// What citizens booked on the Supplier's gear ([gear]) or services, newest
/// first by date; each opens its page to deliver, answer a change or cancel.
class ReceivedItemBookingsPage extends ConsumerWidget {
  const ReceivedItemBookingsPage({required this.gear, super.key});

  final bool gear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final list = ref.watch(receivedItemBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemBookingsReceivedTitle)),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(receivedItemBookingsProvider),
        ),
        data: (all) {
          final mine = [
            for (final b in all.reversed)
              if (b.isGear == gear) b,
          ];
          if (mine.isEmpty) {
            return AppStateView(title: l10n.itemBookingsReceivedEmpty);
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.refresh(receivedItemBookingsProvider.future),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final b in mine)
                  ItemBookingTile(booking: b, showCitizen: true),
              ],
            ),
          );
        },
      ),
    );
  }
}
