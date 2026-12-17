import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The pieces the Create account and password recovery steps share (design
/// canvas, "Create account" and "Forgot password" rows, mobile#687).

/// "Step 1 of 2" with one bar per step, filled up to the current one.
class AuthStepBar extends StatelessWidget {
  const AuthStepBar({required this.step, required this.total, super.key});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Text(
            context.l10n.registerStep(step, total).toUpperCase(),
            style: AppTypography.eyebrow(color: fox.muted),
          ),
          const SizedBox(width: 10),
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i < step ? fox.primaryStrong : fox.line,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The password policy as a live checklist, ticking each rule as the
/// password in [controller] meets it. The rules are the ones
/// [Validators.signupPassword] enforces, in the same order.
class PasswordRules extends StatelessWidget {
  const PasswordRules({required this.controller, super.key});

  final TextEditingController controller;

  static final _upper = RegExp('[A-Z]');
  static final _lower = RegExp('[a-z]');
  static final _digit = RegExp(r'\d');
  static final _symbol = RegExp(r'[^A-Za-z0-9\s]');

  /// Whether each rule holds for [password], in display order.
  static List<bool> check(String password) => [
        password.length >= Validators.passwordMinLength &&
            password.length <= Validators.passwordMaxLength,
        _upper.hasMatch(password),
        _lower.hasMatch(password),
        _digit.hasMatch(password),
        _symbol.hasMatch(password),
      ];

  /// Whether [password] meets every rule.
  static bool allMet(String password) => check(password).every((ok) => ok);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.passwordRuleLength,
      l10n.passwordRuleUpper,
      l10n.passwordRuleLower,
      l10n.passwordRuleNumber,
      l10n.passwordRuleSymbol,
    ];
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final met = check(controller.text);
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < labels.length; i++)
                    SizedBox(
                      width: width,
                      child: _Rule(label: labels[i], met: met[i]),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      checked: met,
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: met
                ? _Tick(key: const ValueKey(true), color: fox.success)
                : Container(
                    key: const ValueKey(false),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: fox.line, width: 2),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTypography.caption(
                color: met ? fox.ink : fox.muted,
                size: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(Icons.check_rounded, size: 12, color: context.fox.onPrimary),
    );
  }
}

/// A ✓ "Match" mark for a confirmation field, shown while [confirm] equals
/// [password] and is not empty.
class PasswordMatchMark extends StatelessWidget {
  const PasswordMatchMark({
    required this.password,
    required this.confirm,
    super.key,
  });

  final TextEditingController password;
  final TextEditingController confirm;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return ListenableBuilder(
      listenable: Listenable.merge([password, confirm]),
      builder: (context, _) {
        final match = confirm.text.isNotEmpty && confirm.text == password.text;
        if (!match) return const SizedBox(width: 12);
        return Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Tick(color: fox.success),
              const SizedBox(width: 6),
              Text(
                context.l10n.passwordsMatch,
                style: AppTypography.caption(
                  color: fox.successText,
                  size: 13,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A 6-digit code as six boxes. One hidden field takes the typing, so the
/// keyboard, autofill from a message and pasting the whole code all work;
/// the boxes show what it holds and where the next digit goes. It takes part
/// in the surrounding [Form] with [validator], its message under the boxes.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({
    required this.controller,
    this.label,
    this.validator,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;

  /// Shown above the boxes and read out with the field.
  final String? label;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  static const length = 6;

  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return FormField<String>(
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: AppTypography.bodyText(color: fox.ink, size: 13)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
          ],
          Stack(
            children: [
              ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  final code = widget.controller.text;
                  final next = code.length.clamp(0, CodeBoxes.length - 1);
                  return Row(
                    children: [
                      for (var i = 0; i < CodeBoxes.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _Box(
                            digit: i < code.length ? code[i] : '',
                            active: _focus.hasFocus && i == next,
                            error: field.hasError,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              // The field that takes the input, laid over the boxes and
              // drawn clear, so tapping any box focuses it.
              Positioned.fill(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  onChanged: field.didChange,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(CodeBoxes.length),
                  ],
                  showCursor: false,
                  // Fills the boxes' height, so a tap anywhere on them lands.
                  expands: true,
                  maxLines: null,
                  style: const TextStyle(color: Colors.transparent),
                  decoration: InputDecoration(
                    hintText: widget.label,
                    hintStyle: const TextStyle(color: Colors.transparent),
                    // Every border is set, so the theme draws none.
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    filled: false,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 2),
              child: Text(
                field.errorText ?? '',
                style: AppTypography.caption(color: fox.danger),
              ),
            ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.active, required this.error});

  final String digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final edge = error
        ? fox.danger
        : active
            ? fox.primaryStrong
            : fox.line;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: edge, width: active || error ? 1.5 : 1),
      ),
      child: digit.isEmpty && active
          ? Container(width: 2, height: 22, color: fox.primaryStrong)
          : Text(
              digit,
              style: AppTypography.sheetTitle(color: fox.ink, size: 24),
            ),
    );
  }
}
