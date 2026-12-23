import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/bids_repository.dart';
import 'package:flutter_template/features/spaces/domain/bid.dart';
import 'package:flutter_template/features/spaces/domain/team_models.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The Foxers who applied to supply one event, with a way to accept or turn
/// each down. Only the event's owner or an Organizer is let in by the API.
class EventBidsPage extends ConsumerWidget {
  const EventBidsPage({required this.event, super.key});

  final TeamTarget event;

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref,
    Bid bid, {
    required bool accept,
  }) async {
    final l10n = context.l10n;
    final repo = ref.read(bidsRepositoryProvider);
    try {
      await (accept ? repo.accept(bid) : repo.reject(bid));
      ref.invalidate(bidsProvider(event.id));
      if (context.mounted) {
        showTopToast(
          context,
          accept ? l10n.bidAccepted : l10n.bidRejected,
        );
      }
    } on Object catch (e) {
      if (context.mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.bidActionFailed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final async = ref.watch(bidsProvider(event.id));

    String price(Bid b) =>
        money.format(b.price, b.currency ?? kBaseCurrency, locale: locale);

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Material(
              color: fox.surface,
              shape: CircleBorder(side: BorderSide(color: fox.line)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.pop(),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 26,
                    color: fox.ink,
                    semanticLabel:
                        MaterialLocalizations.of(context).backButtonTooltip,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                event.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sectionTitle(color: fox.ink, size: 20),
              ),
            ),
          ],
        ),
      ),
      body: async.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(bidsProvider(event.id)),
        ),
        data: (bids) {
          if (bids.isEmpty) {
            return AppStateView(
              title: l10n.bidsEmpty,
              message: l10n.bidsEmptyBody,
              icon: Icons.how_to_reg_outlined,
            );
          }
          // One block per slot the offers are for, in the order they came.
          final slots = <String?>[];
          for (final b in bids) {
            if (!slots.contains(b.slot)) slots.add(b.slot);
          }
          return RefreshIndicator(
            color: fox.primaryStrong,
            onRefresh: () => ref.refresh(bidsProvider(event.id).future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Text(
                  l10n.bidsSubtitle,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
                for (final slot in slots) ...[
                  if (slot != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 2),
                      child: Text(
                        slot,
                        style: AppTypography.sectionTitle(color: fox.ink),
                      ),
                    ),
                  const SizedBox(height: 10),
                  for (final b in bids.where((o) => o.slot == slot)) ...[
                    _BidCard(
                      bid: b,
                      price: price(b),
                      // The cheapest of several offers still waiting for the
                      // same slot.
                      lowest: b.status == BidStatus.pending &&
                          bids
                                  .where(
                                    (o) =>
                                        o.status == BidStatus.pending &&
                                        o.slot == b.slot,
                                  )
                                  .length >
                              1 &&
                          bids
                              .where(
                                (o) =>
                                    o.status == BidStatus.pending &&
                                    o.slot == b.slot,
                              )
                              .every((o) => b.price <= o.price),
                      onAnswer: ({required accept}) =>
                          _answer(context, ref, b, accept: accept),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                const SizedBox(height: 4),
                Text(
                  l10n.bidsAcceptHint,
                  style: AppTypography.body(size: 12, color: fox.muted),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One offer: who, what and how much, and Accept or Decline while it waits.
class _BidCard extends StatelessWidget {
  const _BidCard({
    required this.bid,
    required this.price,
    required this.lowest,
    required this.onAnswer,
  });

  final Bid bid;
  final String price;
  final bool lowest;
  final void Function({required bool accept}) onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final pending = bid.status == BidStatus.pending;
    final offer =
        bid.quantity == null ? bid.offer : '${bid.offer} × ${bid.quantity}';
    final initial = bid.provider.isEmpty
        ? '?'
        : bid.provider.characters.first.toUpperCase();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fox.roleService.background,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: AppTypography.sectionTitle(
                    color: fox.roleService.foreground,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bid.provider,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink, size: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      offer.isEmpty ? price : '$price · $offer',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                    if (lowest) ...[
                      const SizedBox(height: 4),
                      StatusChip(
                        label: l10n.bidLowest,
                        colors: FoxPair(fox.successSoft, fox.successText),
                      ),
                    ],
                  ],
                ),
              ),
              if (pending) ...[
                const SizedBox(width: 8),
                _AcceptPill(
                  label: l10n.bidAccept,
                  onTap: () => onAnswer(accept: true),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: l10n.bidReject,
                  excludeSemantics: true,
                  child: Material(
                    color: fox.surface,
                    shape: CircleBorder(side: BorderSide(color: fox.line)),
                    child: InkWell(
                      key: const ValueKey('bidDecline'),
                      customBorder: const CircleBorder(),
                      onTap: () => onAnswer(accept: false),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: fox.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (bid.message != null) ...[
            const SizedBox(height: 8),
            Text(
              bid.message!,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ],
          if (!pending) ...[
            const SizedBox(height: 8),
            Text(
              switch (bid.status) {
                BidStatus.accepted => l10n.bidStatusAccepted,
                BidStatus.rejected => l10n.bidStatusRejected,
                _ => l10n.bidStatusWithdrawn,
              },
              style: AppTypography.label(
                color: bid.status == BidStatus.accepted
                    ? fox.primaryStrong
                    : fox.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The dark Accept pill of the bids list.
class _AcceptPill extends StatelessWidget {
  const _AcceptPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.ink,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 76),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                label,
                style: AppTypography.button(color: fox.surface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
