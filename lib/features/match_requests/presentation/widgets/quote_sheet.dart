import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The Event Foxer prices a Venue or own-idea request from their own services
/// and gear (api#526). True once the quotation is sent.
Future<bool?> showQuoteSheet(
  BuildContext context, {
  required MatchRequest request,
}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: QuoteSheet(request: request),
      ),
    );

class QuoteSheet extends ConsumerStatefulWidget {
  const QuoteSheet({required this.request, super.key});

  final MatchRequest request;

  @override
  ConsumerState<QuoteSheet> createState() => _QuoteSheetState();
}

class _Line {
  _Line(QuotableListing listing)
      : price = TextEditingController(text: _plain(listing.price));

  final TextEditingController price;
  int quantity = 1;

  static String _plain(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

class _QuoteSheetState extends ConsumerState<QuoteSheet> {
  final _picked = <String, _Line>{};
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    for (final l in _picked.values) {
      l.price.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  static String _key(QuotableListing l) => '${l.kind}:${l.id}';

  void _toggle(QuotableListing l) => setState(() {
        final removed = _picked.remove(_key(l));
        if (removed == null) {
          _picked[_key(l)] = _Line(l);
        } else {
          removed.price.dispose();
        }
      });

  /// The lines to send, or null while a price is not a number.
  List<QuoteLineInput>? _lines(List<QuotableListing> all) {
    final out = <QuoteLineInput>[];
    for (final l in all) {
      final line = _picked[_key(l)];
      if (line == null) continue;
      final price = num.tryParse(line.price.text.trim());
      if (price == null || price < 0) return null;
      out.add(
        QuoteLineInput(listing: l, quantity: line.quantity, price: price),
      );
    }
    return out;
  }

  Future<void> _send(List<QuotableListing> all) async {
    final l10n = context.l10n;
    final lines = _lines(all);
    // A Venue request carries its venue line; an own idea needs at least one.
    final needsLine = widget.request.kind != MatchRequestKind.venue;
    if (lines == null || (needsLine && lines.isEmpty)) {
      showTopToast(context, l10n.mrQuotePickOne);
      return;
    }
    setState(() => _sending = true);
    try {
      await ref.read(matchRequestsRepositoryProvider).sendQuote(
            widget.request.id,
            lines: lines,
            note: _note.text,
          );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.mrActionFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final async = ref.watch(quotableListingsProvider);
    final all = async.asData?.value ?? const <QuotableListing>[];
    final venue = widget.request.kind == MatchRequestKind.venue;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.mrQuoteSheetTitle, style: AppTypography.display(size: 20)),
          const SizedBox(height: 4),
          Text(
            venue ? l10n.mrQuoteVenueNote : l10n.mrQuoteIntro,
            style: AppTypography.body(size: 13),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: async.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
              error: (_, __) => Center(
                child: Text(
                  l10n.apiLoadFailed,
                  style: AppTypography.body(color: AppColors.textMuted),
                ),
              ),
              data: (list) => list.isEmpty
                  ? Center(
                      child: Text(
                        l10n.mrQuoteNoListings,
                        textAlign: TextAlign.center,
                        style: AppTypography.body(color: AppColors.textMuted),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final l in list)
                          _ListingRow(
                            listing: l,
                            line: _picked[_key(l)],
                            hint: formatMoney(
                              l.price,
                              kBaseCurrency,
                              locale: locale,
                            ),
                            onToggle: () => _toggle(l),
                            onQuantity: (q) => setState(
                              () => _picked[_key(l)]?.quantity = q,
                            ),
                          ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _note,
                          maxLength: 2000,
                          maxLines: 3,
                          style:
                              AppTypography.body(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: l10n.mrQuoteNote,
                            labelStyle:
                                AppTypography.body(color: AppColors.textMuted),
                            filled: true,
                            fillColor: AppColors.canvas,
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.brSm,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: l10n.mrQuoteSend,
            isLoading: _sending,
            onPressed:
                _sending || (all.isEmpty && !venue) ? null : () => _send(all),
          ),
        ],
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({
    required this.listing,
    required this.line,
    required this.hint,
    required this.onToggle,
    required this.onQuantity,
  });

  final QuotableListing listing;
  final _Line? line;
  final String hint;
  final VoidCallback onToggle;
  final ValueChanged<int> onQuantity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final picked = line;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.brSm,
        border: Border.all(
          color: picked == null ? AppColors.border : AppColors.accent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            child: Row(
              children: [
                Icon(
                  picked == null
                      ? Icons.check_box_outline_blank_rounded
                      : Icons.check_box_rounded,
                  color:
                      picked == null ? AppColors.textMuted : AppColors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    listing.name,
                    style: AppTypography.body(color: AppColors.textPrimary),
                  ),
                ),
                Text(hint, style: AppTypography.body(size: 12)),
              ],
            ),
          ),
          if (picked != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.mrQuoteLess,
                  onPressed: picked.quantity > 1
                      ? () => onQuantity(picked.quantity - 1)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Text('${picked.quantity}', style: AppTypography.display()),
                IconButton(
                  tooltip: l10n.mrQuoteMore,
                  onPressed: () => onQuantity(picked.quantity + 1),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: picked.price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                    ],
                    style: AppTypography.body(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: l10n.mrQuotePrice,
                      labelStyle:
                          AppTypography.body(color: AppColors.textMuted),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.brSm,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
