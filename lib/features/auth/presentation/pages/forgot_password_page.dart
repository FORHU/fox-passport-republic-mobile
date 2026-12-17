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

/// Step 1 of 3 of password recovery: request a reset code by email.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  // No errors until the first submit; after that they follow the input.
  bool _submitted = false;
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final ok =
        await ref.read(authControllerProvider.notifier).forgotPassword(email);
    if (!mounted) return;
    if (ok) {
      showTopToast(context, context.l10n.authResetCodeSent);
      context.go(RouteNames.resetPasswordFor(email));
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(authControllerProvider);

    return AuthPageShell(
      title: l10n.forgotHeadline,
      subtitle: l10n.forgotBody,
      onBack: () => context.go(RouteNames.login),
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthStepBar(step: 1, total: 3),
            ModernTextField(
              label: l10n.authEmailAddress,
              hint: l10n.authEmailPlaceholder,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: Validators.forgotEmail,
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: l10n.forgotButton,
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
            AuthSwitchLink(
              prompt: l10n.forgotRemembered,
              action: l10n.forgotBackToLogin,
              onTap: () => context.go(RouteNames.login),
            ),
          ],
        ),
      ),
    );
  }
}
