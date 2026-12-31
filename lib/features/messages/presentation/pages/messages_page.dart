import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_realtime.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/widgets/new_chat_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Foxers is an event's Foxers-only side chats, shown only to someone in one.
enum _ConversationFilter { all, bookings, groups, foxers, requests }

/// The inbox (HANDOFF Phase 7, board `FlowMessages`).
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({this.showBack = false, super.key});

  /// A back arrow, for when it is opened from another screen (the Venue
  /// space's More menu) rather than being a tab of its own.
  final bool showBack;

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  _ConversationFilter _filter = _ConversationFilter.all;
  final _searchController = TextEditingController();
  String _query = '';
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final conversations = ref.watch(conversationsProvider);
    final hasFoxerChats =
        conversations.asData?.value.any((c) => c.isFoxerChat) ?? false;
    final voice = ref.watch(voiceRequestsOnProvider)
        ? ref.watch(incomingVoiceRequestsProvider).asData?.value ?? const []
        : const <IncomingVoiceRequest>[];
    final pendingVoice = [
      for (final v in voice)
        if (v.request.status == VoiceRequestStatus.pending) v,
    ];
    final requestCount = (conversations.asData?.value
                .where((item) => item.isIncomingRequest)
                .length ??
            0) +
        pendingVoice.length;
    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  if (widget.showBack) ...[
                    FoxIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => context.pop(),
                      size: 40,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _searching
                        ? TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                            style: AppTypography.body(color: fox.ink),
                            decoration: InputDecoration(
                              hintText: l10n.messageSearchHint,
                              hintStyle: AppTypography.body(color: fox.muted),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          )
                        : Text(
                            l10n.messages,
                            style: AppTypography.display(
                              size: 26,
                              color: fox.ink,
                            ),
                          ),
                  ),
                  FoxIconButton(
                    icon:
                        _searching ? Icons.close_rounded : Icons.search_rounded,
                    tooltip: l10n.messageSearchHint,
                    onPressed: () => setState(() {
                      _searching = !_searching;
                      if (!_searching) {
                        _searchController.clear();
                        _query = '';
                      }
                    }),
                    size: 40,
                  ),
                  const SizedBox(width: 8),
                  FoxIconButton(
                    icon: Icons.edit_outlined,
                    tooltip: l10n.messageNew,
                    onPressed: _newChat,
                    variant: FoxIconButtonVariant.filledPrimary,
                    size: 40,
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final filter in _ConversationFilter.values)
                    if (filter != _ConversationFilter.foxers || hasFoxerChats)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FoxChip(
                          selected: _filter == filter,
                          label: _filterLabel(l10n, filter),
                          count: filter == _ConversationFilter.requests &&
                                  requestCount > 0
                              ? requestCount
                              : null,
                          onTap: () => setState(() => _filter = filter),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: conversations.when(
                loading: () => const ListLoading(round: true, leadingSize: 48),
                error: (_, __) => _LoadError(
                  message: l10n.messagesLoadFailed,
                  onRetry: () => ref.invalidate(conversationsProvider),
                ),
                data: (items) => _list(context, items),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<Conversation> items) {
    final l10n = context.l10n;
    final fox = context.fox;
    // A side chat whose event is over sits below the open ones.
    final matching = items.where(_matches);
    final visible = [
      ...matching.where((c) => !(c.isFoxerChat && c.isClosed)),
      ...matching.where((c) => c.isFoxerChat && c.isClosed),
    ];
    final onAll = _filter == _ConversationFilter.all && _query.isEmpty;
    final requests = onAll
        ? items.where((item) => item.isIncomingRequest).toList()
        : const <Conversation>[];
    // Private voice requests sit at the top of All and Requests.
    final voiceOn = ref.watch(voiceRequestsOnProvider);
    final voice = voiceOn &&
            _query.isEmpty &&
            (onAll || _filter == _ConversationFilter.requests)
        ? [
            for (final v
                in ref.watch(incomingVoiceRequestsProvider).asData?.value ??
                    const <IncomingVoiceRequest>[])
              if (v.request.status == VoiceRequestStatus.pending) v,
          ]
        : const <IncomingVoiceRequest>[];
    // The ones I sent sit under them: waiting, or just answered.
    final now = DateTime.now();
    final sent = voiceOn &&
            _query.isEmpty &&
            (onAll || _filter == _ConversationFilter.requests)
        ? [
            for (final r
                in ref.watch(outgoingVoiceRequestsProvider).asData?.value ??
                    const <OutgoingVoiceRequest>[])
              if (r.shownInInbox(now)) r,
          ]
        : const <OutgoingVoiceRequest>[];
    // On All, the requests sit in their own row at the top.
    final chats = onAll
        ? visible.where((item) => !item.isIncomingRequest).toList()
        : visible;
    final pinned = onAll
        ? chats.where((c) => c.isPinned).toList()
        : const <Conversation>[];
    final rest = onAll ? chats.where((c) => !c.isPinned).toList() : chats;

    final children = <Widget>[
      if (_filter == _ConversationFilter.requests)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            l10n.inboxRequestsNote,
            style: AppTypography.body(size: 12.5, color: fox.muted),
          ),
        ),
      if (voice.isNotEmpty) ...[
        _eyebrow(l10n.voiceRequestsSection),
        for (final v in voice) _VoiceRequestTile(request: v),
      ],
      if (sent.isNotEmpty) ...[
        _eyebrow(l10n.voiceSentRequestsSection),
        for (final r in sent) _SentVoiceRequestTile(request: r, now: now),
      ],
      if (requests.isNotEmpty)
        _RequestsRow(
          requests: requests,
          onTap: () => setState(() => _filter = _ConversationFilter.requests),
        ),
      if (pinned.isNotEmpty) ...[
        _eyebrow(l10n.inboxPinned),
        for (final c in pinned) _tile(c),
        _eyebrow(l10n.inboxAllChats),
      ],
      for (final c in rest) _tile(c),
    ];

    if (chats.isEmpty && requests.isEmpty && voice.isEmpty && sent.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            items.isEmpty ? l10n.messagesEmpty : l10n.inboxNoResults,
            textAlign: TextAlign.center,
            style: AppTypography.body(color: fox.muted),
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: fox.primaryStrong,
      backgroundColor: fox.surface,
      onRefresh: () async {
        ref
          ..invalidate(conversationsProvider)
          ..invalidate(incomingVoiceRequestsProvider)
          ..invalidate(outgoingVoiceRequestsProvider);
        try {
          await ref.read(conversationsProvider.future);
        } on Object {
          // The page shows its own error state with a retry.
        }
      },
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: FoxBottomNav.overlap),
        children: children,
      ),
    );
  }

  Widget _eyebrow(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: EyebrowLabel(text),
      );

  Widget _tile(Conversation conversation) => _ConversationTile(
        conversation: conversation,
        onTap: () => context.push(
          RouteNames.chat(conversation.id),
          extra: conversation,
        ),
      );

  Future<void> _newChat() async {
    final id = await showNewChatSheet(context);
    if (id != null && mounted) unawaited(context.push(RouteNames.chat(id)));
  }

  bool _matches(Conversation conversation) {
    final filterMatches = switch (_filter) {
      _ConversationFilter.all => true,
      _ConversationFilter.bookings =>
        conversation.contextLabel != null || conversation.isInbox,
      _ConversationFilter.groups =>
        conversation.isGroup && !conversation.isFoxerChat,
      _ConversationFilter.foxers => conversation.isFoxerChat,
      _ConversationFilter.requests => conversation.hasPendingRequest,
    };
    if (!filterMatches) return false;
    if (_query.isEmpty) return true;
    final query = _query.toLowerCase();
    return conversation.title.toLowerCase().contains(query) ||
        (conversation.contextLabel?.toLowerCase().contains(query) ?? false) ||
        (conversation.foxerEventName?.toLowerCase().contains(query) ?? false);
  }

  String _filterLabel(AppLocalizations l10n, _ConversationFilter filter) =>
      switch (filter) {
        _ConversationFilter.all => l10n.messageFilterAll,
        _ConversationFilter.bookings => l10n.messageFilterBookings,
        _ConversationFilter.groups => l10n.messageFilterGroups,
        _ConversationFilter.foxers => l10n.messageFilterFoxers,
        _ConversationFilter.requests => l10n.messageFilterRequests,
      };
}

