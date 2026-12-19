import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_switch_link.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/modern_text_field.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:go_router/go_router.dart';

/// Steps 2 and 3 of password recovery (mobile#704): first the emailed code
/// alone, checked with the API without using it up; then a new password, its
/// rules ticked off as they are met, sent with that code. Asks for the email
/// on the code step only when the link did not bring it.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({this.email, super.key});

  final String? email;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  // No errors until a step's first submit; after that they follow the input.
  bool _codeSubmitted = false;
  bool _passwordSubmitted = false;
  // Set once the API accepts the code: the password step shows.
  bool _codeChecked = false;
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email ?? '';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String get _email => _emailController.text.trim();

  void _showError() {
    final error = ref.read(authControllerProvider).error;
    if (error != null) showTopToast(context, error);
  }

  Future<void> _checkCode() async {
    if (!_codeSubmitted) setState(() => _codeSubmitted = true);
    if (!_codeFormKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .checkResetCode(_email, _codeController.text);
    if (!mounted) return;
    if (ok) {
      setState(() => _codeChecked = true);
    } else {
      _showError();
    }
  }

  Future<void> _reset() async {
    if (!_passwordSubmitted) setState(() => _passwordSubmitted = true);
    if (!_passwordFormKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider.notifier).resetPassword(
          _email,
          _codeController.text,
          _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      // Log in says so itself, with the email filled in.
      context.go(RouteNames.loginAfterReset(_email));
      return;
    }
    _showError();
    // The code was fine a moment ago, so a refusal now is almost always the
    // code running out (5 minutes): back to the code step for a new one.
    final error = ref.read(authControllerProvider).error ?? '';
    if (_isCodeError(error)) _backToCode();
  }

  static bool _isCodeError(String message) =>
      RegExp('otp|code|expired|attempt', caseSensitive: false)
          .hasMatch(message);

  void _backToCode() {
    _codeController.clear();
    setState(() {
      _codeChecked = false;
      _codeSubmitted = false;
    });
  }

  Future<void> _resend() async {
    if (Validators.forgotEmail(_email) != null) return;
    final ok =
        await ref.read(authControllerProvider.notifier).forgotPassword(_email);
    if (!mounted) return;
    if (ok) {
      showTopToast(context, context.l10n.authNewCodeSent);
    } else {
      _showError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = widget.email ?? '';

    if (_codeChecked) {
      return AuthPageShell(
        title: l10n.resetPasswordHeadline,
        subtitle: l10n.resetPasswordBody,
        onBack: _backToCode,
        child: _passwordStep(context),
      );
    }
    return AuthPageShell(
      title: l10n.resetHeadline,
      subtitle: email.isEmpty ? l10n.resetBody : l10n.resetBodyFor(email),
      onBack: () => context.go(RouteNames.forgotPassword),
      child: _codeStep(context),
    );
  }

  Widget _codeStep(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);
    final askEmail = (widget.email ?? '').isEmpty;

    return Form(
      key: _codeFormKey,
      autovalidateMode: _codeSubmitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthStepBar(step: 2, total: 3),
          if (askEmail) ...[
            ModernTextField(
              label: l10n.authEmailAddress,
              hint: l10n.authEmailPlaceholder,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: Validators.forgotEmail,
            ),
            const SizedBox(height: 16),
          ],
          CodeBoxes(
            label: l10n.resetCodeHint,
            controller: _codeController,
            validator: Validators.otpCode,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.verifyButton,
            isLoading: state.isLoading,
            onPressed: _checkCode,
          ),
          AuthSwitchLink(
            prompt: l10n.resetDidntGet,
            action: l10n.verifyResend,
            onTap: state.isLoading ? null : _resend,
          ),
          Center(
            child: TextButton(
              onPressed: () => context.go(RouteNames.forgotPassword),
              child: Text(l10n.resetChangeEmail),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordStep(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);
    final fox = context.fox;
    final eye = IconButton(
      tooltip: _obscure ? l10n.authShowPassword : l10n.authHidePassword,
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: fox.muted,
        size: 20,
      ),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return Form(
      key: _passwordFormKey,
      autovalidateMode: _passwordSubmitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthStepBar(step: 3, total: 3),
          ModernTextField(
            label: l10n.resetNewPassword,
            controller: _passwordController,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.newPassword],
            validator: Validators.resetNewPassword,
            suffixIcon: eye,
          ),
          PasswordRules(controller: _passwordController),
          const SizedBox(height: 14),
          ModernTextField(
            label: l10n.resetConfirmPassword,
            hint: l10n.registerConfirmPlaceholder,
            controller: _confirmController,
            obscureText: _obscure,
            validator: (v) =>
                Validators.resetConfirmPassword(v, _passwordController.text),
            suffixIcon: PasswordMatchMark(
              password: _passwordController,
              confirm: _confirmController,
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.resetButton,
            isLoading: state.isLoading,
            onPressed: _reset,
          ),
        ],
      ),
    );
  }
}
