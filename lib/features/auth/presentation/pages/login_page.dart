import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:flutter_template/features/auth/presentation/widgets/login_form.dart';

/// Log in — first screen of the auth stack, so no back arrow. After a
/// password reset it opens with [email] filled in and a note that the
/// password was updated.
class LoginPage extends StatelessWidget {
  const LoginPage({this.email, this.passwordUpdated = false, super.key});

  final String? email;
  final bool passwordUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthPageShell(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      style: AuthHeaderStyle.hero,
      child: LoginForm(email: email, passwordUpdated: passwordUpdated),
    );
  }
}
