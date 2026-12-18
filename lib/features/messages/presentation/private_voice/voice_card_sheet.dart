import 'dart:async';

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
import 'package:flutter_template/shared/widgets/route_settled.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Someone's Voice card, opened from their avatar in the comments.
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final voiceCardProvider =
    FutureProvider.autoDispose.family<VoiceCard, String>((ref, userId) async {
  // Kept for a minute, so the request sheet that replaces the card opens with
  // the card already in hand instead of loading it again mid-slide.
  final keep = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 1), keep.close);
  ref.onDispose(timer.cancel);
  final result = await ref.watch(voiceRequestRepositoryProvider).card(userId);
  return result.fold((f) => throw Exception(f.message), (card) => card);
});

/// Why Private voice is not offered to this viewer.
enum VoiceBlock { meUnverified, citizensOnly, themUnverified, notTaking }

/// Why the request button is hidden, or null when it shows.
VoiceBlock? privateVoiceBlocked({
  required VoiceCard card,
  required bool meVerified,
  required bool meFoxer,
  required bool isMe,
}) {
  if (isMe) return null;
  if (!meVerified) return VoiceBlock.meUnverified;
  if (meFoxer || card.isFoxer) return VoiceBlock.citizensOnly;
  if (!card.verified) return VoiceBlock.themUnverified;
  if (!card.canRequest) return VoiceBlock.notTaking;
  return null;
}

String _blockMessage(BuildContext context, VoiceBlock block, String name) {
  final l10n = context.l10n;
  return switch (block) {
    VoiceBlock.meUnverified => l10n.voiceNeedVerifiedMe,
    VoiceBlock.citizensOnly => l10n.voiceCitizensOnly(name),
    VoiceBlock.themUnverified => l10n.voiceNeedVerifiedThem(name),
    VoiceBlock.notTaking => l10n.voiceNotTakingRequests(name),
  };
}

