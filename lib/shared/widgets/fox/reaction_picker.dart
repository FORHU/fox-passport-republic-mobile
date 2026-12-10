import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// One emoji in a [ReactionPicker], with its spoken name.
class FoxReaction {
  const FoxReaction(this.emoji, this.label);

  final String emoji;
  final String label;
}

/// The hold-to-react picker (`HANDOFF.md` §0.7): a dark `ink` pill of emoji
/// slots. The slot under the finger ([highlighted]) rises into a 56
/// `primarySoft` circle with a 3 px `ink` ring and its label above it. A
/// caret points down at the source.
///
/// The emoji sets and their labels come from the caller (Republic: 👍 ❤️ 😂
/// 😮 😢 😡; chat: 👍 ❤️ 😂 🎉 🙏), so the labels can be localised.
class ReactionPicker extends StatelessWidget {
  const ReactionPicker({
    required this.reactions,
    required this.onPick,
    this.highlighted,
    super.key,
  });

  final List<FoxReaction> reactions;
  final ValueChanged<FoxReaction> onPick;

  /// The index under the finger while holding, if any.
  final int? highlighted;

  static const double slot = 44;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: fox.ink,
            borderRadius: AppRadius.brPill,
            border: Border.all(color: fox.onMedia.withValues(alpha: 0.12)),
            boxShadow: AppEffects.popoverShadowDark,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < reactions.length; i++)
                _Slot(
                  reaction: reactions[i],
                  raised: i == highlighted,
                  onTap: () {
                    unawaitedHaptic();
                    onPick(reactions[i]);
                  },
                ),
            ],
          ),
        ),
        // The caret: a 14 px square turned 45°, half hidden under the pill.
        Transform.translate(
          offset: const Offset(0, -7),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(width: 14, height: 14, color: fox.ink),
          ),
        ),
      ],
    );
  }

  /// A light tap, as the emoji is picked.
  static void unawaitedHaptic() => unawaited(HapticFeedback.selectionClick());
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.reaction,
    required this.raised,
    required this.onTap,
  });

  final FoxReaction reaction;
  final bool raised;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: true,
      selected: raised,
      label: reaction.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: ReactionPicker.slot,
          height: ReactionPicker.slot,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (!raised)
                Text(reaction.emoji, style: const TextStyle(fontSize: 26))
              else ...[
                Positioned(
                  bottom: 4,
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fox.primarySoft,
                      shape: BoxShape.circle,
                      border: Border.all(color: fox.ink, width: 3),
                    ),
                    child: Text(
                      reaction.emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 64,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: fox.ink,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Text(
                      reaction.label,
                      style: AppTypography.display(
                        size: 11,
                        color: fox.onMedia,
                      ),
                    ),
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