/// "2 message requests": who wants to message you, as one row at the top of
/// All. Tapping it shows the Requests.
class _RequestsRow extends StatelessWidget {
  const _RequestsRow({required this.requests, required this.onTap});

  final List<Conversation> requests;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final shown = requests.take(2).toList();
    final names = shown.map((c) => c.title).join(l10n.inboxAnd);
    return InkWell(
      key: const Key('inbox-requests-row'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                children: [
                  for (var i = 0; i < shown.length; i++)
                    Positioned(
                      left: i * 14.0,
                      top: i * 10.0,
                      child: FoxAvatar(
                        name: shown[i].title,
                        imageUrl: shown[i].avatarUrl,
                        size: 38,
                        ring: true,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.inboxRequestsCount(requests.length),
                    style: AppTypography.display(size: 15, color: fox.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    names,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 13, color: fox.muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: fox.faint),
          ],
        ),
      ),
    );
  }
}

/// One conversation (HANDOFF `FlowMessages`): the avatar, then the name with
/// its tick and inbox tag, the booking it is about, and the last message.
class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({
    required this.conversation,
    required this.onTap,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final typing = ref.watch(typingProvider).contains(conversation.id);
    final unread = conversation.unreadCount > 0;
    final inboxTag = !conversation.isInbox
        ? null
        : conversation.inboxType == 'event'
            ? l10n.messageEventInbox
            : l10n.messageVenueInbox;
    // A booking chat names its booking on a line of its own, and a side chat
    // its event.
    final event = conversation.foxerEventName;
    final booking = conversation.isFoxerChat
        ? (conversation.isClosed
            ? l10n.messageFoxerChatClosedLine(event ?? '')
            : l10n.messageFoxerChatLine(event ?? ''))
        : conversation.isInbox
            ? null
            : conversation.contextLabel;
    final said = switch (conversation.preview) {
      LastMessageText(:final text) => text,
      LastMessagePost() => l10n.messageSentPost,
      LastMessageAttachment() => l10n.messageSentAttachment,
      LastMessageVoice() => l10n.voiceMessage,
      LastMessageNone() => null,
    };
    final request = conversation.hasPendingRequest && said == null;
    final (preview, previewStyle) = typing
        ? (
            l10n.messageTyping,
            AppTypography.body(size: 13, color: fox.primaryText)
                .copyWith(fontStyle: FontStyle.italic),
          )
        : request
            ? (
                l10n.messageRequestPending,
                AppTypography.body(size: 13, color: fox.primaryStrong)
                    .copyWith(fontWeight: FontWeight.w700),
              )
            : conversation.lastMessageIsMine
                ? (
                    '${l10n.messageYou}${said ?? ''}',
                    AppTypography.body(size: 13, color: fox.muted),
                  )
                : (
                    said ?? '',
                    unread
                        ? AppTypography.body(size: 13, color: fox.ink)
                            .copyWith(fontWeight: FontWeight.w600)
                        : AppTypography.body(size: 13, color: fox.muted),
                  );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            FoxAvatar(
              // No name draws the group icon.
              name: conversation.isGroup && conversation.avatarUrl == null
                  ? null
                  : conversation.title,
              imageUrl: conversation.avatarUrl,
              size: 52,
              square: conversation.isInbox,
              online: conversation.otherUserOnline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (conversation.isPinned) ...[
                              Icon(
                                Icons.push_pin_rounded,
                                size: 13,
                                color: fox.muted,
                              ),
                              const SizedBox(width: 3),
                            ],
                            Flexible(
                              child: Text(
                                conversation.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.display(
                                  size: 15,
                                  color: fox.ink,
                                ),
                              ),
                            ),
                            if (conversation.otherUserVerified) ...[
                              const SizedBox(width: 4),
                              const VerifiedTick(size: 14),
                            ],
                            if (inboxTag != null) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: StatusChip(
                                  label: inboxTag,
                                  colors: fox.statusDraft,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (conversation.lastMessageAt != null)
                        Text(
                          _compactTime(context, conversation.lastMessageAt!),
                          style: unread
                              ? AppTypography.display(
                                  size: 12,
                                  color: fox.primaryStrong,
                                )
                              : AppTypography.body(size: 12, color: fox.muted),
                        ),
                    ],
                  ),
                  if (booking != null && booking.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          conversation.isFoxerChat
                              ? Icons.groups_2_outlined
                              : Icons.confirmation_number_outlined,
                          size: 13,
                          color: fox.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            booking,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 11.5,
                              color: fox.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: previewStyle,
                        ),
                      ),
                      if (conversation.isMuted)
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Icon(
                            Icons.notifications_off_outlined,
                            size: 14,
                            color: fox.muted,
                          ),
                        ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fox.primaryStrong,
                            borderRadius: AppRadius.brPill,
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            textAlign: TextAlign.center,
                            style: AppTypography.display(
                              size: 11,
                              color: fox.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _compactTime(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    final elapsed = DateTime.now().difference(date);
    if (elapsed.inMinutes < 1) return context.l10n.messageNow;
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h';
    if (elapsed.inDays < 7) return DateFormat.E(locale).format(date);
    return DateFormat.MMMd(locale).format(date);
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTypography.body(color: context.fox.muted)),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

/// A private voice request at the top of the inbox; opens the request.
class _VoiceRequestTile extends StatelessWidget {
  const _VoiceRequestTile({required this.request});

  final IncomingVoiceRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final from = request.from;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: FoxAvatar(name: from.name, imageUrl: from.imageUrl, size: 48),
      title: Text(
        l10n.voiceRequestFrom(from.name),
        style: AppTypography.cardTitle(color: fox.ink, size: 15),
      ),
      subtitle: Text(
        l10n.voiceRequestTileSub(voicePillClock(request.hello.duration)),
        style: AppTypography.body(size: 13, color: fox.primaryText),
      ),
      trailing: Icon(Icons.mic_rounded, color: fox.primaryStrong),
      onTap: () =>
          context.push<void>(RouteNames.voiceRequestDetail(request.request.id)),
    );
  }
}

