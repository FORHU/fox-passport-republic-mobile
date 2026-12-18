import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/tickets/booking_items_repository.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposals_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Adds gear or a service to an unpaid booking. Each one waits for its
/// Supplier to confirm; the booking is paid once they have all answered.
Future<void> showAddItemsSheet(BuildContext context, String bookingId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddItemsSheet(bookingId: bookingId),
    );

class _AddItemsSheet extends ConsumerStatefulWidget {
  const _AddItemsSheet({required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<_AddItemsSheet> createState() => _AddItemsSheetState();
}

class _AddItemsSheetState extends ConsumerState<_AddItemsSheet> {
  String _kind = 'asset';
  String? _adding;
  final _added = <String>{};

  Future<void> _add(AddableItem item) async {
    final l10n = context.l10n;
    setState(() => _adding = item.id);
    try {
      await ref
          .read(bookingItemsRepositoryProvider)
          .add(widget.bookingId, _kind, item.id);
      if (!mounted) return;
      setState(() => _added.add(item.id));
      showTopToast(context, l10n.addItemsAdded);
      ref.invalidate(replacementStatusProvider(widget.bookingId));
    } on AppException catch (e) {
      if (mounted) showTopToast(context, e.message);
    } on Object {
      if (mounted) showTopToast(context, l10n.addItemsFailed);
    } finally {
      if (mounted) setState(() => _adding = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final items = ref.watch(addableItemsProvider(_kind));
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          key: const Key('add-items-sheet'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addItemsTitle,
              style: AppTypography.display(size: 20, color: fox.ink),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.addItemsBody,
              style: AppTypography.body(color: fox.muted, size: 13),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'asset', label: Text(l10n.conflictGear)),
                ButtonSegment(
                  value: 'service',
                  label: Text(l10n.conflictService),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () =>
                        ref.invalidate(addableItemsProvider(_kind)),
                    child: Text(l10n.retry),
                  ),
                ),
                data: (list) => list.isEmpty
                    ? Center(child: Text(l10n.addItemsEmpty))
                    : ListView(
                        children: [
                          for (final item in list)
                            ListTile(
                              key: Key('add-item-${item.id}'),
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.name),
                              subtitle: Text(
                                [
                                  formatMoney(item.price, item.currency),
                                  if (item.ownerName case final who?) who,
                                ].join(' · '),
                              ),
                              trailing: _added.contains(item.id)
                                  ? Icon(Icons.check, color: fox.success)
                                  : _adding == item.id
                                      ? const SizedBox.square(
                                          dimension: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : TextButton(
                                          onPressed: _adding == null
                                              ? () => _add(item)
                                              : null,
                                          child: Text(l10n.addItemsAdd),
                                        ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
