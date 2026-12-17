import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_switch_link.dart';
import 'package:flutter_template/features/auth/presentation/widgets/social_auth_buttons.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/modern_text_field.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/spacing.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Email address, Password (show / hide), right-aligned "Forgot password?",
/// the primary button, "OR", social buttons, then the switch-to-register link.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({this.email, this.passwordUpdated = false, super.key});

  /// Filled into the email field, as after a password reset.
  final String? email;

  /// Shows a green "Password updated" note above the fields.
  final bool passwordUpdated;

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  // No errors until the first submit; after that they follow the input.
  bool _submitted = false;
  late final _emailController = TextEditingController(text: widget.email);
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .login(_emailController.text, _passwordController.text);

    if (!mounted) return;

    if (success) {
      context.go(RouteNames.home);
      return;
    }

    final state = ref.read(authControllerProvider);
    if (state.error != null) showTopToast(context, state.error!);
    // Credentials were right but the email isn't verified — go enter the code.
    final pending = state.pendingVerificationEmail;
    if (pending != null) context.go(RouteNames.verifyEmailFor(pending));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);

    return Form(
      key: _formKey,
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.passwordUpdated) const _PasswordUpdatedNote(),
          ModernTextField(
            label: l10n.authEmailAddress,
            hint: l10n.authEmailPlaceholder,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            validator: Validators.loginEmail,
          ),
          AppSpacing.md.v,
          ModernTextField(
            label: l10n.password,
            hint: l10n.loginPasswordPlaceholder,
            controller: _passwordController,
            obscureText: _obscurePassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            validator: Validators.loginPassword,
            suffixIcon: IconButton(
              tooltip: _obscurePassword
                  ? context.l10n.authShowPassword
                  : context.l10n.authHidePassword,
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.textMuted,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go(RouteNames.forgotPassword),
              child: Text(
                l10n.loginForgotPassword,
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
          AppSpacing.xs.v,
          PrimaryButton(
            label: l10n.loginButton,
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
          const SocialAuthButtons(),
          AuthSwitchLink(
            prompt: l10n.loginNewHere,
            action: l10n.loginCreateAccountLink,
            onTap: () => context.go(RouteNames.register),
          ),
        ],
      ),
    );
  }
}

/// The green note on Log in after a password reset.
class _PasswordUpdatedNote extends StatelessWidget {
  const _PasswordUpdatedNote();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: fox.successSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: fox.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.loginPasswordUpdated,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: fox.successText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