/// A voice request I sent, under the incoming ones: who it went to and where
/// it stands. Opens their Voice card, which says Open chat once accepted.
class _SentVoiceRequestTile extends StatelessWidget {
  const _SentVoiceRequestTile({required this.request, required this.now});

  final OutgoingVoiceRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final to = request.to;
    final (status, color) = request.isWaiting(now)
        ? (
            l10n.voiceSentWaiting(_closesIn(request.expiresAt.difference(now))),
            fox.primaryText,
          )
        : request.request.status == VoiceRequestStatus.declined
            ? (l10n.voiceSentDeclined, fox.danger)
            : (l10n.voiceSentNoAnswer, fox.muted);
    final title = l10n.voiceSentTo(to.name);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: FoxAvatar(name: to.name, imageUrl: to.imageUrl, size: 48),
      title: Text(
        title,
        style: AppTypography.cardTitle(color: fox.ink, size: 15),
      ),
      subtitle: Text(
        status,
        style: AppTypography.body(size: 13, color: color),
      ),
      trailing: Icon(
        request.isWaiting(now)
            ? Icons.hourglass_top_rounded
            : Icons.mic_none_rounded,
        color: fox.faint,
      ),
      onTap: () => context.push<void>(RouteNames.voiceCard(to.userId)),
    );
  }

  /// 41h, or 25m inside the last hour.
  static String _closesIn(Duration left) => left.inMinutes >= 60
      ? '${left.inHours}h'
      : '${left.inMinutes.clamp(1, 59)}m';
}
