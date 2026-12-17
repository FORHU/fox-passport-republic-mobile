import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/follow/follow_button.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/voice/domain/voice_chat_rules.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/widgets/verified_chips.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Someone's Voice card, opened from their avatar in the comments.
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final voiceCardProvider =
    FutureProvider.autoDispose.family<VoiceCard, String>((ref, userId) async {
  final result = await ref.watch(voiceRequestRepositoryProvider).card(userId);
  return result.fold((f) => throw Exception(f.message), (card) => card);
});

/// Why the Private voice button is hidden, or null when it shows.
String? privateVoiceBlocked(
  BuildContext context, {
  required VoiceCard card,
  required bool meVerified,
  required bool meFoxer,
  required bool isMe,
}) {
  final l10n = context.l10n;
  if (isMe) return null;
  if (!meVerified) return l10n.voiceNeedVerifiedMe;
  if (meFoxer || card.isFoxer) return l10n.voiceCitizensOnly(card.name);
  if (!card.verified) return l10n.voiceNeedVerifiedThem(card.name);
  if (!card.canRequest) return l10n.voiceNotTakingRequests(card.name);
  return null;
}

/// The Voice card (`1 · Their voice card`): who they are, their voice
/// intro, what you share, Follow and Private voice.
class VoiceCardSheet extends ConsumerWidget {
  const VoiceCardSheet({required this.userId, this.postId, super.key});

  final String userId;

  /// The post whose comments it was opened from, kept with a request.
  final String? postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final card = ref.watch(voiceCardProvider(userId));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: card.when(
        loading: () => SizedBox(
          height: 240,
          child: Center(
            child: CircularProgressIndicator(color: fox.primaryStrong),
          ),
        ),
        error: (_, __) => SizedBox(
          height: 200,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.apiLoadFailed,
                  style: AppTypography.bodyText(color: fox.muted),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(voiceCardProvider(userId)),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (card) => _Card(card: card, postId: postId),
      ),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.card, this.postId});

  final VoiceCard card;
  final String? postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(authControllerProvider.select((s) => s.user));
    final isMe = me?.id == card.userId;
    final blocked = privateVoiceBlocked(
      context,
      card: card,
      meVerified: me?.isIdentityVerified ?? false,
      meFoxer: hasFoxerRole(me?.roleType ?? const []),
      isMe: isMe,
    );
    final chat = card.conversationId;
    final intro = card.intro;
    final shared = card.sharedEvent;
    final friends = card.friendsInCommon;
    final label = AppTypography.cardTitle(color: fox.ink, size: 15);
    final sub = AppTypography.bodyText(color: fox.muted, size: 13);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FoxAvatar(name: card.name, imageUrl: card.imageUrl, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      style: AppTypography.sheetTitle(color: fox.ink, size: 20),
                    ),
                    const SizedBox(height: 6),
                    VerifiedChips(verified: card.verified, roles: card.roles),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push(RouteNames.citizen(card.userId)),
                style: TextButton.styleFrom(
                  foregroundColor: fox.primaryText,
                  minimumSize: const Size(0, 44),
                ),
                child: Text(
                  l10n.voicePassportLink,
                  style: AppTypography.cardTitle(color: fox.primaryText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.voiceIntro.toUpperCase(),
            style: AppTypography.eyebrow(color: fox.muted),
          ),
          const SizedBox(height: 8),
          if (intro != null)
            VoicePill(note: intro, tone: VoicePillTone.theirs)
          else
            Text(l10n.voiceNoIntro, style: sub),
          if (shared != null || friends.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: fox.ground,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                children: [
                  if (shared != null)
                    _ContextRow(
                      icon: Icons.event_rounded,
                      title: l10n.voiceBothGoing(shared.title),
                      body: shared.when,
                      titleStyle: label,
                      bodyStyle: sub,
                    ),
                  if (shared != null && friends.isNotEmpty)
                    const SizedBox(height: 12),
                  if (friends.isNotEmpty)
                    _ContextRow(
                      icon: Icons.people_alt_rounded,
                      title: l10n.voiceFriendsInCommon(friends.length),
                      body: friends.length == 1
                          ? friends.first
                          : l10n.voiceAnd(
                              friends.sublist(0, friends.length - 1).join(', '),
                              friends.last,
                            ),
                      titleStyle: label,
                      bodyStyle: sub,
                    ),
                ],
              ),
            ),
          ],
          if (!isMe) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FollowButton(userId: card.userId, showCount: false),
                ),
                if (blocked == null || chat != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FoxButton(
                      label: chat != null
                          ? l10n.voiceOpenChat
                          : card.price == 0
                              ? l10n.voicePrivateButtonFree
                              : l10n.voicePrivateButton(card.price),
                      icon: chat != null
                          ? Icons.chat_bubble_rounded
                          : Icons.mic_rounded,
                      expand: true,
                      height: 52,
                      onPressed: () => chat != null
                          ? context.push(RouteNames.chat(chat))
                          : context.push(
                              RouteNames.voiceRequestRecord(
                                card.userId,
                                postId,
                              ),
                              extra: card,
                            ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              (chat != null ? null : blocked) ??
                  l10n.voiceCardFootnote(card.name),
              style: sub,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                TextButton(
                  onPressed: () => confirmBlock(
                    context,
                    ref,
                    userId: card.userId,
                    name: card.name,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: fox.muted,
                    minimumSize: const Size(0, 44),
                  ),
                  child: Text(l10n.voiceBlockName(card.name)),
                ),
                TextButton(
                  onPressed: () => fileReport(
                    context,
                    ref,
                    target: ReportTarget.user,
                    id: card.userId,
                    title: l10n.voiceReportName(card.name),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: fox.danger,
                    minimumSize: const Size(0, 44),
                  ),
                  child: Text(l10n.voiceReport),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ContextRow extends StatelessWidget {
  const _ContextRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.titleStyle,
    required this.bodyStyle,
  });

  final IconData icon;
  final String title;
  final String body;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: context.fox.ink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle),
                if (body.isNotEmpty) Text(body, style: bodyStyle),
              ],
            ),
          ),
        ],
      );
}
