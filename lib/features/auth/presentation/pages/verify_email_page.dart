import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Enter the 6-digit code emailed after sign-up (or after a login was refused
/// for an unverified email). [email] comes from the route's query string.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({this.email, super.key});

  final String? email;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  static const _resendCooldown = 30;

  final _formKey = GlobalKey<FormState>();

  // No errors until the first submit; after that they follow the input.

  bool _submitted = false;
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;

  String get _email =>
      widget.email ??
      ref.read(authControllerProvider).pendingVerificationEmail ??
      '';

  @override
  void initState() {
    super.initState();
    // Signing up, or a log-in refused for an unverified email, has just
    // emailed a code (the API's sendOnSignIn), so a new one waits.
    if (_email.isNotEmpty) _startCooldown();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  /// [seconds] as m:ss, as 0:24.
  static String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyEmail(_email, _codeController.text);
    if (!mounted) return;
    if (ok) {
      showTopToast(context, context.l10n.authEmailVerified);
      context.go(RouteNames.login);
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  Future<void> _resend() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .resendVerificationOtp(_email);
    if (!mounted) return;
    if (ok) {
      showTopToast(context, context.l10n.authNewCodeSent);
      _startCooldown();
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);
    final canResend =
        _secondsLeft <= 0 && !state.isLoading && _email.isNotEmpty;

    final fox = context.fox;

    return AuthPageShell(
      title: l10n.verifyHeadline,
      subtitle:
          _email.isEmpty ? l10n.verifyBodyNoEmail : l10n.verifyBody(_email),
      onBack: () => context.go(RouteNames.login),
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CodeBoxes(
              label: l10n.verifyCodeHint,
              controller: _codeController,
              validator: Validators.otpCode,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.verifyPasteHint,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: l10n.verifyButton,
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 6),
            // Side by side, or one under the other on a narrow phone.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: canResend ? _resend : null,
                  child: Text(
                    _secondsLeft > 0
                        ? l10n.verifyResendIn(_clock(_secondsLeft))
                        : l10n.verifyResend,
                    style: AppTypography.body(
                      weight: canResend ? FontWeight.w700 : FontWeight.w500,
                      color: canResend ? fox.primaryStrong : fox.muted,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(RouteNames.register),
                  child: Text(
                    l10n.verifyWrongEmail,
                    style: AppTypography.body(
                      weight: FontWeight.w700,
                      color: fox.primaryStrong,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
