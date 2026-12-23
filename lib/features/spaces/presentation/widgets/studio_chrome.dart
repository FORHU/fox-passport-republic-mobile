import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox_buttons.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

// The look and the flow every studio shares (venue, event, gear and service):
// a header that says where you are, cards that group the fields, a bar of
// actions at the bottom, and the same rules for drafts and leaving.

/// One studio screen. The page gives its steps and the current step's body;
/// this draws the rest the same way for every kind of listing:
///
/// * the step header, whose segments go to a step when tapped;
/// * "Save draft" in the app bar on every step but the last;
/// * Back and Next at the bottom, and [finalActions] on the last step;
/// * asking before leaving with changes not saved (Save, Discard, Keep).
class StudioScaffold extends StatelessWidget {
  const StudioScaffold({
    required this.title,
    required this.steps,
    required this.current,
    required this.onSelectStep,
    required this.children,
    required this.onBack,
    required this.onNext,
    required this.finalActions,
    this.loading = false,
    this.loadFailed = false,
    this.onRetry,
    this.dirty = false,
    this.saving = false,
    this.onSaveDraft,
    this.live = false,
    this.actions = const [],
    super.key,
  });

  final String title;

  /// Already live: [onSaveDraft] keeps the changes and it stays live, so the
  /// app bar has no "Save draft" and leaving offers "Save changes".

  /// Each step's name, in order.
  final List<String> steps;

  /// Zero-based.
  final int current;
  final ValueChanged<int> onSelectStep;

  /// The current step's content, under the header.
  final List<Widget> children;
  final VoidCallback onBack;
  final VoidCallback onNext;

  /// The bottom bar on the last step, usually a [StudioFinalActions].
  final Widget finalActions;
  final bool loading;
  final bool loadFailed;
  final VoidCallback? onRetry;

  /// Changes not saved: leaving asks first.
  final bool dirty;
  final bool saving;

  /// Keeps what is there as a draft, from any step. Null where a draft cannot
  /// be kept (a live listing only saves its changes).
  final Future<void> Function()? onSaveDraft;

  final bool live;

  /// More app bar actions, before "Save draft".
  final List<Widget> actions;

  bool get _last => current == steps.length - 1;

  Future<void> _confirmLeave(BuildContext context) async {
    final l10n = context.l10n;
    final save = onSaveDraft;
    final choice = await showDialog<_Leave>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.studioLeaveTitle),
        content: Text(l10n.studioLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_Leave.stay),
            child: Text(l10n.studioLeaveKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_Leave.discard),
            child: Text(l10n.studioLeaveDiscard),
          ),
          if (save != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(_Leave.save),
              child: Text(live ? l10n.studioSaveChanges : l10n.studioSaveDraft),
            ),
        ],
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case _Leave.save:
        await save?.call();
      case _Leave.discard:
        // Navigator.pop is not held back by the PopScope.
        Navigator.of(context).pop();
      case _Leave.stay || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final ready = !loading && !loadFailed;
    final save = onSaveDraft;

    final Widget body;
    if (loading) {
      body = Center(child: CircularProgressIndicator(color: fox.primary));
    } else if (loadFailed) {
      body = AppStateView(
        kind: AppStateKind.error,
        title: l10n.apiLoadFailed,
        actionLabel: l10n.retry,
        onAction: onRetry,
      );
    } else {
      body = Column(
        children: [
          StudioHeader(
            current: current,
            total: steps.length,
            title: steps[current],
            onSelect: onSelectStep,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: children,
            ),
          ),
        ],
      );
    }

    return PopScope(
      canPop: !dirty || saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave(context));
      },
      child: Scaffold(
        backgroundColor: fox.ground,
        appBar: AppBar(
          backgroundColor: fox.ground,
          surfaceTintColor: Colors.transparent,
          title: Text(title, style: AppTypography.display(size: 18)),
          actions: [
            if (ready) ...actions,
            if (ready && save != null && !live && !_last)
              TextButton(
                onPressed: saving ? null : () => unawaited(save()),
                child: Text(l10n.studioSaveDraftShort),
              ),
          ],
        ),
        body: body,
        bottomNavigationBar: !ready
            ? null
            : StudioBar(
                child: _last
                    ? finalActions
                    : Row(
                        children: [
                          if (current > 0) ...[
                            StudioBackButton(onPressed: onBack),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: FoxButton(
                              label: l10n.studioNext,
                              onPressed: onNext,
                              height: 52,
                              expand: true,
                            ),
                          ),
                        ],
                      ),
              ),
      ),
    );
  }
}

enum _Leave { save, discard, stay }

/// The last step's buttons. With [onDraft] (a draft or a new listing) the
/// main action gets a row of its own, with Back and Save draft under it:
/// three side by side do not fit a phone. Without it (a live listing) Back
/// sits beside the one action that saves the changes.
class StudioFinalActions extends StatelessWidget {
  const StudioFinalActions({
    required this.submitLabel,
    required this.onSubmit,
    required this.onBack,
    this.onDraft,
    this.saving = false,
    super.key,
  });

  final String submitLabel;

