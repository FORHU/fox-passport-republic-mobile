import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_switch_link.dart';
import 'package:flutter_template/features/auth/presentation/widgets/social_auth_buttons.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/modern_text_field.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The three steps of Create account (api#817, mobile#698): who you are,
/// the code emailed to you, then a password. The page keeps the
/// controllers, so going back keeps what was typed. The rules live in
/// [Validators], shared with the API.

/// Step 1: first, middle (optional) and last name, the email, and Continue,
/// which emails the code. Google and Facebook below.
class RegisterDetailsStep extends StatelessWidget {
  const RegisterDetailsStep({
    required this.formKey,
    required this.submitted,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.loading,
    required this.onContinue,
    required this.onLogIn,
    super.key,
  });

  final GlobalKey<FormState> formKey;

  /// Errors show only after the first Continue; after that they follow the
  /// input.
  final bool submitted;
  final TextEditingController firstName;
  final TextEditingController middleName;
  final TextEditingController lastName;
  final TextEditingController email;
  final bool loading;
  final VoidCallback onContinue;
  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: formKey,
      autovalidateMode: submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthStepBar(step: 1, total: 3),
          ModernTextField(
            label: l10n.authFirstName,
            controller: firstName,
            autofillHints: const [AutofillHints.givenName],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.firstName,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: l10n.authMiddleName,
            controller: middleName,
            autofillHints: const [AutofillHints.middleName],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.middleName,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: l10n.authLastName,
            controller: lastName,
            autofillHints: const [AutofillHints.familyName],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.lastName,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: l10n.authEmailAddress,
            hint: l10n.authEmailPlaceholder,
            controller: email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            validator: Validators.signupEmail,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: l10n.registerContinue,
            isLoading: loading,
            onPressed: onContinue,
          ),
          const SocialAuthButtons(signUp: true),
          const SizedBox(height: 4),
          AuthSwitchLink(
            prompt: l10n.registerHaveAccount,
            action: l10n.registerLoginLink,
            onTap: onLogIn,
          ),
        ],
      ),
    );
  }
}

