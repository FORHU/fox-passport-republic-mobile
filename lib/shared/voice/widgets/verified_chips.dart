import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "18+ verified" (when [verified]) and the role chips, in one wrapping row.
class VerifiedChips extends StatelessWidget {
  const VerifiedChips({
    required this.verified,
    required this.roles,
    super.key,
  });

  final bool verified;
  final List<String> roles;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (verified)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: fox.successSoft,
              borderRadius: AppRadius.brPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, size: 14, color: fox.successText),
                const SizedBox(width: 4),
                Text(
                  context.l10n.voiceAdultVerified,
                  style: AppTypography.cardTitle(
                    color: fox.successText,
                    size: 12,
                  ),
                ),
              ],
            ),
          ),
        for (final role in roles)
          StatusChip(label: role, colors: FoxPair(fox.chip, fox.muted)),
      ],
    );
  }
}
