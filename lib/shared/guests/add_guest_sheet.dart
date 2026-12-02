import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Asks for a guest's name and email. [onAdd] returns null when the guest was
/// added, else what to say ('' for a general message); the sheet then stays
/// open with what was typed.
///
/// [roomFor] is how many more guests fit and [taken] the emails already on the
/// list, both as they are when the sheet opens; the sheet counts what it adds.
Future<void> showAddGuestSheet(
  BuildContext context, {
  required int roomFor,
  required Set<String> taken,
  required Future<String?> Function(Guest guest) onAdd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceRaised,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) =>
        _AddGuestSheet(roomFor: roomFor, taken: taken, onAdd: onAdd),
  );
}

class _AddGuestSheet extends StatefulWidget {
  const _AddGuestSheet({
    required this.roomFor,
    required this.taken,
    required this.onAdd,
  });

  final int roomFor;
  final Set<String> taken;
  final Future<String?> Function(Guest guest) onAdd;

  @override
  State<_AddGuestSheet> createState() => _AddGuestSheetState();
}

class _AddGuestSheetState extends State<_AddGuestSheet> {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s.]{2,}$');

  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _mail = TextEditingController();
  final _firstFocus = FocusNode();

  late final Set<String> _taken = {
    for (final e in widget.taken) e.toLowerCase(),
  };
  late int _roomFor = widget.roomFor;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _mail.dispose();
    _firstFocus.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool another}) async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final mail = _mail.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    final failed = await widget.onAdd(
      Guest(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: mail.isEmpty ? null : mail,
      ),
    );
    if (!mounted) return;
    if (failed != null) {
      setState(() {
        _busy = false;
        _error = failed.isEmpty ? l10n.guestsAddFailed : failed;
      });
      return;
    }
    if (mail.isNotEmpty) _taken.add(mail.toLowerCase());
    _roomFor--;
    if (!another || _roomFor <= 0) {
      Navigator.of(context).pop();
      return;
    }
    _form.currentState?.reset();
    _first.clear();
    _last.clear();
    _mail.clear();
    setState(() => _busy = false);
    _firstFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? l10n.guestsNameRequired : null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.guestsAdd, style: AppTypography.display(size: 20)),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('guest-first-name'),
                  controller: _first,
                  focusNode: _firstFocus,
                  enabled: !_busy,
                  validator: required,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.guestsFirstName),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('guest-last-name'),
                  controller: _last,
                  enabled: !_busy,
                  validator: required,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.guestsLastName),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('guest-email'),
                  controller: _mail,
                  enabled: !_busy,
                  validator: (v) {
                    final mail = (v ?? '').trim();
                    if (mail.isEmpty) return null;
                    if (!_email.hasMatch(mail)) return l10n.guestsEmailInvalid;
                    if (_taken.contains(mail.toLowerCase())) {
                      return l10n.guestsEmailTaken;
                    }
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: InputDecoration(labelText: l10n.guestsEmail),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: AppTypography.body(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed:
                        _busy ? null : () => unawaited(_submit(another: false)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.onAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.brSm,
                      ),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accent,
                            ),
                          )
                        : Text(
                            l10n.guestsAdd,
                            style: AppTypography.display(
                              color: AppColors.onAccent,
                            ),
                          ),
                  ),
                ),
                if (_roomFor > 1) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => unawaited(_submit(another: true)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderStrong),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.brSm,
                        ),
                      ),
                      child: Text(
                        l10n.guestsAddAnother,
                        style: AppTypography.display(size: 15),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
