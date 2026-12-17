import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/citizens/citizen_profile.dart';
import 'package:flutter_template/shared/citizens/citizen_repository.dart';
import 'package:flutter_template/shared/citizens/social_links.dart';
import 'package:flutter_template/shared/follow/follow_button.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The Passport header (HANDOFF Phase 8, `FlowPassport`, `FlowPassportOther`):
/// centred avatar, name and tick, Following · Followers · Stamps, bio, a meta
/// line, then the buttons. Yours has the accent ring, Edit profile, Share
/// profile and your Tokens; someone else's has Follow and Message.
class PassportHeader extends ConsumerWidget {
  const PassportHeader({
    required this.profile,
    required this.isMe,
    required this.stampCount,
    required this.onShare,
    this.onMessage,
    this.messageLabel,
    super.key,
  });

  final CitizenProfile profile;
  final bool isMe;
  final int stampCount;
  final VoidCallback onShare;
  final VoidCallback? onMessage;

  /// Words for the message button when it is not "Message".
  final String? messageLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final counts = ref.watch(citizenCountsProvider(profile.id)).value;
    final place =
        [profile.city, profile.country].whereType<String>().join(', ');
    final since = profile.joinedAt?.year;
    final bio = profile.bio;
    void openPeople() => context.push(RouteNames.people);

    return Column(
      children: [
        const SizedBox(height: 8),
        FoxAvatar(
          name: profile.name,
          imageUrl: profile.imageUrl,
          size: 88,
          ring: isMe,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                profile.name,
                textAlign: TextAlign.center,
                style: AppTypography.display(size: 20, color: fox.ink),
              ),
            ),
            if (profile.verified) ...[
              const SizedBox(width: 6),
              const VerifiedTick(),
            ],
          ],
        ),
        if (profile.isPartner) ...[
          const SizedBox(height: 6),
          StatusChip(
            label: l10n.citizenPartner,
            colors: FoxPair(fox.goldSoft, fox.socialText),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: _Count(
                value: counts?.following,
                label: l10n.citizenFollowing,
                onTap: isMe ? openPeople : null,
              ),
            ),
            Flexible(
              child: _Count(
                value: counts?.followers,
                label: l10n.citizenFollowers,
                onTap: isMe ? openPeople : null,
              ),
            ),
            Flexible(
              child: _Count(value: stampCount, label: l10n.citizenStatStamps),
            ),
          ],
        ),
        if (bio != null) ...[
          const SizedBox(height: 12),
          Text(
            bio,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13.5, color: fox.ink),
          ),
        ] else if (isMe) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => context.push(RouteNames.profileEdit),
            child: Text(
              l10n.citizenAddBio,
              style: AppTypography.body(
                size: 13,
                color: fox.primaryText,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            if (place.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: fox.chip,
                  borderRadius: AppRadius.brPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.place_outlined, size: 14, color: fox.muted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(size: 12, color: fox.ink),
                      ),
                    ),
                  ],
                ),
              ),
            if (since != null)
              Text(
                l10n.citizenSince(DateFormat.y(locale).format(DateTime(since))),
                style: AppTypography.body(size: 12, color: fox.muted),
              ),
            if (profile.socialLinks.isNotEmpty)
              CitizenSocialLinks(links: profile.socialLinks),
          ],
        ),
        const SizedBox(height: 16),
        if (isMe)
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.profileEdit,
                  variant: FoxButtonVariant.secondary,
                  height: 40,
                  expand: true,
                  onPressed: () => context.push(RouteNames.profileEdit),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FoxButton(
                  label: l10n.passportShareProfile,
                  variant: FoxButtonVariant.secondary,
                  height: 40,
                  expand: true,
                  onPressed: onShare,
                ),
              ),
              const SizedBox(width: 8),
              const CoinsChip(holdSpaceWhileLoading: true),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: FollowButton(userId: profile.id, showCount: false),
              ),
              if (onMessage != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FoxButton(
                    label: messageLabel ?? l10n.citizenMessage,
                    variant: FoxButtonVariant.secondary,
                    height: 40,
                    expand: true,
                    onPressed: onMessage,
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// One count: the number over its label; null shows a dash while loading.
class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label, this.onTap});

  final int? value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Text(
              value == null ? '–' : '$value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.display(size: 17, color: fox.ink),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 12, color: fox.muted),
            ),
          ],
        ),
      ),
    );
  }
}
