import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:flutter_template/features/auth/presentation/widgets/register_form.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:go_router/go_router.dart';

/// Create account in two steps (design canvas, "Create account" row,
/// mobile#687): who you are, then a password. Back on step 2 returns to
/// step 1 with everything still filled in; back on step 1 goes to Log in.
/// The account is created only at the end, so nothing is sent before the
/// password is set.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _detailsKey = GlobalKey<FormState>();
  final _passwordKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  int _step = 1;
  bool _detailsSubmitted = false;
  bool _passwordSubmitted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_detailsSubmitted) setState(() => _detailsSubmitted = true);
    if (!_detailsKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = 2);
  }

  void _back() {
    if (_step == 2) {
      setState(() => _step = 1);
    } else {
      context.go(RouteNames.login);
    }
  }

  Future<void> _create() async {
    if (!_passwordSubmitted) setState(() => _passwordSubmitted = true);
    if (!_passwordKey.currentState!.validate()) return;

    final email = _email.text.trim();
    final success = await ref.read(authControllerProvider.notifier).register(
          email,
          _password.text,
          name: _name.text.trim(),
          username: _username.text.trim(),
        );
    if (!mounted) return;

    if (success) {
      showTopToast(context, context.l10n.authAccountCreated);
      context.go(RouteNames.verifyEmailFor(email));
    } else {
      final error = ref.read(authControllerProvider).error;
      if (error != null) showTopToast(context, error);
    }
  }

  Future<void> _openLegal(String path) async {
    final opened = await openWebApp(path);
    if (!opened && mounted) {
      showTopToast(context, context.l10n.registerLegalUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authControllerProvider).isLoading;
    final details = _step == 1;

    return PopScope(
      // The system back gesture steps back through the form first.
      canPop: details,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthPageShell(
        title: details ? l10n.registerTitle : l10n.registerPasswordTitle,
        subtitle:
            details ? l10n.registerSubtitle : l10n.registerPasswordSubtitle,
        onBack: _back,
        contentKey: _step,
        child: details
            ? RegisterDetailsStep(
                formKey: _detailsKey,
                submitted: _detailsSubmitted,
                name: _name,
                email: _email,
                username: _username,
                onContinue: _continue,
                onLogIn: () => context.go(RouteNames.login),
              )
            : RegisterPasswordStep(
                formKey: _passwordKey,
                submitted: _passwordSubmitted,
                password: _password,
                confirm: _confirm,
                loading: loading,
                onCreate: _create,
                onTerms: () => _openLegal('/terms'),
                onPrivacy: () => _openLegal('/privacy'),
              ),
      ),
    );
  }
}
