import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "Good morning, Aya": before noon morning, before 5 pm afternoon, then
/// evening (the cut-offs of `Helpers.greeting`).
String overviewGreeting(AppLocalizations l10n, String firstName, int hour) {
  if (firstName.isEmpty) return l10n.overviewGreetingNoName;
  if (hour < 12) return l10n.overviewGreetingMorning(firstName);
  if (hour < 17) return l10n.overviewGreetingAfternoon(firstName);
  return l10n.overviewGreetingEvening(firstName);
}

/// The top of a space's Overview: "Good morning, Aya" and, under it, who the
/// person is in this space.
class OverviewGreeting extends ConsumerWidget {
  const OverviewGreeting({this.subtitle, super.key});

  /// A line under the greeting, such as "Mayor of 2 venues".
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name.trim() ?? '';
    final first = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
    final greeting = overviewGreeting(l10n, first, DateTime.now().hour);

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
