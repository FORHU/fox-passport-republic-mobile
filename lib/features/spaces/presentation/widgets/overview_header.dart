import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The top of a space's Overview: "Hi, Aya" and, under it, who the person is
/// in this space.
class OverviewGreeting extends ConsumerWidget {
  const OverviewGreeting({this.subtitle, super.key});

  /// A line under the greeting, such as "Event Owner of 2 packages".
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name.trim() ?? '';
    final first = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
    final greeting =
        first.isEmpty ? l10n.overviewGreetingNoName : l10n.overviewHi(first);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.screenTitle(color: context.fox.ink),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: AppTypography.body(size: 13, color: context.fox.muted),
            ),
          ],
        ],
      ),
    );
  }
}
