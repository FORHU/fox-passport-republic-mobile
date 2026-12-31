import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The voucher of a venue, gear or service booking, under its price: "Add
/// code", or the code in use and a way to remove it. The API works out the
/// discount; event packages take no vouchers.
class VoucherLine extends StatelessWidget {
  const VoucherLine({
    required this.code,
    required this.onApply,
    required this.onRemove,
    this.notice,
    this.enabled = true,
    super.key,
  });

  /// The code the price was worked out with; empty when there is none.
  final String code;

  /// Prices the booking with a code. Returns null when it was applied, else
  /// what to say.
  final Future<String?> Function(String code) onApply;
  final VoidCallback onRemove;

  /// Why a code that was in use no longer is.
  final String? notice;

  /// Off while a price is loading.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final used = code.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                used ? l10n.bookVoucherUsed(code) : l10n.bookVoucher,
                style: AppTypography.body(color: AppColors.textMuted),
              ),
            ),
            TextButton(
              key: Key(used ? 'voucher-remove' : 'voucher-add'),
              onPressed: !enabled
                  ? null
                  : used
                      ? onRemove
                      : () => _open(context),
              child: Text(used ? l10n.bookVoucherRemove : l10n.bookAddCode),
            ),
          ],
        ),
        if (notice case final why? when !used)
          Text(
            why,
            key: const Key('voucher-notice'),
            style: AppTypography.body(size: 12, color: AppColors.error),
          ),
      ],
    );
  }

  Future<void> _open(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        builder: (_) => _VoucherSheet(onApply: onApply),
      );
}

class _VoucherSheet extends StatefulWidget {
  const _VoucherSheet({required this.onApply});

  final Future<String?> Function(String code) onApply;

  @override
  State<_VoucherSheet> createState() => _VoucherSheetState();
}

class _VoucherSheetState extends State<_VoucherSheet> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _code.text.trim().toUpperCase();
    if (_busy || code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final failed = await widget.onApply(code);
    if (!mounted) return;
    if (failed == null) {
      Navigator.of(context).pop();
      return;
    }
    // The sheet stays open with what was typed.
    setState(() {
      _busy = false;
      _error = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.bookVoucher, style: AppTypography.display(size: 20)),
            const SizedBox(height: 16),
            TextField(
              key: const Key('voucher-code'),
              controller: _code,
              autofocus: true,
              enabled: !_busy,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
              ],
              decoration: InputDecoration(
                labelText: l10n.bookVoucherCode,
                errorText: _error,
                errorMaxLines: 4,
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _apply(),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              key: const Key('voucher-apply'),
              label: l10n.bookVoucherApply,
              isLoading: _busy,
              onPressed: _code.text.trim().isEmpty || _busy ? null : _apply,
            ),
          ],
        ),
      ),
    );
  }
}
