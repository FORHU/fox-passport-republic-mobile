import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/payments/stripe_card_input.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The card a payment is made with (api#879): the person's saved cards
/// first, the newest one picked, then "Use another card", which opens
/// Stripe's card field with "Save this card for next time".
///
/// With no saved cards (or none that could be read) it is the card field and
/// the save box, as before. [onChanged] gets the choice once it can pay, and
/// null while a typed card is not complete.
class CardChooser extends ConsumerStatefulWidget {
  const CardChooser({
    required this.onChanged,
    this.enabled = true,
    this.cardField,
    this.now,
    super.key,
  });

  final ValueChanged<CardChoice?> onChanged;
  final bool enabled;

  /// Stands in for Stripe's card field, which is a native view, in tests.
  final Widget Function(
    ValueChanged<bool> onComplete, {
    required bool enabled,
  })? cardField;

  /// Today, for telling expired cards; the clock when not given.
  final DateTime? now;

  @override
  ConsumerState<CardChooser> createState() => _CardChooserState();
}

class _CardChooserState extends ConsumerState<CardChooser> {
  /// The saved card picked; null for a card typed in.
  SavedCard? _picked;

  /// The person picked something, or typed: the cards arriving late no
  /// longer change their choice.
  bool _chose = false;
  bool _complete = false;
  bool _save = false;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<List<SavedCard>>>(
      savedCardsProvider,
      (
        _,
        next,
      ) {
        final cards = next.value;
        if (cards == null || _chose) return;
        final usable = cards.where((c) => !c.expiredAt(_now));
        if (usable.isEmpty) return;
        // Not during a build: the parent hears of it on the next frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _chose) return;
          setState(() => _picked = usable.first);
          _emit();
        });
      },
      fireImmediately: true,
    );
  }

  void _emit() {
    final picked = _picked;
    widget.onChanged(
      picked != null
          ? UseSavedCard(picked)
          : _complete
              ? NewCard(save: _save)
              : null,
    );
  }

  /// The card field has, or no longer has, a whole card in it.
  void _typed({required bool done}) {
    if (done == _complete) return;
    setState(() {
      _complete = done;
      _chose = true;
    });
    _emit();
  }

  void _pick(SavedCard? card) {
    setState(() {
      // From a saved card to "Use another card": the card field opens empty.
      if (card == null && _picked != null) _complete = false;
      _chose = true;
      _picked = card;
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final cards = ref.watch(savedCardsProvider).value ?? const <SavedCard>[];
    final enabled = widget.enabled;

    Widget field() =>
        widget.cardField
            ?.call((done) => _typed(done: done), enabled: enabled) ??
        StripeCardInput(
          enabled: enabled,
          onComplete: (done) => _typed(done: done),
        );

    final typing = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field(),
        const SizedBox(height: 4),
        InkWell(
          key: const Key('card-save'),
          borderRadius: AppRadius.brSm,
          onTap: enabled
              ? () {
                  setState(() {
                    _save = !_save;
                    _chose = true;
                  });
                  _emit();
                }
              : null,
          child: Row(
            children: [
              // 48 px touch target around the box.
              SizedBox(
                width: 48,
                height: 48,
                child: Checkbox(
                  value: _save,
                  onChanged: enabled
                      ? (v) {
                          setState(() {
                            _save = v ?? false;
                            _chose = true;
                          });
                          _emit();
                        }
                      : null,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.cardSaveForNextTime,
                  style: AppTypography.body(color: fox.ink),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (cards.isEmpty) return typing;

    Widget option({
      required Key key,
      required bool selected,
      required String title,
      String? subtitle,
      bool danger = false,
      VoidCallback? onTap,
    }) {
      final active = onTap != null && enabled;
      return InkWell(
        key: key,
        borderRadius: AppRadius.brSm,
        onTap: active ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: !active
                    ? fox.line
                    : selected
                        ? fox.primary
                        : fox.muted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body(
                        size: 15,
                        color: active ? fox.ink : fox.muted,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTypography.body(
                          size: 12,
                          color: danger ? fox.danger : fox.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          option(
            key: Key('saved-card-${card.id}'),
            selected: _picked?.id == card.id,
            title: l10n.cardSavedLabel(card.brandName, card.last4),
            subtitle: card.expiredAt(_now)
                ? l10n.cardExpired
                : l10n.cardExpires(card.expiry),
            danger: card.expiredAt(_now),
            onTap: card.expiredAt(_now) ? null : () => _pick(card),
          ),
        option(
          key: const Key('card-use-another'),
          selected: _picked == null,
          title: l10n.cardUseAnother,
          onTap: () => _pick(null),
        ),
        if (_picked == null) ...[const SizedBox(height: 8), typing],
      ],
    );
  }
}
