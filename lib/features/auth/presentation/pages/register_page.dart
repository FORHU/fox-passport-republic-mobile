import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/data/models/consent_document_model.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:flutter_template/features/auth/presentation/widgets/register_form.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:go_router/go_router.dart';

/// Create account in three steps (api#817, mobile#698): who you are and
/// your email, the code emailed to it, then a password. No account exists
/// until the password step, and by then the email is proven theirs. The
/// account is signed in at once with no username, so the router opens
/// account setup to choose one.
///
/// Back keeps what was typed: from the code to the details, and from the
/// password to the details too, since the code is spent by then. Back on
/// the details goes to Log in.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  /// Seconds before another code can be sent.
  static const resendCooldown = 30;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _detailsKey = GlobalKey<FormState>();
  final _codeKey = GlobalKey<FormState>();
  final _passwordKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  int _step = 1;
  bool _detailsSubmitted = false;
  bool _codeSubmitted = false;
  bool _passwordSubmitted = false;

  /// The email the last code went to, and the token its code earned. A
  /// different email starts again.
  String? _codeSentTo;
  String? _token;
  List<ConsentDocumentModel> _registrationDocuments = const [];
  bool _registrationDocumentsFetchFailed = false;

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [
      _firstName,
      _middleName,
      _lastName,
      _email,
      _code,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _emailText => _email.text.trim().toLowerCase();

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = RegisterPage.resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  void _showError() {
    final error = ref.read(authControllerProvider).error;
    if (error != null) showTopToast(context, error);
  }

  Future<void> _continue() async {
    if (!_detailsSubmitted) setState(() => _detailsSubmitted = true);
    if (!_detailsKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final email = _emailText;
    if (email == _codeSentTo) {
      // Same email as before: its code (or token) still stands.
      setState(() => _step = _token != null ? 3 : 2);
      return;
    }
    final sent =
        await ref.read(authControllerProvider.notifier).startSignUp(email);
    if (!mounted) return;
    if (!sent) return _showError();
    _code.clear();
    setState(() {
      _codeSentTo = email;
      _token = null;
      _codeSubmitted = false;
      _step = 2;
    });
    _startCooldown();
  }

  Future<void> _verify() async {
    if (!_codeSubmitted) setState(() => _codeSubmitted = true);
    if (!_codeKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final token = await ref
        .read(authControllerProvider.notifier)
        .verifySignUpEmail(_codeSentTo!, _code.text);
    if (!mounted) return;
    if (token == null) return _showError();

    var documents = const <ConsentDocumentModel>[];
    var documentsFetchFailed = false;
    try {
      documents = await ref
          .read(consentRemoteDataSourceProvider)
          .registrationDocuments();
    } on Object {
      // Enforcement stays off while the Owner supplies the document versions.
      // The registration screen can still be used while the registry is empty.
      documentsFetchFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _token = token;
      _registrationDocuments = documents;
      _registrationDocumentsFetchFailed = documentsFetchFailed;
      _step = 3;
    });
  }

  Future<void> _resend() async {
    final sent = await ref
        .read(authControllerProvider.notifier)
        .startSignUp(_codeSentTo!);
    if (!mounted) return;
    if (!sent) return _showError();
    _code.clear();
    showTopToast(context, context.l10n.authNewCodeSent);
    _startCooldown();
  }

  void _back() {
    if (_step == 1) {
      context.go(RouteNames.login);
    } else {
      setState(() => _step = 1);
    }
  }

  Future<void> _create() async {
    if (!_passwordSubmitted) setState(() => _passwordSubmitted = true);
    if (!_passwordKey.currentState!.validate()) return;

    final consentApi = ref.read(consentRemoteDataSourceProvider);
    final consentDocuments = _registrationDocuments;

    final created =
        await ref.read(authControllerProvider.notifier).completeSignUp(
              email: _codeSentTo!,
              token: _token!,
              firstName: _firstName.text,
              middleName: _middleName.text,
              lastName: _lastName.text,
              password: _password.text,
            );
    if (!mounted) return;
    if (created) {
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId == null || _registrationDocumentsFetchFailed) {
        showTopToast(context, context.l10n.registerConsentRecordFailed);
        return;
      }
      if (consentDocuments.length == 2) {
        try {
          await consentApi.recordRegistrationAcceptance(
            userId: userId,
            documents: consentDocuments,
          );
        } on Object {
          if (mounted) {
            showTopToast(context, context.l10n.registerConsentRecordFailed);
          }
          return;
        }
      }
      if (!mounted) return;
      // Signed in: the router moves on to choosing a username.
      showTopToast(context, context.l10n.authAccountCreated);
    } else {
      _showError();
    }
  }

  Future<void> _openLegal(String type, String path) async {
    ConsentDocumentModel? document;
    for (final candidate in _registrationDocuments) {
      if (candidate.type == type) {
        document = candidate;
        break;
      }
    }

    if (document case final current?) {
      final title = type == 'terms'
          ? context.l10n.registerTermsLink
          : context.l10n.registerPrivacyLink;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.58,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dialogContext.l10n.registerConsentDocumentVersion(
                    current.version,
                    current.status,
                  ),
                  style: Theme.of(dialogContext).textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: SelectableText(current.canonicalMarkdown),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                MaterialLocalizations.of(dialogContext).closeButtonLabel,
              ),
            ),
          ],
        ),
      );
      return;
    }

    final opened = await openWebApp(path);
    if (!opened && mounted) {
      showTopToast(context, context.l10n.registerLegalUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authControllerProvider).isLoading;

    final (title, subtitle) = switch (_step) {
      1 => (l10n.registerTitle, l10n.registerSubtitle),
      2 => (l10n.verifyHeadline, l10n.verifyBody(_codeSentTo ?? '')),
      _ => (l10n.registerPasswordTitle, l10n.registerPasswordSubtitle),
    };

    return PopScope(
      // The system back gesture steps back through the form first.
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthPageShell(
        title: title,
        subtitle: subtitle,
        onBack: _back,
        contentKey: _step,
        child: switch (_step) {
          1 => RegisterDetailsStep(
              formKey: _detailsKey,
              submitted: _detailsSubmitted,
              firstName: _firstName,
              middleName: _middleName,
              lastName: _lastName,
              email: _email,
              loading: loading,
              onContinue: _continue,
              onLogIn: () => context.go(RouteNames.login),
            ),
          2 => RegisterCodeStep(
              formKey: _codeKey,
              submitted: _codeSubmitted,
              code: _code,
              loading: loading,
              secondsLeft: _secondsLeft,
              onVerify: _verify,
              onResend: _resend,
              onChangeEmail: _back,
            ),
          _ => RegisterPasswordStep(
              formKey: _passwordKey,
              submitted: _passwordSubmitted,
              password: _password,
              confirm: _confirm,
              loading: loading,
              onCreate: _create,
              onTerms: () => _openLegal('terms', '/terms'),
              onPrivacy: () => _openLegal('privacy', '/privacy'),
            ),
        },
      ),
    );
  }
}
