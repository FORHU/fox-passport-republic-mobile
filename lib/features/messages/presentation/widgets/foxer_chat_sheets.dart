import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/event_foxer.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The longest name a Foxers chat takes, as the API does.
const foxerChatNameMax = 60;

/// Starts a Foxers-only side chat of [eventId]: a name and who is in it,
/// picked from the event's Foxers. Resolves to the new chat's id, or null.
Future<String?> showNewFoxerChatSheet(
  BuildContext context, {
  required String eventId,
}) {
  return showFoxSheet<String>(
    context: context,
    title: context.l10n.foxerChatNew,
    showClose: true,
    builder: (_) => _FoxerChatSheet(eventId: eventId),
  );
}

/// Adds more of [eventId]'s Foxers to a side chat, leaving out [inChat].
/// Resolves to whether anyone was added.
Future<bool?> showAddFoxersSheet(
  BuildContext context, {
  required String eventId,
  required String conversationId,
  required Set<String> inChat,
}) {
  return showFoxSheet<bool>(
    context: context,
    title: context.l10n.foxerChatAdd,
    showClose: true,
    builder: (_) => _FoxerChatSheet(
      eventId: eventId,
      conversationId: conversationId,
      inChat: inChat,
    ),
  );
}

/// What someone is on the event, in a few words.
String foxerKindsLabel(AppLocalizations l10n, List<String> kinds) => [
      for (final k in kinds)
        switch (k) {
          'organizer' => l10n.foxerKindOrganizer,
          'team' => l10n.foxerKindTeam,
          'venue' => l10n.foxerKindVenue,
          'service' => l10n.foxerKindService,
          'asset' => l10n.foxerKindAsset,
          _ => null,
        },
    ].whereType<String>().join(', ');

/// New chat when [conversationId] is null, else adding to it.
class _FoxerChatSheet extends ConsumerStatefulWidget {
  const _FoxerChatSheet({
    required this.eventId,
    this.conversationId,
    this.inChat = const {},
  });

  final String eventId;
  final String? conversationId;
  final Set<String> inChat;

  @override
  ConsumerState<_FoxerChatSheet> createState() => _FoxerChatSheetState();
}

class _FoxerChatSheetState extends ConsumerState<_FoxerChatSheet> {
  final _name = TextEditingController();
  final Set<String> _picked = {};
  bool _saving = false;

  bool get _adding => widget.conversationId != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready =>
      !_saving &&
      _picked.isNotEmpty &&
      (_adding || _name.text.trim().isNotEmpty);

  Future<void> _save() async {
    setState(() => _saving = true);
    final repository = ref.read(messagesRepositoryProvider);
    try {
      if (_adding) {
        await repository.addMembers(widget.conversationId!, [..._picked]);
        if (mounted) Navigator.of(context).pop(true);
      } else {
        final id = await repository.createFoxerChat(
          widget.eventId,
          name: _name.text.trim(),
          memberIds: [..._picked],
        );
        if (mounted) Navigator.of(context).pop(id);
      }
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showTopToast(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(currentUserIdProvider);
    final foxers = ref.watch(eventFoxersProvider(widget.eventId));
    // The sheet's background is a DecoratedBox, so the rows' ink needs a
    // Material of its own.
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_adding) ...[
              TextField(
                key: const ValueKey('foxer-chat-name'),
                controller: _name,
                maxLength: foxerChatNameMax,
                onChanged: (_) => setState(() {}),
                cursorColor: fox.primaryStrong,
                style: AppTypography.body(color: fox.ink),
                decoration: InputDecoration(
                  hintText: l10n.foxerChatName,
                  hintStyle: AppTypography.body(color: fox.muted),
                  filled: true,
                  fillColor: fox.chip,
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.brPill,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.foxerChatPeople,
                style: AppTypography.display(size: 15, color: fox.ink),
              ),
            ],
            Flexible(
              child: foxers.when(
                loading: () => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(color: fox.primaryStrong),
                  ),
                ),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () =>
                        ref.invalidate(eventFoxersProvider(widget.eventId)),
                    child: Text(l10n.retry),
                  ),
                ),
                data: (all) {
                  final choices = [
                    for (final f in all)
                      if (f.id != me && !widget.inChat.contains(f.id)) f,
                  ];
                  if (choices.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        l10n.foxerChatNoneToAdd,
                        textAlign: TextAlign.center,
                        style: AppTypography.body(color: fox.muted),
                      ),
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    children: [for (final f in choices) _row(l10n, f)],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            FoxButton(
              label: _adding ? l10n.foxerChatAddDone : l10n.foxerChatStart,
              expand: true,
              onPressed: _ready ? _save : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l10n, EventFoxer foxer) {
    final fox = context.fox;
    final kinds = foxerKindsLabel(l10n, foxer.kinds);
    return CheckboxListTile(
      key: ValueKey('foxer-${foxer.id}'),
      value: _picked.contains(foxer.id),
      onChanged: (on) => setState(() {
        if (on ?? false) {
          _picked.add(foxer.id);
        } else {
          _picked.remove(foxer.id);
        }
      }),
      activeColor: fox.primaryStrong,
      contentPadding: EdgeInsets.zero,
      secondary: FoxAvatar(name: foxer.name, imageUrl: foxer.imgId),
      title: Text(
        foxer.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.display(size: 15, color: fox.ink),
      ),
      subtitle: kinds.isEmpty
          ? null
          : Text(kinds, style: AppTypography.body(size: 12, color: fox.muted)),
    );
  }
}
