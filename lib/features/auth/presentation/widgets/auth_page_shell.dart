import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/brand_logo.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Which top an [AuthPageShell] shows.
enum AuthHeaderStyle {
  /// Log in (canvas "Log in options", option A): a large white fox centred
  /// over a centred title.
  hero,

  /// The steps of Create account, Verify and password recovery (canvas
  /// "Create account" and "Forgot password" rows): a back button and a small
  /// fox in one row, then the title on the left.
  flow,
}

/// Shared chrome for every sign-in screen (mobile#687): the moving Nightfall
/// at the top with the white fox, the [title] and the [subtitle], and the
/// form on a light sheet with rounded top corners. With the keyboard open the
/// top shrinks to one slim row, so the sheet and its fields move up.
class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    this.style = AuthHeaderStyle.flow,
    this.contentKey,
    super.key,
  });

  /// The top's layout.
  final AuthHeaderStyle style;

  /// Changing it plays the form's entrance again, as when a screen moves to
  /// its next step without changing route.
  final Object? contentKey;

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

  /// How far Nightfall runs under the sheet, so its dark end fills the
  /// rounded corners (the canvas draws it to the sheet's top + 40).
  static const nightfallUnderSheet = 40.0;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final compact = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: fox.ink,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nightfall covers the top only, not the screen: drawn over the
            // whole screen its coral-to-ink fade ends behind the sheet, and
            // the top shows flat coral (mobile#690).
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: -nightfallUnderSheet,
                  child: NightfallBackground(),
                ),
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
                      style: style,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: _Sheet(contentKey: contentKey, child: child),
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
    required this.style,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool compact;
  final AuthHeaderStyle style;

  @override
  Widget build(BuildContext context) {
    final white = context.fox.onPrimary;
    final hero = style == AuthHeaderStyle.hero;
    final back = onBack == null
        ? null
        : hero || compact
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_rounded, color: white),
              )
            : _BackPill(onBack: onBack!);
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        textAlign: compact || !hero ? TextAlign.start : TextAlign.center,
        style: AppTypography.sheetTitle(
          color: white,
          size: compact
              ? 20
              : hero
                  ? 30
                  : 28,
        ),
      ),
    );
    final sub = subtitle == null
        ? null
        : Text(
            subtitle!,
            textAlign: hero ? TextAlign.center : TextAlign.start,
            style: AppTypography.bodyText(
              color: white.withValues(alpha: 0.9),
              size: 15,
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

    if (!hero) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (back != null)
                    Align(alignment: Alignment.centerLeft, child: back),
                  FoxLogo(size: 36, color: white),
                ],
              ),
            ),
            const SizedBox(height: 20),
            heading,
            if (sub != null) ...[const SizedBox(height: 6), sub],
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
          if (sub != null) ...[const SizedBox(height: 6), sub],
        ],
      ),
    );
  }
}

/// The flow screens' back button: a white arrow on a soft glass square.
class _BackPill extends StatelessWidget {
  const _BackPill({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final white = context.fox.onPrimary;
    return Tooltip(
      message: MaterialLocalizations.of(context).backButtonTooltip,
      child: Material(
        color: white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onBack,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.arrow_back_rounded, color: white, size: 20),
          ),
        ),
      ),
    );
  }
}

/// The light sheet that holds the form; it scrolls when the form is taller
/// than the room left.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child, this.contentKey});

  final Widget child;
  final Object? contentKey;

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
          .animate(key: ValueKey(contentKey))
          .fadeIn(duration: 280.ms, curve: Curves.easeOut)
          .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
    );
  }
}