/// The Voice card (`1 · Their voice card`): who they are, their voice
/// intro, what you share, then Follow and the request, or why there is none.
/// Passport, Block and Report sit behind the ⋯ menu.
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
      // The sheet slides in at its final height with nothing in it; the card
      // and its Follow button are built once it has stopped.
      child: RouteSettled(
        placeholder: const SizedBox(height: 320),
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
    final block = privateVoiceBlocked(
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(card: card, showMenu: !isMe),
          if (intro != null) ...[
            const SizedBox(height: 20),
            Text(
              l10n.voiceIntro.toUpperCase(),
              style: AppTypography.eyebrow(color: fox.muted),
            ),
            const SizedBox(height: 8),
            VoicePill(note: intro, tone: VoicePillTone.theirs),
          ],
          if (shared != null || friends.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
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
            const SizedBox(height: 20),
            if (block != null && chat == null) ...[
              _BlockedNotice(
                message: _blockMessage(context, block, card.name),
                onVerify: block == VoiceBlock.meUnverified
                    ? () => context.push(RouteNames.identity)
                    : null,
              ),
              const SizedBox(height: 12),
              FollowButton(userId: card.userId, showCount: false, large: true),
            ] else ...[
              _Actions(
                follow: FollowButton(
                  userId: card.userId,
                  showCount: false,
                  large: true,
                ),
                request: FoxButton(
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
                      // Replaces the card, so one sheet is on screen.
                      : context.pushReplacement(
                          RouteNames.voiceRequestRecord(card.userId, postId),
                          extra: card,
                        ),
                ),
              ),
              if (chat == null) ...[
                const SizedBox(height: 12),
                Text(l10n.voiceCardFootnote(card.name), style: sub),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

/// Follow and the request, half and half; stacked on a narrow screen, where
/// half a row would cut the request's label.
class _Actions extends StatelessWidget {
  const _Actions({required this.follow, required this.request});

  final Widget follow;
  final Widget request;

  static const _stackBelow = 340.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => box.maxWidth < _stackBelow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [request, const SizedBox(height: 12), follow],
              )
            : Row(
                children: [
                  Expanded(child: follow),
                  const SizedBox(width: 12),
                  Expanded(child: request),
                ],
              ),
      );
}

/// Three 52 high rows and their two dividers (`FoxPopoverMenu`).
const double _menuHeight = 3 * 52 + 2;

/// Avatar, name and chips, tapping through to the Passport, with the ⋯ menu.
class _Header extends ConsumerWidget {
  const _Header({required this.card, required this.showMenu});

  final VoiceCard card;
  final bool showMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: () => context.push(RouteNames.citizen(card.userId)),
            child: Semantics(
              button: true,
              label: l10n.voiceViewPassport,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FoxAvatar(
                    name: card.name,
                    imageUrl: card.imageUrl,
                    size: 56,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sheetTitle(
                            color: fox.ink,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 6),
                        VerifiedChips(
                          verified: card.verified,
                          roles: card.roles,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showMenu) ...[
          const SizedBox(width: 8),
          Builder(
            builder: (buttonContext) => FoxIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: l10n.voiceMoreFor(card.name),
              size: 40,
              onPressed: () => _showMenu(buttonContext, ref),
            ),
          ),
        ],
      ],
    );
  }

  /// View Passport, Block and Report, under the ⋯ button (as in the chat).
  void _showMenu(BuildContext buttonContext, WidgetRef ref) {
    final l10n = buttonContext.l10n;
    final box = buttonContext.findRenderObject()! as RenderBox;
    final top = box.localToGlobal(Offset.zero).dy;
    final anchor = box.localToGlobal(box.size.bottomRight(Offset.zero));
    showGeneralDialog<void>(
      context: buttonContext,
      barrierDismissible: true,
      barrierLabel:
          MaterialLocalizations.of(buttonContext).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, _, __) {
        final size = MediaQuery.sizeOf(dialogContext);
        final width = size.width;
        // The card is a short sheet at the bottom of the screen: when the menu
        // doesn't fit under the button, it opens above it.
        final fitsBelow = anchor.dy + 6 + _menuHeight <=
            size.height - MediaQuery.paddingOf(dialogContext).bottom - 8;

        // Closes the menu, then runs [action] from the card's own context.
        void choose(VoidCallback action) {
          Navigator.of(dialogContext).pop();
          if (buttonContext.mounted) action();
        }

        return Stack(
          children: [
            Positioned(
              top: fitsBelow ? anchor.dy + 6 : null,
              bottom: fitsBelow ? null : size.height - top + 6,
              right: (width - anchor.dx).clamp(8, width),
              child: FoxPopoverMenu(
                items: [
                  FoxMenuItem(
                    icon: Icons.person_rounded,
                    label: l10n.voiceViewPassport,
                    onTap: () => choose(
                      () => buttonContext.push(RouteNames.citizen(card.userId)),
                    ),
                  ),
                  FoxMenuItem(
                    icon: Icons.block_rounded,
                    label: l10n.voiceBlockName(card.name),
                    destructive: true,
                    onTap: () => choose(
                      () => confirmBlock(
                        buttonContext,
                        ref,
                        userId: card.userId,
                        name: card.name,
                      ),
                    ),
                  ),
                  FoxMenuItem(
                    icon: Icons.flag_rounded,
                    label: l10n.voiceReport,
                    destructive: true,
                    onTap: () => choose(
                      () => fileReport(
                        buttonContext,
                        ref,
                        target: ReportTarget.user,
                        id: card.userId,
                        title: l10n.voiceReportName(card.name),
                      ),
                    ),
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

/// Why there is no request button, with a way forward where there is one.
class _BlockedNotice extends StatelessWidget {
  const _BlockedNotice({required this.message, this.onVerify});

  final String message;
  final VoidCallback? onVerify;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 22, color: fox.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodyText(color: fox.ink),
                ),
              ),
            ],
          ),
          if (onVerify != null) ...[
            const SizedBox(height: 12),
            FoxButton(
              label: context.l10n.profileVerify,
              variant: FoxButtonVariant.secondary,
              expand: true,
              onPressed: onVerify,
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
