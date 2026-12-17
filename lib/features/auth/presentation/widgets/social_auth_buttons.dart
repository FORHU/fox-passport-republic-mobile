import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/data/datasources/social_credential_source.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Google and Facebook sign-in are on (Google verified on a device 21 Oct;
/// Facebook still needs its native config, see `FACEBOOK_NATIVE`). Set false
/// to show the buttons disabled.
const bool kSocialSignInEnabled = true;

/// The "OR" divider and the two stacked secondary buttons: Google and
/// Facebook. There is no Apple button: Apple is not a way to sign in or sign
/// up (mobile#687).
///
/// While [kSocialSignInEnabled] is false they render disabled and do nothing.
/// When it is true, they sign in on Android and iOS (and explain themselves
/// in a browser tab).
class SocialAuthButtons extends ConsumerWidget {
  const SocialAuthButtons({this.signUp = false, super.key});

  /// Create account's version: "Sign up with …" first, then an "or with
  /// email" divider leading into the form below. Log in's version has the
  /// "or" divider first, under its form.
  final bool signUp;

  Future<void> _signIn(
    BuildContext context,
    WidgetRef ref,
    SocialProvider provider,
  ) async {
    if (!ref.read(socialSignInSupportedProvider)) {
      showTopToast(context, context.l10n.authSocialUnavailable);
      return;
    }

    final ok = await ref
        .read(authControllerProvider.notifier)
        .loginWithSocial(provider);
    if (!context.mounted) return;

    if (ok) {
      context.go(RouteNames.home);
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (auth.socialAccountNotLinked) {
      // Two sentences: the default 3 s is too short to read them.
      showTopToast(
        context,
        context.l10n.authSocialAccountNotLinked,
        duration: const Duration(seconds: 10),
      );
      return;
    }
    final error = auth.error;
    if (error != null) showTopToast(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(authControllerProvider).isLoading;
    // Null `onPressed` makes the button render disabled.
    final loading = busy || !kSocialSignInEnabled;

    final divider = _OrDivider(signUp ? l10n.registerOrWithEmail : l10n.authOr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!signUp) divider,
        SecondaryButton(
          label: signUp
              ? l10n.registerSignUpWithGoogle
              : l10n.authContinueWithGoogle,
          icon: Icons.g_mobiledata_rounded,
          onPressed: loading
              ? null
              : () => _signIn(context, ref, SocialProvider.google),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: signUp
              ? l10n.registerSignUpWithFacebook
              : l10n.authContinueWithFacebook,
          icon: Icons.facebook_rounded,
          onPressed: loading
              ? null
              : () => _signIn(context, ref, SocialProvider.facebook),
        ),
        if (signUp) divider,
      ],
    );
  }
}

/// "OR" between two lines, as in the design canvas.
class _OrDivider extends StatelessWidget {
  const _OrDivider(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final line = Expanded(child: Container(height: 1, color: fox.line));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text.toUpperCase(),
              style: AppTypography.label(color: fox.muted),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