/// Step 2: the 6-digit code emailed in step 1. Resend waits out a
/// countdown, since a code was just sent; Change email goes back to step 1.
class RegisterCodeStep extends StatelessWidget {
  const RegisterCodeStep({
    required this.formKey,
    required this.submitted,
    required this.code,
    required this.loading,
    required this.secondsLeft,
    required this.onVerify,
    required this.onResend,
    required this.onChangeEmail,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final bool submitted;
  final TextEditingController code;
  final bool loading;

  /// Seconds before another code can be sent; 0 when it can.
  final int secondsLeft;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onChangeEmail;

  /// [seconds] as m:ss, as 0:24.
  static String clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final canResend = secondsLeft <= 0 && !loading;
    return Form(
      key: formKey,
      autovalidateMode: submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthStepBar(step: 2, total: 3),
          CodeBoxes(
            label: l10n.verifyCodeHint,
            controller: code,
            validator: Validators.otpCode,
            autofocus: true,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.verifyPasteHint,
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: l10n.verifyButton,
            isLoading: loading,
            onPressed: onVerify,
          ),
          const SizedBox(height: 6),
          // Side by side, or one under the other on a narrow phone.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: canResend ? onResend : null,
                child: Text(
                  secondsLeft > 0
                      ? l10n.verifyResendIn(clock(secondsLeft))
                      : l10n.verifyResend,
                  style: AppTypography.body(
                    weight: canResend ? FontWeight.w700 : FontWeight.w500,
                    color: canResend ? fox.primaryStrong : fox.muted,
                  ),
                ),
              ),
              TextButton(
                onPressed: onChangeEmail,
                child: Text(
                  l10n.registerCodeBack,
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
    );
  }
}

/// Step 3: a password with its rules ticked off as they are met, the
/// confirmation, the Terms, and Create account, which turns on once every
/// rule is met and both passwords match.
class RegisterPasswordStep extends StatefulWidget {
  const RegisterPasswordStep({
    required this.formKey,
    required this.submitted,
    required this.password,
    required this.confirm,
    required this.loading,
    required this.onCreate,
    required this.onTerms,
    required this.onPrivacy,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final bool submitted;
  final TextEditingController password;
  final TextEditingController confirm;
  final bool loading;
  final VoidCallback onCreate;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  State<RegisterPasswordStep> createState() => _RegisterPasswordStepState();
}

class _RegisterPasswordStepState extends State<RegisterPasswordStep> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eye = IconButton(
      tooltip: _obscure ? l10n.authShowPassword : l10n.authHidePassword,
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppColors.textMuted,
        size: 20,
      ),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return Form(
      key: widget.formKey,
      autovalidateMode: widget.submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthStepBar(step: 3, total: 3),
          ModernTextField(
            label: l10n.password,
            controller: widget.password,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.next,
            validator: Validators.signupPassword,
            suffixIcon: eye,
          ),
          PasswordRules(controller: widget.password),
          const SizedBox(height: 16),
          ModernTextField(
            label: l10n.registerConfirmPassword,
            hint: l10n.registerConfirmPlaceholder,
            controller: widget.confirm,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            validator: (v) =>
                Validators.signupConfirmPassword(v, widget.password.text),
            suffixIcon: PasswordMatchMark(
              password: widget.password,
              confirm: widget.confirm,
            ),
          ),
          const SizedBox(height: 10),
          RegisterTermsCheckbox(
            prefix: l10n.registerTermsPrefix,
            termsLabel: l10n.registerTermsLink,
            and: l10n.registerTermsAnd,
            privacyLabel: l10n.registerPrivacyLink,
            requiredMessage: l10n.registerTermsRequired,
            onTerms: widget.onTerms,
            onPrivacy: widget.onPrivacy,
          ),
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: Listenable.merge([widget.password, widget.confirm]),
            builder: (context, _) {
              final ready = PasswordRules.allMet(widget.password.text) &&
                  widget.confirm.text == widget.password.text;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PrimaryButton(
                    label: l10n.registerButton,
                    isLoading: widget.loading,
                    onPressed: ready ? widget.onCreate : null,
                  ),
                  if (!ready) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.registerButtonHint,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// "I agree to the Terms of Service & Privacy Policy" — required, as on the
/// web (its checkbox is `required`). Participates in the surrounding [Form].
class RegisterTermsCheckbox extends StatefulWidget {
  const RegisterTermsCheckbox({
    required this.prefix,
    required this.termsLabel,
    required this.and,
    required this.privacyLabel,
    required this.requiredMessage,
    required this.onTerms,
    required this.onPrivacy,
    super.key,
  });

  final String prefix;
  final String termsLabel;
  final String and;
  final String privacyLabel;
  final String requiredMessage;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  State<RegisterTermsCheckbox> createState() => _RegisterTermsCheckboxState();
}

class _RegisterTermsCheckboxState extends State<RegisterTermsCheckbox> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = widget.onTerms;
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = widget.onPrivacy;

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTypography.body(size: 13);
    final link = base.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.accentTintBorder,
    );

    return FormField<bool>(
      initialValue: false,
      validator: (agreed) => (agreed ?? false) ? null : widget.requiredMessage,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 48px minimum touch target around the box.
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Checkbox(
                    value: field.value ?? false,
                    onChanged: field.didChange,
                    activeColor: AppColors.accent,
                    checkColor: AppColors.onAccent,
                    side: BorderSide(
                      color: field.hasError
                          ? AppColors.error
                          : AppColors.borderStrong,
                      width: 1.5,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text.rich(
                      TextSpan(
                        style: base,
                        children: [
                          TextSpan(text: '${widget.prefix} '),
                          TextSpan(
                            text: widget.termsLabel,
                            style: link,
                            recognizer: _terms,
                          ),
                          TextSpan(text: ' ${widget.and} '),
                          TextSpan(
                            text: widget.privacyLabel,
                            style: link,
                            recognizer: _privacy,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  field.errorText ?? '',
                  style: AppTypography.body(size: 12, color: AppColors.error),
                ),
              ),
          ],
        );
      },
    );
  }
}
