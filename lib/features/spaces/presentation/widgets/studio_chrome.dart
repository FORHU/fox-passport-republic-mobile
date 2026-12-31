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

/// One studio screen, drawn as the Foxer Spaces boards ("Add gear", "Add
/// service"). The page gives its steps and the current step's body; this
/// draws the rest the same way for every kind of listing:
///
/// * a round back button and the title, with "Save draft" at the right;
/// * the step bar, whose segments go to a step when tapped;
/// * one pill at the bottom (Continue, then [finalActions] on the last step)
///   with a line under it saying where the work stands;
/// * back (the button or the phone's) goes to the step before, and from the
///   first step leaves, asking first when there are changes not saved.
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

  /// Each step's name, in order.
  final List<String> steps;

  /// Zero-based.
  final int current;
  final ValueChanged<int> onSelectStep;

  /// The current step's content, under the step bar.
  final List<Widget> children;

  /// Goes to the step before; called by back on any step but the first.
  final VoidCallback onBack;
  final VoidCallback onNext;

  /// The pill on the last step, usually a [StudioFinalActions].
  final Widget finalActions;
  final bool loading;
  final bool loadFailed;
  final VoidCallback? onRetry;

  /// Changes not saved: leaving asks first.
  final bool dirty;
  final bool saving;

  /// Keeps what is there, from any step. Null where nothing can be kept.
  final Future<void> Function()? onSaveDraft;

  /// Already live: [onSaveDraft] keeps the changes and it stays live, so the
  /// header has no "Save draft" and leaving offers "Save changes".
  final bool live;

  /// More header actions, before "Save draft".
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
    // Back walks the steps before it leaves.
    final stepBack = ready && current > 0;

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
            steps: steps,
            onSelect: onSelectStep,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: children,
            ),
          ),
        ],
      );
    }

    return PopScope(
      canPop: !stepBack && (!dirty || saving),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (stepBack) {
          onBack();
        } else {
          unawaited(_confirmLeave(context));
        }
      },
      child: Scaffold(
        backgroundColor: fox.ground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    FoxIconButton(
                      key: const ValueKey('studio-back'),
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.studioBack,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(size: 20, color: fox.ink),
                      ),
                    ),
                    if (ready) ...actions,
                    if (ready && save != null && !live)
                      _HeaderChip(
                        label: l10n.studioSaveDraftShort,
                        onTap: saving ? null : () => unawaited(save()),
                      ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
        bottomNavigationBar: !ready
            ? null
            : StudioBar(
                note: live
                    ? l10n.studioNoteLive(current + 1, steps.length)
                    : l10n.studioNoteDraft(current + 1, steps.length),
                child: _last
                    ? finalActions
                    : FoxButton(
                        key: const ValueKey('studio-next'),
                        label: l10n.studioNext,
                        onPressed: onNext,
                        expand: true,
                      ),
              ),
      ),
    );
  }
}

enum _Leave { save, discard, stay }

/// "Save draft" in the header: an outlined pill, 36 to look at and 44 to tap.
class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fox.surface,
                  borderRadius: AppRadius.brPill,
                  border: Border.all(color: fox.line),
                ),
                child: Text(
                  label,
                  style: AppTypography.display(
                    size: 13,
                    color: onTap == null ? fox.faint : fox.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The last step's pill: send it for review, or save a live one's changes.
/// "Save draft" stays in the header, and back in the header.
class StudioFinalActions extends StatelessWidget {
  const StudioFinalActions({
    required this.submitLabel,
    required this.onSubmit,
    this.saving = false,
    super.key,
  });

  final String submitLabel;

  /// Null while it cannot be sent yet.
  final VoidCallback? onSubmit;
  final bool saving;

  @override
  Widget build(BuildContext context) => saving
      ? _SavingButton(label: submitLabel)
      : FoxButton(
          key: const ValueKey('studio-submit'),
          label: submitLabel,
          onPressed: onSubmit,
          expand: true,
        );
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
        height: 48,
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

/// The step bar from the boards: one 6 dp segment per step, lit up to the
/// current one, each labelled "2 · Price". With more than four steps only the
/// current one keeps its name (and more room); the rest show their number.
/// Tapping a step goes there.
class StudioHeader extends StatelessWidget {
  const StudioHeader({
    required this.current,
    required this.steps,
    required this.onSelect,
    super.key,
  });

  /// Zero-based.
  final int current;
  final List<String> steps;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final roomy = steps.length <= 4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              flex: roomy || i == current ? 3 : 1,
              child: Semantics(
                key: ValueKey('studio-step-$i'),
                button: true,
                selected: i == current,
                label: l10n.studioStepLabel(i + 1, steps[i]),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  // 6 dp to look at, 44 to tap with the label.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i <= current ? fox.primaryStrong : fox.line,
                            borderRadius: AppRadius.brPill,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          roomy || i == current
                              ? l10n.studioStepLabel(i + 1, steps[i])
                              : '${i + 1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            size: 12,
                            color: i == current ? fox.ink : fox.muted,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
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

/// The bar at the bottom, as on the boards: white, a hairline above it, the
/// action, and an optional [note] under it.
class StudioBar extends StatelessWidget {
  const StudioBar({required this.child, this.note, super.key});

  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final note = this.note;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              child,
              if (note != null) ...[
                const SizedBox(height: 10),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style:
                      AppTypography.body(size: 12, color: fox.muted).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
