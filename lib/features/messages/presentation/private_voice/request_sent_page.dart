import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/record_request_page.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Request sent (`4 · Request sent, Tokens on hold`).
class RequestSentPage extends ConsumerWidget {
  const RequestSentPage({required this.sent, super.key});

  final RequestSent sent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(authControllerProvider.select((s) => s.user));
    final card = sent.card;
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(
                  width: 150,
                  height: 80,
                  child: Stack(
                    children: [
                      FoxAvatar(
                        name: me?.name,
                        imageUrl: me?.imageUrl,
                        size: 80,
                      ),
                      Positioned(
                        left: 62,
                        child: FoxAvatar(
                          name: card.name,
                          imageUrl: card.imageUrl,
                          size: 80,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.voiceRequestSent,
                    style: AppTypography.screenTitle(color: fox.ink),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.voiceRequestSentBody(
                    card.name,
                    voicePillClock(sent.hello),
                  ),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyText(color: fox.muted, size: 15),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: fox.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: fox.line),
                  ),
                  child: Column(
                    children: [
                      if (sent.held > 0) ...[
                        _Fact(
                          icon: Icons.toll_rounded,
                          title: l10n.voiceTokensOnHold(sent.held),
                          body: l10n.voiceOnHoldBody,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _Fact(
                        icon: Icons.shield_rounded,
                        title: l10n.voiceOnly,
                        body: l10n.voiceOnlyBody,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FoxButton(
                  label: l10n.voiceSeeInMessages,
                  expand: true,
                  height: 52,
                  onPressed: () => context.go(RouteNames.messages),
                ),
                const SizedBox(height: 12),
                FoxButton(
                  label: l10n.voiceBackToVideo,
                  variant: FoxButtonVariant.secondary,
                  expand: true,
                  height: 52,
                  // This page took the recorder's place; under it is the
                  // Voice card, then the comments over the video.
                  onPressed: () {
                    context.pop();
                    if (context.canPop()) context.pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: fox.ground,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: fox.ink, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.cardTitle(color: fox.ink, size: 15),
              ),
              Text(body, style: AppTypography.bodyText(color: fox.muted)),
            ],
          ),
        ),
      ],
    );
  }
}
