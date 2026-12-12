import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/reaction.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The words for a reaction.
String reactionLabel(AppLocalizations l10n, ReactionType type) =>
    switch (type) {
      ReactionType.like => l10n.republicLike,
      ReactionType.love => l10n.republicReactLove,
      ReactionType.haha => l10n.republicReactHaha,
      ReactionType.wow => l10n.republicReactWow,
      ReactionType.sad => l10n.republicReactSad,
      ReactionType.angry => l10n.republicReactAngry,
    };

/// The Republic set for the shared [ReactionPicker], in [ReactionType] order.
List<FoxReaction> republicReactions(AppLocalizations l10n) => [
      for (final r in ReactionType.values)
        FoxReaction(r.emoji, reactionLabel(l10n, r)),
    ];

/// Hold Like (`FlowRepublicReact`): the screen dims under `scrimFocus`, the
/// held Like button stays lit above it, and the six reactions open just
/// above it with a "Slide, then let go" hint. Slide to pick and let go to
/// react; letting go away from the picker cancels. Letting go on the button
/// itself, without sliding, leaves the picker open to tap (and a screen
/// reader's long press opens it that way too).
class HoldToReact {
  HoldToReact({
    required this.anchor,
    required this.onPick,
    required this.lit,
  });

  /// The Like button's context: where the picker opens.
  final BuildContext anchor;
  final ValueChanged<ReactionType> onPick;

  /// The Like button drawn lit, over the scrim.
  final Widget lit;

  OverlayEntry? _entry;
  final _highlight = ValueNotifier<int?>(null);
  late Rect _button;
  late Offset _picker;

  static const double _width = 6 * ReactionPicker.slot + 16;
  static const double _height = ReactionPicker.slot + 12 + 7;

  bool get isOpen => _entry != null;

  /// Opens the picker over the screen.
  void start() {
    if (isOpen) return;
    final box = anchor.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero);
    _button = origin & box.size;
    final screen = MediaQuery.sizeOf(anchor);
    final left = math.max(8, math.min(_button.left, screen.width - _width - 8));
    _picker = Offset(left.toDouble(), math.max(_button.top - _height - 12, 8));
    _highlight.value = null;
    unawaited(HapticFeedback.mediumImpact());
    _entry = OverlayEntry(builder: _build);
    Overlay.of(anchor, rootOverlay: true).insert(_entry!);
  }

  /// The finger moved: raise the emoji under it, with a tick on each change.
  void move(Offset global) {
    final inBand =
        global.dy >= _picker.dy - 48 && global.dy <= _picker.dy + _height + 12;
    final i = ((global.dx - _picker.dx - 8) / ReactionPicker.slot).floor();
    final next = inBand && i >= 0 && i < ReactionType.values.length ? i : null;
    if (next != _highlight.value) {
      _highlight.value = next;
      if (next != null) ReactionPicker.unawaitedHaptic();
    }
  }

  /// The finger was lifted at [global].
  void end(Offset global) {
    final i = _highlight.value;
    if (i != null) {
      _pick(ReactionType.values[i]);
    } else if (!_button.inflate(8).contains(global)) {
      close();
    }
    // On the button itself: stay open to tap.
  }

  void close() {
    _entry?.remove();
    _entry = null;
    _highlight.value = null;
  }

  void _pick(ReactionType type) {
    close();
    onPick(type);
  }

  Widget _build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final reactions = republicReactions(l10n);
    final screen = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: close,
              child: ColoredBox(color: fox.scrimFocus),
            ),
          ),
        ),
        Positioned.fromRect(rect: _button, child: IgnorePointer(child: lit)),
        Positioned(
          left: _button.right + 8,
          top: _button.center.dy - 14,
          child: IgnorePointer(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(0, screen.width - _button.right - 16),
              ),
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fox.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.republicHoldHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 12,
                    color: fox.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: _picker.dx,
          top: _picker.dy,
          child: Material(
            type: MaterialType.transparency,
            child: ValueListenableBuilder<int?>(
              valueListenable: _highlight,
              builder: (_, highlighted, __) => ReactionPicker(
                reactions: reactions,
                highlighted: highlighted,
                onPick: (r) => _pick(
                  ReactionType.values[reactions.indexOf(r)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Who reacted (`FlowRepublicWho`): a tab for All and for each reaction
/// chosen, each with its count, and how many chose what.
Future<void> showReactionBreakdown(BuildContext context, String postId) =>
    showFoxSheet<void>(
      context: context,
      title: context.l10n.republicReactions,
      builder: (_) => _Breakdown(postId: postId),
    );

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final _breakdownProvider =
    FutureProvider.autoDispose.family<List<ReactionCount>, String>(
  (ref, postId) => ref.watch(republicRepositoryProvider).reactions(postId),
);

class _Breakdown extends ConsumerStatefulWidget {
  const _Breakdown({required this.postId});

  final String postId;

  @override
  ConsumerState<_Breakdown> createState() => _BreakdownState();
}

class _BreakdownState extends ConsumerState<_Breakdown> {
  /// The reaction shown; null is All.
  ReactionType? _only;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final counts = ref.watch(_breakdownProvider(widget.postId));
    return counts.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
      ),
      error: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          l10n.republicActionFailed,
          style: AppTypography.body(color: fox.muted),
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l10n.republicNoReactions,
              style: AppTypography.body(color: fox.muted),
            ),
          );
        }
        final total = list.fold(0, (sum, c) => sum + c.count);
        final shown = [
          for (final c in list)
            if (_only == null || c.type == _only) c,
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FoxChip(
                    label: l10n.republicWhoAll(total),
                    selected: _only == null,
                    onTap: () => setState(() => _only = null),
                  ),
                  for (final c in list) ...[
                    const SizedBox(width: 8),
                    FoxChip(
                      label: '${c.type.emoji} ${c.count}',
                      selected: _only == c.type,
                      onTap: () => setState(() => _only = c.type),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final c in shown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fox.sunken,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        c.type.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        reactionLabel(l10n, c.type),
                        style: AppTypography.body(
                          color: fox.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${c.count}',
                      style: AppTypography.cardTitle(color: fox.ink),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
