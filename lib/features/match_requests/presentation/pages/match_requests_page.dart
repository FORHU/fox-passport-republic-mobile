import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_request_tile.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/segmented_pills.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

enum MatchRequestsTab { sent, inbox }

/// Match requests: the ones the person sent, and the ones they must answer
/// as an Event Foxer or a venue's Mayor (mobile#534).
class MatchRequestsPage extends ConsumerStatefulWidget {
  const MatchRequestsPage({this.initialTab = MatchRequestsTab.sent, super.key});

  final MatchRequestsTab initialTab;

  @override
  ConsumerState<MatchRequestsPage> createState() => _MatchRequestsPageState();
}

class _MatchRequestsPageState extends ConsumerState<MatchRequestsPage> {
  late MatchRequestsTab _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userId = ref.watch(currentUserIdProvider);
    final provider = _tab == MatchRequestsTab.sent
        ? myMatchRequestsV2Provider
        : matchRequestInboxProvider;
    final async = ref.watch(provider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.textPrimary,
        title: Text(l10n.mrTitle, style: AppTypography.display()),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async => ref.invalidate(provider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SegmentedPills<MatchRequestsTab>(
              value: _tab,
              onChanged: (t) => setState(() => _tab = t),
              options: [
                SegmentOption(MatchRequestsTab.sent, l10n.mrSent),
                SegmentOption(MatchRequestsTab.inbox, l10n.mrToAnswer),
              ],
            ),
            const SizedBox(height: 16),
            ...async.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                ),
              ],
              error: (_, __) => [
                AppStateView(
                  kind: AppStateKind.error,
                  title: l10n.apiLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(provider),
                ),
              ],
              data: (list) => list.isEmpty
                  ? [
                      AppStateView(
                        kind: AppStateKind.empty,
                        title: _tab == MatchRequestsTab.sent
                            ? l10n.mrEmptySent
                            : l10n.mrEmptyInbox,
                      ),
                    ]
                  : [
                      for (final MatchRequest r in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: MatchRequestTile(request: r, userId: userId),
                        ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}
