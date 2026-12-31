import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// What was typed as a rate: 0 to 100 with at most 2 decimals, or null.
num? parsePercent(String text) {
  final typed = text.trim().replaceFirst(RegExp(r'\s*%$'), '');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(typed)) return null;
  final value = num.parse(typed);
  return value <= 100 ? value : null;
}

/// The Event Foxer's one commission rate, and a way to change it.
class CommissionTile extends ConsumerWidget {
  const CommissionTile({required this.pct, super.key});

  final num pct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fox.line),
      ),
      child: ListTile(
        key: const Key('commission-tile'),
        title: Text(
          l10n.commissionTitle('$pct'),
          style: AppTypography.display(size: 15, color: fox.ink),
        ),
        subtitle: Text(
          pct == 0 ? l10n.commissionNone : l10n.commissionBody,
          style: AppTypography.body(size: 12, color: fox.muted),
        ),
        trailing: Icon(Icons.edit_outlined, color: fox.muted),
        onTap: () => _edit(context, ref),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final picked = await showDialog<num>(
      context: context,
      builder: (_) => _CommissionDialog(pct: pct),
    );
    if (picked == null || picked == pct || !context.mounted) return;
    try {
      await ref.read(spacesRepositoryProvider).setCommissionPct(picked);
      if (!context.mounted) return;
      ref.invalidate(commissionPctProvider);
      showTopToast(context, l10n.commissionSaved('$picked'));
    } on AppException catch (e) {
      if (context.mounted) showTopToast(context, e.message);
    } on Object {
      if (context.mounted) showTopToast(context, l10n.commissionFailed);
    }
  }
}

class _CommissionDialog extends StatefulWidget {
  const _CommissionDialog({required this.pct});

  final num pct;

  @override
  State<_CommissionDialog> createState() => _CommissionDialogState();
}

class _CommissionDialogState extends State<_CommissionDialog> {
  late final _text = TextEditingController(text: '${widget.pct}');
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final value = parsePercent(_text.text);
    if (value == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.commissionEdit),
      content: TextField(
        key: const Key('commission-field'),
        controller: _text,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: '%',
          helperText: l10n.commissionBody,
          helperMaxLines: 3,
          errorText: _invalid ? l10n.commissionInvalid : null,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commissionCancel),
        ),
        TextButton(onPressed: _save, child: Text(l10n.commissionSave)),
      ],
    );
  }
}