  /// Null while it cannot be sent yet.
  final VoidCallback? onSubmit;
  final VoidCallback onBack;
  final VoidCallback? onDraft;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final submit = saving
        ? _SavingButton(label: submitLabel)
        : FoxButton(
            label: submitLabel,
            onPressed: onSubmit,
            height: 52,
            expand: true,
          );
    final draft = onDraft;
    if (draft == null) {
      return Row(
        children: [
          StudioBackButton(onPressed: onBack),
          const SizedBox(width: 12),
          Expanded(child: submit),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: double.infinity, child: submit),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FoxButton(
                label: l10n.studioBack,
                onPressed: onBack,
                variant: FoxButtonVariant.secondary,
                height: 52,
                expand: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FoxButton(
                label: l10n.studioSaveDraft,
                onPressed: saving ? null : draft,
                variant: FoxButtonVariant.secondary,
                height: 52,
                expand: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The main action while it saves: the same size, with a spinner.
class _SavingButton extends StatelessWidget {
  const _SavingButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      label: label,
      button: true,
      enabled: false,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fox.primaryStrong.withValues(alpha: 0.6),
          borderRadius: AppRadius.brPill,
        ),
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            color: fox.onPrimary,
            strokeWidth: 2.5,
          ),
        ),
      ),
    );
  }
}

/// A note above a step: why something is the way it is.
class StudioNote extends StatelessWidget {
  const StudioNote({required this.text, this.alert = false, super.key});

  final String text;

  /// Red edge, for what has to be fixed; gold otherwise.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: alert ? fox.surface : fox.goldSoft,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: alert ? fox.danger : fox.goldLine),
      ),
      child: Text(
        text,
        style: AppTypography.body(size: 13, color: fox.ink),
      ),
    );
  }
}

/// Shown on a step the person tried to leave before it was complete: names
/// what is still needed, including what has no field of its own to flag.
class StudioNeeds extends StatelessWidget {
  const StudioNeeds({required this.items, super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) => StudioNote(
        text: context.l10n.studioStepNeeds(items.join(', ')),
        alert: true,
      );
}

/// One thing the review says is missing, and the step that asks for it.
typedef StudioMissing = ({String label, VoidCallback onTap});

/// The last step every studio shares: how the listing will look, then either
/// that it is ready or what is still missing, each a tap away from its step.
class StudioReview extends StatelessWidget {
  const StudioReview({
    required this.title,
    required this.missing,
    this.coverUrl,
    this.lines = const [],
    this.hasVideo = false,
    this.notes = const [],
    super.key,
  });

  final String title;
  final String? coverUrl;

  /// Short lines under the title: price, place, size.
  final List<String> lines;
  final bool hasVideo;

  /// What is still missing; empty says it is ready. Null leaves the status
  /// out, for a studio that shows its own checklist.
  final List<StudioMissing>? missing;

  /// More to say under the list (an overlap, a supplier not ready).
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final cover = coverUrl;
    final missing = this.missing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: fox.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (cover != null)
                      Image.network(
                        cover,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            ColoredBox(color: fox.sunken),
                      )
                    else
                      ColoredBox(
                        color: fox.sunken,
                        child: Icon(
                          Icons.image_outlined,
                          color: fox.faint,
                          size: 40,
                        ),
                      ),
                    if (hasVideo)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: fox.glassOnMedia,
                            borderRadius: AppRadius.brPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 16,
                                color: fox.onMedia,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.studioVideoTitle,
                                style: AppTypography.label(color: fox.onMedia),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.display(color: fox.ink),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    for (final line in lines)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          line,
                          style: AppTypography.body(
                            size: 13,
                            color: fox.muted,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (missing != null)
          StudioCard(
            child: missing.isEmpty
                ? Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: fox.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.studioReviewReady,
                          style: AppTypography.display(color: fox.ink),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.studioReviewMissing,
                        style: AppTypography.display(color: fox.ink),
                      ),
                      const SizedBox(height: 4),
                      for (final m in missing)
                        InkWell(
                          onTap: m.onTap,
                          borderRadius: AppRadius.brMd,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.radio_button_unchecked_rounded,
                                  size: 18,
                                  color: fox.danger,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    m.label,
                                    style: AppTypography.body(color: fox.ink),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: fox.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ...notes,
      ],
    );
  }
}

/// "STEP 2 OF 5", the step's name large, and a bar of segments, one for each
/// step. The ones up to the current step are lit; tapping one goes there.
class StudioHeader extends StatelessWidget {
  const StudioHeader({
    required this.current,
    required this.total,
    required this.title,
    required this.onSelect,
    super.key,
  });

  /// Zero-based.
  final int current;
  final int total;
  final String title;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studioStepOf(current + 1, total),
            style: AppTypography.label(color: fox.primaryStrong),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTypography.display(size: 26, color: fox.ink),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    key: ValueKey('studio-step-$i'),
                    button: true,
                    selected: i == current,
                    label: '${i + 1}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      // 4 dp to look at, 44 to tap.
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= current ? fox.primary : fox.lineStrong,
                            borderRadius: AppRadius.brPill,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A group of related fields on a surface of its own, with an optional title
/// and a line saying what it is for.
class StudioCard extends StatelessWidget {
  const StudioCard({
    required this.child,
    this.title,
    this.hint,
    this.tinted = false,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? hint;

  /// Tinted, for the one figure the card exists to show.
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tinted ? fox.primarySoft : fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: tinted ? fox.primarySoftBorder : fox.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(title!, style: AppTypography.display(color: fox.ink)),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint!,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ],
          if (title != null || hint != null) const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// The bar at the bottom: a hairline above it, and the actions inside.
class StudioBar extends StatelessWidget {
  const StudioBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: child,
        ),
      ),
    );
  }
}

/// Back as a square button beside the main action.
class StudioBackButton extends StatelessWidget {
  const StudioBackButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Tooltip(
      message: l10n.studioBack,
      child: Semantics(
        label: l10n.studioBack,
        button: true,
        excludeSemantics: true,
        child: Material(
          color: fox.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(color: fox.line),
          ),
          child: InkWell(
            onTap: onPressed,
            customBorder: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
            child: SizedBox.square(
              dimension: 52,
              child: Icon(Icons.arrow_back_rounded, color: fox.ink),
            ),
          ),
        ),
      ),
    );
  }
}
