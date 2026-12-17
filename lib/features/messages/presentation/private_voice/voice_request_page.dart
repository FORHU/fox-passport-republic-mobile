import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/widgets/verified_chips.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/voice_transcript.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final incomingVoiceRequestProvider = FutureProvider.autoDispose
    .family<IncomingVoiceRequest, String>((ref, id) async {
  final result =
      await ref.watch(voiceRequestRepositoryProvider).incomingOne(id);
  return result.fold((f) => throw Exception(f.message), (r) => r);
});

/// A voice request someone sent me (`5 · What she sees`): who is asking,
/// where they found me, their hello, then Accept or Decline, with Block and
/// Report. The gear sets who may send requests.
class VoiceRequestPage extends ConsumerStatefulWidget {
  const VoiceRequestPage({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<VoiceRequestPage> createState() => _VoiceRequestPageState();
}

class _VoiceRequestPageState extends ConsumerState<VoiceRequestPage> {
  bool _busy = false;

  Future<void> _accept() async {
    setState(() => _busy = true);
    final result =
        await ref.read(voiceRequestRepositoryProvider).accept(widget.requestId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (f) => showTopToast(context, f.message),
      (conversationId) {
        ref
          ..invalidate(incomingVoiceRequestsProvider)
          ..invalidate(conversationsProvider);
        context.pushReplacement(RouteNames.privateVoiceChat(conversationId));
      },
    );
  }

  Future<void> _decline() async {
    setState(() => _busy = true);
    final result = await ref
        .read(voiceRequestRepositoryProvider)
        .decline(widget.requestId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (f) => showTopToast(context, f.message),
      (_) {
        ref.invalidate(incomingVoiceRequestsProvider);
        showTopToast(context, context.l10n.voiceDeclined);
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final request = ref.watch(incomingVoiceRequestProvider(widget.requestId));
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  FoxIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.voiceRequestTitle,
                      style: AppTypography.screenTitle(color: fox.ink),
                    ),
                  ),
                  FoxIconButton(
                    icon: Icons.settings_rounded,
                    tooltip: l10n.voiceRequestSettings,
                    onPressed: () => showVoiceRequestSettings(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: request.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: fox.primaryStrong),
                ),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(
                      incomingVoiceRequestProvider(widget.requestId),
                    ),
                    child: Text(l10n.retry),
                  ),
                ),
                data: (r) => _Body(request: r),
              ),
            ),
            if (request.asData?.value case final r?)
              _Actions(
                request: r,
                busy: _busy,
                onAccept: _accept,
                onDecline: _decline,
              ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.request});

  final IncomingVoiceRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final from = request.from;
    final sub = AppTypography.bodyText(color: fox.muted, size: 15);
    final facts = [
      if (request.stamps > 0) l10n.voiceStamps(request.stamps),
      if (from.friendsInCommon.isNotEmpty)
        l10n.voiceFriendsInCommon(from.friendsInCommon.length),
    ].join(' · ');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(l10n.voiceRequestNote, style: sub),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: BorderRadius.circular(AppRadius.section),
            border: Border.all(color: fox.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FoxAvatar(name: from.name, imageUrl: from.imageUrl, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          from.name,
                          style: AppTypography.sheetTitle(
                            color: fox.ink,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 6),
                        VerifiedChips(
                          verified: from.verified,
                          roles: from.roles,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (request.foundIn != null)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.voiceFoundYouIn),
                      TextSpan(
                        text: request.foundIn,
                        style:
                            AppTypography.cardTitle(color: fox.ink, size: 15),
                      ),
                      if (facts.isNotEmpty) TextSpan(text: ' · $facts'),
                    ],
                  ),
                  style: sub,
                )
              else if (facts.isNotEmpty)
                Text(facts, style: sub),
              const SizedBox(height: 16),
              Text(
                l10n.voiceHelloFrom(from.name).toUpperCase(),
                style: AppTypography.eyebrow(color: fox.muted),
              ),
              const SizedBox(height: 8),
              VoicePill(note: request.hello),
              const SizedBox(height: 10),
              VoiceTranscript(note: request.hello),
            ],
          ),
        ),
      ],
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.request,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final IncomingVoiceRequest request;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final from = request.from;
    return Container(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.voiceDecline,
                  variant: FoxButtonVariant.dangerOutline,
                  expand: true,
                  height: 52,
                  onPressed: busy ? null : onDecline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FoxButton(
                  label: l10n.voiceAccept,
                  expand: true,
                  height: 52,
                  onPressed: busy ? null : onAccept,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () async {
                  final blocked = await confirmBlock(
                    context,
                    ref,
                    userId: from.userId,
                    name: from.name,
                  );
                  if (blocked && context.mounted) {
                    ref.invalidate(incomingVoiceRequestsProvider);
                    context.pop();
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: fox.muted,
                  minimumSize: const Size(0, 44),
                ),
                child: Text(l10n.voiceBlockName(from.name)),
              ),
              TextButton(
                onPressed: () => fileReport(
                  context,
                  ref,
                  target: ReportTarget.user,
                  id: from.userId,
                  title: l10n.voiceReportName(from.name),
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
      ),
    );
  }
}

/// "Who can send you voice requests": Everyone, People you follow, No one.
Future<void> showVoiceRequestSettings(BuildContext context) =>
    showFoxSheet<void>(
      context: context,
      title: context.l10n.voiceRequestSettingsTitle,
      builder: (_) => const _Settings(),
    );

class _Settings extends ConsumerStatefulWidget {
  const _Settings();

  @override
  ConsumerState<_Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<_Settings> {
  VoiceRequestAudience? _audience;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final r = await ref.read(voiceRequestRepositoryProvider).audience();
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _audience = r.getOrElse((_) => VoiceRequestAudience.everyone);
    });
  }

  Future<void> _pick(VoiceRequestAudience a) async {
    final before = _audience;
    setState(() => _audience = a);
    final r = await ref.read(voiceRequestRepositoryProvider).setAudience(a);
    if (!mounted) return;
    r.fold(
      (f) {
        setState(() => _audience = before);
        showTopToast(context, f.message);
      },
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    if (!_loaded) {
      return SizedBox(
        height: 160,
        child: Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
      );
    }
    final labels = {
      VoiceRequestAudience.everyone: l10n.voiceAudienceEveryone,
      VoiceRequestAudience.following: l10n.voiceAudienceFollowing,
      VoiceRequestAudience.nobody: l10n.voiceAudienceNobody,
    };
    return RadioGroup<VoiceRequestAudience>(
      groupValue: _audience,
      onChanged: (a) {
        if (a != null) unawaited(_pick(a));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in labels.entries)
            RadioListTile<VoiceRequestAudience>(
              value: e.key,
              title:
                  Text(e.value, style: AppTypography.bodyText(color: fox.ink)),
              activeColor: fox.primaryStrong,
              contentPadding: EdgeInsets.zero,
            ),
          Text(
            l10n.voiceAudienceNote,
            style: AppTypography.bodyText(color: fox.muted, size: 13),
          ),
        ],
      ),
    );
  }
}
