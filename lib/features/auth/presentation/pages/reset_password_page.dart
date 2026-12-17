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

/// Step 2 of password recovery: the emailed code plus a new password, its
/// rules ticked off as they are met (design canvas "Reset password",
/// mobile#687). Asks for the email only when the link did not bring it.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({this.email, super.key});

  final String? email;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  // No errors until the first submit; after that they follow the input.
  bool _submitted = false;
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

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider.notifier).resetPassword(
          _emailController.text,
          _codeController.text,
          _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      // Log in says so itself, with the email filled in.
      context.go(RouteNames.loginAfterReset(_emailController.text.trim()));
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  Future<void> _resend() async {
    final email = _emailController.text.trim();
    if (Validators.forgotEmail(email) != null) return;
    final ok =
        await ref.read(authControllerProvider.notifier).forgotPassword(email);
    if (!mounted) return;
    if (ok) {
      showTopToast(context, context.l10n.authNewCodeSent);
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);

    final fox = context.fox;
    final email = widget.email ?? '';
    final eye = IconButton(
      tooltip: _obscure ? l10n.authShowPassword : l10n.authHidePassword,
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: fox.muted,
        size: 20,
      ),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return AuthPageShell(
      title: l10n.resetHeadline,
      subtitle: email.isEmpty ? l10n.resetBody : l10n.resetBodyFor(email),
      onBack: () => context.go(RouteNames.forgotPassword),
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthStepBar(step: 2, total: 2),
            if (email.isEmpty) ...[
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
            const SizedBox(height: 16),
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
              onPressed: _submit,
            ),
            AuthSwitchLink(
              prompt: l10n.resetDidntGet,
              action: l10n.verifyResend,
              onTap: state.isLoading ? null : _resend,
            ),
          ],
        ),
      ),
    );
  }
}
