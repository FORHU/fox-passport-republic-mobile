import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/brand_logo.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Shared chrome for every sign-in screen (mobile#687, design canvas
/// "Log in options", option A): the moving Nightfall at the top with the
/// white fox, the [title] and the [subtitle], and the form on a light sheet
/// with rounded top corners. With the keyboard open the top shrinks to one
/// slim row, so the sheet and its fields move up.
class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    super.key,
  });

  /// The screen's one heading ("Welcome back").
  final String title;

  /// One short line under the title.
  final String? subtitle;

  /// Shows a back arrow at the top left when set.
  final VoidCallback? onBack;

  /// The form.
  final Widget child;

  /// The sheet's top corners; Nightfall shows behind them.
  static const sheetRadius = 28.0;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final compact = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: fox.ink,
        body: Stack(
          children: [
            const Positioned.fill(child: NightfallBackground()),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _Header(
                      title: title,
                      subtitle: subtitle,
                      onBack: onBack,
                      compact: compact,
                    ),
                  ),
                ),
                Expanded(child: _Sheet(child: child)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The white fox and the title on Nightfall; one slim row when [compact].
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.compact,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final white = context.fox.onPrimary;
    final back = onBack == null
        ? null
        : IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            icon: Icon(Icons.arrow_back_rounded, color: white),
          );
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        textAlign: compact ? TextAlign.start : TextAlign.center,
        style: AppTypography.sheetTitle(color: white, size: compact ? 20 : 30),
      ),
    );

    if (compact) {
      return Padding(
        padding: EdgeInsets.fromLTRB(back == null ? 24 : 8, 8, 24, 16),
        child: Row(
          children: [
            if (back != null) back,
            FoxLogo(size: 34, color: white),
            const SizedBox(width: 12),
            Expanded(child: heading),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Align(
              alignment: Alignment.centerLeft,
              child: back == null
                  ? null
                  : Transform.translate(
                      offset: const Offset(-16, 0),
                      child: back,
                    ),
            ),
          ),
          FoxLogo(size: 72, color: white),
          const SizedBox(height: 18),
          heading,
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTypography.bodyText(
                color: white.withValues(alpha: 0.9),
                size: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The light sheet that holds the form; it scrolls when the form is taller
/// than the room left.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AuthPageShell.sheetRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: fox.ink.withValues(alpha: 0.12),
            offset: const Offset(0, -10),
            blurRadius: 30,
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          28,
          24,
          24 + bottom,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: child,
          ),
        ),
      )
          // The only motion when moving between sign-in screens: the top
          // and the sheet stay put while the form rises into place.
          .animate()
          .fadeIn(duration: 280.ms, curve: Curves.easeOut)
          .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
    );
  }
}
