import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_realtime.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_blocked_message.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_bubbles.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_composer.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_header.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_hold.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_members_sheet.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_request.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/voice_chat.dart';
import 'package:flutter_template/features/messages/presentation/widgets/foxer_chat_sheets.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_pay_bar.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_shop_sheet.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_wallet.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/blocks/blocked_ids.dart';
import 'package:flutter_template/shared/blocks/confirm_block.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_chat_rules.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One conversation (HANDOFF `FlowChat`). The bubbles, composer, header,
/// hold menu and request bar live in `widgets/chat/`.
class MessagesChatPage extends ConsumerStatefulWidget {
  const MessagesChatPage({
    required this.conversationId,
    this.conversation,
    super.key,
  });

  final String conversationId;
  final Conversation? conversation;

  @override
  ConsumerState<MessagesChatPage> createState() => _MessagesChatPageState();
}

/// The API's code when a citizen sends while only the event's Foxers can
/// (api#888).
const _adminsOnlyCode = 'CHAT_ADMINS_ONLY';

/// The API's answer to a second message while my message request waits.
const _requestPendingCode = 'REQUEST_PENDING';

class _MessagesChatPageState extends ConsumerState<MessagesChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  /// True while a voice note is being recorded or waits to be sent.
  final _voiceDraft = ValueNotifier<bool>(false);

  /// Set once a citizen has been told that only Foxers can send, so a refused
  /// send and the switch arriving don't both say so.
  bool _toldAdminsOnly = false;

  /// Messages from someone I blocked that I chose to see anyway.
  final Set<String> _shownBlocked = {};
  bool _sending = false;
  bool _changingPayer = false;
  bool _openingFoxers = false;
  bool _requestResolved = false;

  /// Their voice notes that were new when first shown, the ones I have
  /// played since, and the one set to start by itself.
  final _freshVoice = <String>{};
  final _playedVoice = <String>{};
  String? _autoplayVoice;

  /// The message being replied to, or edited, shown above the composer.
  ChatMessage? _replyTo;
  ChatMessage? _editing;

  /// Photos chosen but not yet sent.
  final List<PickedPhoto> _photos = [];

  DateTime _lastTypingSent = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _voiceDraft.dispose();
    super.dispose();
  }

  /// One of their notes ended: the next new one from them starts by itself.
  void _voicePlayed(ChatMessage message, List<ChatMessage> sorted) {
    final from = sorted.indexWhere((m) => m.id == message.id);
    final next = from < 0
        ? null
        : sorted
            .skip(from + 1)
            .where(
              (m) =>
                  m.senderId == message.senderId &&
                  m.voice != null &&
                  _freshVoice.contains(m.id) &&
                  !_playedVoice.contains(m.id),
            )
            .firstOrNull;
    setState(() {
      _playedVoice.add(message.id);
      _autoplayVoice = next?.id;
    });
  }

  Future<void> _markRead() async {
    try {
      await ref
          .read(messagesRepositoryProvider)
          .markRead(widget.conversationId);
      ref.invalidate(conversationsProvider);
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final conversations = ref.watch(conversationsProvider).asData?.value;
    // The list is the fresher source (mute and pin change it); the route's
    // copy covers the moment before the list has loaded.
    final conversation = conversations
            ?.where((item) => item.id == widget.conversationId)
            .firstOrNull ??
        widget.conversation;
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));
    ref.listen(conversationsProvider, _onConversationsChanged);
    final me = ref.watch(authControllerProvider).user;
    final currentUserId = me?.id;

    if (conversation == null) {
      return Scaffold(
        backgroundColor: fox.ground,
        body: SafeArea(
          child: Center(
            // A chat just opened from an event may not be in the list yet.
            child: ref.watch(conversationsProvider).isLoading
                ? CircularProgressIndicator(color: fox.primaryStrong)
                : Text(
                    l10n.messagesLoadFailed,
                    style: AppTypography.body(color: fox.muted),
                  ),
          ),
        ),
      );
    }

    final isRequest = conversation.isIncomingRequest &&
        conversation.hasPendingRequest &&
        !_requestResolved;
    final typing = ref.watch(typingProvider).contains(conversation.id);
    final waiting = _waitingForAccept(conversation, messages);
    final otherUserId = conversation.otherUserId;
    // A one-to-one voice chat between citizens (not an event group chat).
    final privateVoice = conversation.isVoiceOnly &&
        !conversation.isGroup &&
        !conversation.isInbox;
    // In a group, a blocked person's messages fold away (one-to-one chats
    // with them are closed by the block itself).
    final blocked = conversation.isGroup
        ? ref.watch(blockedUserIdsProvider)
        : const <String>{};
    final intro = isRequest
        ? ChatRequestIntro(
            conversation: conversation,
            onViewProfile: otherUserId == null
                ? null
                : () => context.push(RouteNames.citizen(otherUserId)),
          )
        : null;
    return Scaffold(
      backgroundColor: fox.ground,
      body: Column(
        children: [
          ChatTopBar(
            conversation: conversation,
            onBack: () => context.pop(),
            onMenu: (buttonContext) => _onMenu(buttonContext, conversation),
            onOpenProfile: _profileOpener(conversation),
          ),
          if (conversation.contextLabel != null)
            ChatBookingBanner(
              label: conversation.contextLabel!,
              onTap: () => context.go(RouteNames.tickets),
            ),
          if (privateVoice) const VoiceChatBanner(),
          if (_pinnedMessage(conversation, messages) case final pinned?)
            ChatPinnedBanner(
              text: pinned.content.trim().isEmpty
                  ? l10n.voiceMessage
                  : pinned.content,
            ),
          Expanded(
            child: messages.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: fox.primaryStrong),
              ),
              error: (_, __) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.messagesLoadFailed,
                      style: AppTypography.body(color: fox.muted),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(
                        chatMessagesProvider(widget.conversationId),
                      ),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
              data: (items) {
                final sorted = [...items]
                  ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
                if (sorted.isEmpty && intro == null && !typing) {
                  // An event's chat is there before anyone else is in it
                  // (api#877), so it says who comes and what to do.
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        conversation.bookingId == null
                            ? l10n.chatEmpty
                            : l10n.eventChatEmpty,
                        key: const Key('chat-empty'),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(color: fox.muted),
                      ),
                    ),
                  );
                }
                final lastOutgoingIndex = currentUserId == null
                    ? -1
                    : sorted.lastIndexWhere(
                        (message) => message.senderId == currentUserId,
                      );
                final children = <Widget>[if (intro != null) intro];
                DateTime? previousDate;
                for (var index = 0; index < sorted.length; index++) {
                  final message = sorted[index];
                  final date = message.createdAt.toLocal();
                  final newDay =
                      previousDate == null || !_sameDate(previousDate, date);
                  if (newDay) {
                    children.add(
                      ChatDatePill(label: _dateLabel(context, date)),
                    );
                  }
                  final mine = message.senderId == currentUserId;
                  if (!mine &&
                      !message.isSystem &&
                      blocked.contains(message.senderId) &&
                      !_shownBlocked.contains(message.id)) {
                    children.add(
                      ChatBlockedMessage(
                        onShow: () =>
                            setState(() => _shownBlocked.add(message.id)),
                      ),
                    );
                    previousDate = date;
                    continue;
                  }
                  final member = conversation.isGroup
                      ? conversation.members
                          .where((m) => m.id == message.senderId)
                          .firstOrNull
                      : null;
                  // In a group, theirs carry the sender's face and, at the
                  // start of a run from them, their name.
                  final grouped =
                      conversation.isGroup && !mine && !message.isSystem;
                  Widget fromSender(Widget bubble) {
                    if (!grouped) return bubble;
                    final before = index == 0 ? null : sorted[index - 1];
                    return GroupSenderRow(
                      name: member?.name ?? '',
                      imageUrl: member?.imgId,
                      time: message.createdAt,
                      // A run breaks, as on Discord, after 7 quiet minutes.
                      first: newDay ||
                          before == null ||
                          before.isSystem ||
                          before.senderId != message.senderId ||
                          message.createdAt.difference(before.createdAt) >
                              const Duration(minutes: 7),
                      onOpen: member == null ? null : () => _openMember(member),
                      child: bubble,
                    );
                  }

                  if (index == 0 &&
                      privateVoice &&
                      conversation.openedByVoiceRequest) {
                    children.add(
                      VoiceAcceptedLine(
                        name: conversation.title,
                        iAsked: mine,
                      ),
                    );
                  }
                  // Every chat draws a voice message the same way.
                  final voiceBubble = message.voice != null &&
                      message.content.isEmpty &&
                      !message.isSystem;
                  if (voiceBubble) {
                    if (!mine && !message.isRead) _freshVoice.add(message.id);
                    children.add(
                      fromSender(
                        VoiceChatBubble(
                          message: message,
                          isMine: mine,
                          unheard: !mine &&
                              _freshVoice.contains(message.id) &&
                              !_playedVoice.contains(message.id),
                          autoplay: _autoplayVoice == message.id,
                          onPlayed:
                              mine ? null : () => _voicePlayed(message, sorted),
                          receipts: !conversation.isGroup,
                          showTime: !grouped,
                          // An event chat's Foxers pin and delete (api#888).
                          // Foxers pin and delete; anyone can report
                          // someone else's voice note.
                          onLongPress: conversation.isChatAdmin || !mine
                              ? () => _showActions(
                                    message,
                                    mine: mine,
                                    voiceOnly: true,
                                    admin: conversation.isChatAdmin,
                                  )
                              : null,
                        ),
                      ),
                    );
                    previousDate = date;
                    continue;
                  }
                  children.add(
                    SwipeToReply(
                      // Only where the typed composer is, as the menu's Reply.
                      onReply: isRequest ||
                              conversation.isVoiceOnly ||
                              message.isSystem ||
                              message.voice != null
                          ? null
                          : () => _reply(message),
                      child: fromSender(
                        ChatBubble(
                          message: message,
                          isMine: mine,
                          showTime: !grouped,
                          senderName: mine
                              ? me?.name
                              : conversation.isGroup
                                  ? member?.name
                                  : conversation.title,
                          // A voice message has no menu, except for an event
                          // chat's Foxers, who pin and delete (api#888).
                          onLongPress: message.isSystem ||
                                  (message.voice != null &&
                                      !conversation.isChatAdmin)
                              ? null
                              : () => _showActions(
                                    message,
                                    mine: mine,
                                    voiceOnly: conversation.isVoiceOnly ||
                                        message.voice != null,
                                    admin: conversation.isChatAdmin,
                                  ),
                        ),
                      ),
                    ),
                  );
                  if (index == lastOutgoingIndex && message.isRead) {
                    children.add(
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8, right: 4),
                          child: Text(
                            l10n.messageSeen,
                            style: AppTypography.caption(
                              color: fox.muted,
                              size: 11,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  previousDate = date;
                }
                if (typing) children.add(const ChatTypingBubble());
                // Reversed, so the newest message sits at the bottom and a
                // short conversation is anchored there, as in any chat.
                return ListView(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: children.reversed.toList(),
                );
              },
            ),
          ),
          // Citizens talk to each other by voice here, and type to the event's
          // Foxers in a thread of their own, also while only Foxers can send.
          if (!isRequest &&
              conversation.bookingId != null &&
              !conversation.isChatAdmin &&
              conversation.eventId != null)
            TextTheFoxersBar(
              onTap: _openingFoxers
                  ? null
                  : () => _textTheFoxers(conversation.eventId!),
            ),
          // A message request I sent waits, once its first message is in.
          if (waiting) ChatRequestWaitingBar(name: conversation.title),
          SafeArea(
            top: false,
            // The voice composer fills the bottom inset itself.
            bottom: !conversation.isVoiceOnly ||
                conversation.adminsOnly ||
                isRequest,
            child: isRequest
                ? ChatRequestBar(
                    name: conversation.title,
                    onDecline: () => _resolveRequest(accept: false),
                    onAccept: () => _resolveRequest(accept: true),
                  )
                : conversation.isClosed ||
                        conversation.isReadOnly ||
                        conversation.isVoiceOnly && conversation.adminsOnly
                    ? EventChatMutedBar(
                        text: conversation.isClosed
                            ? l10n.foxerChatClosed
                            : conversation.isReadOnly
                                ? l10n.groupReadOnlyBar
                                : l10n.eventChatAdminsOnlyBar,
                      )
                    : conversation.isVoiceOnly
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (conversation.voice case final voice?)
                                VoiceWallet(balanceShownBelow: voice.payerIsMe),
                              if (conversation.voice case final voice?)
                                VoicePayBar(
                                  voice: voice,
                                  otherName: conversation.title,
                                  onAction:
                                      _changingPayer ? null : _setVoicePayer,
                                  onShop: () => showVoiceShopSheet(context),
                                ),
                              VoiceChatComposer(
                                onSend: _sendRecording,
                                hasDraft: _voiceDraft,
                                enabled: conversation.voice?.canSend ?? true,
                                note: conversation.bookingId == null
                                    ? null
                                    : l10n.eventChatCloses,
                              ),
                            ],
                          )
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: fox.surface,
                              border: Border(top: BorderSide(color: fox.line)),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_replyTo != null || _editing != null)
                                  ChatComposerStrip(
                                    title: _editing != null
                                        ? l10n.messageEditing
                                        : l10n.messageReplyingTo,
                                    text: (_editing ?? _replyTo)!.content,
                                    onCancel: _clearComposerMode,
                                  ),
                                if (_photos.isNotEmpty)
                                  ChatPhotosStrip(
                                    photos: _photos,
                                    onRemove: (i) =>
                                        setState(() => _photos.removeAt(i)),
                                    onAdd: _pickPhoto,
                                  ),
                                ChatComposer(
                                  controller: _messageController,
                                  sending: _sending,
                                  onSend: _send,
                                  onAttach: _pickPhoto,
                                  enabled: !waiting,
                                  onChanged: _signalTyping,
                                  onVoice: conversation.isChatAdmin ||
                                          conversation.isFoxerChat
                                      ? _sendRecording
                                      : null,
                                ),
                              ],
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  /// A typed chat I started that still waits for the other person to accept,
  /// after my one message while it waits.
  bool _waitingForAccept(
    Conversation conversation,
    AsyncValue<List<ChatMessage>> messages,
  ) {
    if (!conversation.hasPendingRequest ||
        conversation.isIncomingRequest ||
        conversation.isVoiceOnly) {
      return false;
    }
    final me = ref.watch(currentUserIdProvider);
    return messages.value?.any((m) => m.senderId == me && !m.isSystem) ?? false;
  }

  /// The message the pinned banner shows in an event chat, if any.
  ///
  /// The chat's own pinned-message read wins, because the pin can be older
  /// than the messages loaded on screen. Until that read has answered, a
  /// pinned message among the loaded ones stands in for it.
  ChatMessage? _pinnedMessage(
    Conversation conversation,
    AsyncValue<List<ChatMessage>> messages,
  ) {
    if (conversation.bookingId == null) return null;
    final fetched = ref.watch(pinnedMessageProvider(conversation.id));
    if (fetched.hasValue) return fetched.value;
    return messages.value?.where((m) => m.isPinned).firstOrNull;
  }

  void _clearComposerMode() {
    setState(() {
      if (_editing != null) _messageController.clear();
      _replyTo = null;
      _editing = null;
    });
  }

  Future<void> _pickPhoto() async {
    final room = chatMaxPhotos - _photos.length;
    if (room <= 0) return;
    try {
      final picker = ref.read(photoPickerProvider);
      final List<PickedPhoto> chosen;
      if (picker is MultiPhotoPicker) {
        chosen = await (picker as MultiPhotoPicker).pickMany(limit: room);
      } else {
        final one = await picker.pick();
        chosen = [if (one != null) one];
      }
      if (chosen.isNotEmpty && mounted) {
        setState(() {
          _photos.addAll(chosen.take(room));
          _editing = null;
        });
      }
    } on Object {
      if (mounted) _showError(context.l10n.messageUploadFailed);
    }
  }

  /// Tells the other person we are typing, at most every few seconds.
  void _signalTyping(String text) {
    if (text.isEmpty) return;
    final now = DateTime.now();
    if (now.difference(_lastTypingSent) < const Duration(seconds: 3)) return;
    _lastTypingSent = now;
    ref.read(realtimeServiceProvider)?.emit(
      RealtimeEvents.typing,
      {'conversationId': widget.conversationId},
    );
  }

  Future<void> _send() async {
    final content = _messageController.text.trim();
    final photos = List<PickedPhoto>.of(_photos);
    if ((content.isEmpty && photos.isEmpty) || _sending) return;
    final repository = ref.read(messagesRepositoryProvider);
    final editing = _editing;
    final replyTo = _replyTo;
    setState(() => _sending = true);
    try {
      if (editing != null) {
        await repository.editMessage(
          widget.conversationId,
          editing.id,
          content,
        );
      } else {
        // In order, so the photos arrive in the order they were chosen.
        final urls = <String>[];
        for (final photo in photos) {
          urls.add(await repository.uploadPhoto(photo));
        }
        await repository.sendMessage(
          widget.conversationId,
          content,
          replyToId: replyTo?.id,
          attachmentUrls: urls,
        );
      }
      _messageController.clear();
      if (mounted) {
        setState(() {
          _replyTo = null;
          _editing = null;
          _photos.clear();
        });
      }
      ref
        ..invalidate(chatMessagesProvider(widget.conversationId))
        ..invalidate(conversationsProvider);
    } on AppException catch (error) {
      if (!mounted) return;
      if (_isAdminsOnly(error)) {
        ref.invalidate(conversationsProvider);
        _tellAdminsOnly();
      } else if (error is UnauthorizedException &&
          error.code == _requestPendingCode) {
        // The request already has its one message: show the waiting state.
        ref
          ..invalidate(conversationsProvider)
          ..invalidate(chatMessagesProvider(widget.conversationId));
        _showError(context.l10n.chatRequestWaitingShort);
      } else {
        _showError(error.message);
      }
    } on Object {
      if (mounted) _showError(context.l10n.messageUploadFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<bool> _sendRecording(VoiceRecording recording) async {
    try {
      await ref.read(messagesRepositoryProvider).sendVoice(
            widget.conversationId,
            recording.clip,
            waveform: recording.waveform,
          );
      if (!mounted) return true;
      ref
        ..invalidate(chatMessagesProvider(widget.conversationId))
        ..invalidate(conversationsProvider);
      return true;
    } on AppException catch (error) {
      if (!mounted) return false;
      // A refusal means the chat's payment state, or who may send, changed
      // under us.
      ref.invalidate(conversationsProvider);
      if (_isAdminsOnly(error)) {
        _tellAdminsOnly();
      } else {
        _showError(error.message);
      }
    } on Object {
      if (mounted) _showError(context.l10n.voiceSendFailed);
    }
    return false;
  }

  bool _isAdminsOnly(AppException error) =>
      error is UnauthorizedException && error.code == _adminsOnlyCode;

  /// Says, once, that a Foxer turned on "Only Foxers can send" and what the
  /// citizen had going was not sent. The muted bar takes the composer's place
  /// when the chat reloads.
  void _tellAdminsOnly() {
    if (_toldAdminsOnly) return;
    _toldAdminsOnly = true;
    _showError(context.l10n.eventChatAdminsOnlyNotSent);
  }

  /// A Foxer turning on "Only Foxers can send" swaps a citizen's composer for
  /// the muted bar, which throws away a note being recorded or reviewed: say
  /// so, instead of letting it vanish.
  void _onConversationsChanged(
    AsyncValue<List<Conversation>>? previous,
    AsyncValue<List<Conversation>> next,
  ) {
    bool? mutedFor(AsyncValue<List<Conversation>>? value) => value?.value
        ?.where((c) => c.id == widget.conversationId)
        .map((c) => c.isVoiceOnly && c.adminsOnly)
        .firstOrNull;
    final before = mutedFor(previous);
    final after = mutedFor(next);
    if (after == null) return;
    if (!after) {
      _toldAdminsOnly = false;
      return;
    }
    if (before == false && _voiceDraft.value) _tellAdminsOnly();
    // The composer, and the note with it, is gone.
    _voiceDraft.value = false;
  }

  Future<void> _setVoicePayer(VoicePayerAction action) async {
    setState(() => _changingPayer = true);
    try {
      await ref
          .read(messagesRepositoryProvider)
          .setVoicePayer(widget.conversationId, action);
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    } on Object {
      if (mounted) _showError(context.l10n.voiceActionFailed);
    } finally {
      if (mounted) {
        setState(() => _changingPayer = false);
        ref.invalidate(conversationsProvider);
      }
    }
  }

  /// Replying and editing are typing, so a voice-only chat offers neither.
  Future<void> _showActions(
    ChatMessage message, {
    required bool mine,
    required bool voiceOnly,
    bool admin = false,
  }) async {
    final action = await showMessageHold(
      context,
      message: message,
      mine: mine,
      voiceOnly: voiceOnly,
      admin: admin,
    );
    if (action == null || !mounted) return;

    final repository = ref.read(messagesRepositoryProvider);
    try {
      switch (action) {
        case ReplyAction():
          _reply(message);
        case EditAction():
          setState(() {
            _replyTo = null;
            _editing = message;
            _messageController.text = message.content;
          });
        case DeleteAction():
          final confirmed = await _confirmDelete();
          if (confirmed != true) return;
          await repository.deleteMessage(widget.conversationId, message.id);
          ref
            ..invalidate(chatMessagesProvider(widget.conversationId))
            ..invalidate(pinnedMessageProvider(widget.conversationId));
        case PinAction(:final pinned):
          await repository.setMessagePinned(
            widget.conversationId,
            message.id,
            pinned: pinned,
          );
          ref
            ..invalidate(chatMessagesProvider(widget.conversationId))
            ..invalidate(pinnedMessageProvider(widget.conversationId));
        case ReactAction(:final emoji):
          final already = message.reactions.any((r) => r.emoji == emoji);
          await repository.react(
            widget.conversationId,
            message.id,
            already ? null : emoji,
          );
          ref.invalidate(chatMessagesProvider(widget.conversationId));
        case ReportAction():
          await fileReport(
            context,
            ref,
            target: ReportTarget.message,
            id: message.id,
            title: context.l10n.messageReportTitle,
          );
      }
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    }
  }

  Future<void> _reportMember(ChatMember member) => fileReport(
        context,
        ref,
        target: ReportTarget.user,
        id: member.id,
        title: member.name,
      );

  /// Blocking someone in a group leaves me in the chat with them: their
  /// messages fold away from then on.
  Future<void> _blockMember(ChatMember member) async {
    await confirmBlock(context, ref, userId: member.id, name: member.name);
  }

  Future<bool?> _confirmDelete() {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.fox.surface,
        title: Text(
          l10n.messageDeletedConfirm,
          style: AppTypography.sheetTitle(color: context.fox.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.messageCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.messageDelete,
              style: TextStyle(color: context.fox.danger),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmLeave() {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.fox.surface,
        title: Text(
          l10n.groupLeaveConfirm,
          style: AppTypography.sheetTitle(color: context.fox.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.messageCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.groupLeave,
              style: TextStyle(color: context.fox.danger),
            ),
          ),
        ],
      ),
    );
  }

  /// Tapping the header: the other person's profile, or nothing in a group
  /// or an event/venue inbox.
  VoidCallback? _profileOpener(Conversation conversation) {
    // A group's name and photo open who is in it.
    if (conversation.isGroup) {
      return () => _showMembers(conversation);
    }
    final id = conversation.otherUserId;
    if (id == null || conversation.isGroup || conversation.isInbox) return null;
    return () => context.push(
          hasFoxerRole(conversation.otherUserRoles)
              ? RouteNames.foxerById(id)
              : RouteNames.citizen(id),
        );
  }

  Future<void> _onMenu(
    BuildContext buttonContext,
    Conversation conversation,
  ) async {
    final item = await showChatMenu(buttonContext, conversation);
    if (item == null || !mounted) return;
    final repository = ref.read(messagesRepositoryProvider);
    try {
      switch (item) {
        case ChatMenuChoice.mute:
          await repository.setMuted(
            widget.conversationId,
            muted: !conversation.isMuted,
          );
        case ChatMenuChoice.pin:
          await repository.setPinned(
            widget.conversationId,
            pinned: !conversation.isPinned,
          );
        case ChatMenuChoice.block:
          final blocked = await confirmBlock(
            context,
            ref,
            userId: conversation.otherUserId!,
            name: conversation.title,
          );
          if (blocked && mounted) {
            ref.invalidate(conversationsProvider);
            context.pop();
          }
          return;
        case ChatMenuChoice.members:
          await _showMembers(conversation);
          return;
        case ChatMenuChoice.foxerChats:
          await context.push(RouteNames.foxerChats(conversation.eventId!));
          return;
        case ChatMenuChoice.leave:
          if (await _confirmLeave() != true || !mounted) return;
          await repository.leaveGroup(widget.conversationId);
          ref.invalidate(conversationsProvider);
          if (mounted) context.pop();
          return;
        case ChatMenuChoice.adminsOnly:
          await repository.setAdminsOnly(
            widget.conversationId,
            on: !conversation.adminsOnly,
          );
          ref.invalidate(chatMessagesProvider(widget.conversationId));
        case ChatMenuChoice.report:
          await fileReport(
            context,
            ref,
            target: ReportTarget.user,
            id: conversation.otherUserId!,
            title: conversation.title,
          );
          return;
      }
      ref.invalidate(conversationsProvider);
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    }
  }

  void _reply(ChatMessage message) => setState(() {
        _editing = null;
        _replyTo = message;
      });

  void _openMember(ChatMember member) => context.push(
        hasFoxerRole(member.roles)
            ? RouteNames.foxerById(member.id)
            : RouteNames.citizen(member.id),
      );

  Future<void> _showMembers(Conversation conversation) => showChatMembersSheet(
        context,
        conversation: conversation,
        onRemove: (m) => _removeMember(m, sideChat: conversation.isFoxerChat),
        onOpen: _openMember,
        onAdd: conversation.canManageFoxerChat
            ? () => _addFoxers(conversation)
            : null,
        meId: ref.read(currentUserIdProvider),
        onReport: _reportMember,
        onBlock: _blockMember,
      );

  /// Adds more of the event's Foxers to a Foxers-only side chat.
  Future<void> _addFoxers(Conversation conversation) async {
    final added = await showAddFoxersSheet(
      context,
      eventId: conversation.foxerEventId!,
      conversationId: widget.conversationId,
      inChat: {for (final m in conversation.members) m.id},
    );
    if (added ?? false) ref.invalidate(conversationsProvider);
  }

  /// Takes someone out of the chat, once a Foxer running it confirms: a
  /// citizen out of the event chat, or anyone but its starter out of a
  /// Foxers-only side chat.
  Future<bool> _removeMember(ChatMember member, {bool sideChat = false}) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.fox.surface,
        title: Text(
          sideChat
              ? l10n.foxerChatRemoveConfirm(member.name)
              : l10n.eventChatRemoveConfirm(member.name),
          style: AppTypography.sheetTitle(color: context.fox.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.messageCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.eventChatRemove,
              style: TextStyle(color: context.fox.danger),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return false;
    try {
      await ref
          .read(messagesRepositoryProvider)
          .removeMember(widget.conversationId, member.id);
      ref.invalidate(conversationsProvider);
      return true;
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
      return false;
    }
  }

  /// Opens the citizen's own text thread with the event's Foxers.
  Future<void> _textTheFoxers(String eventId) async {
    setState(() => _openingFoxers = true);
    try {
      final id =
          await ref.read(messagesRepositoryProvider).startEventInbox(eventId);
      ref.invalidate(conversationsProvider);
      if (mounted) unawaited(context.push(RouteNames.chat(id)));
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    } on Object {
      if (mounted) _showError(context.l10n.messageStartFailed);
    } finally {
      if (mounted) setState(() => _openingFoxers = false);
    }
  }

  Future<void> _resolveRequest({required bool accept}) async {
    try {
      final repository = ref.read(messagesRepositoryProvider);
      if (accept) {
        await repository.acceptRequest(widget.conversationId);
      } else {
        await repository.declineRequest(widget.conversationId);
      }
      if (!mounted) return;
      setState(() => _requestResolved = true);
      ref.invalidate(conversationsProvider);
      if (!accept) context.pop();
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    }
  }

  void _showError(String message) => showTopToast(context, message);

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  String _dateLabel(BuildContext context, DateTime date) {
    final now = DateTime.now();
    if (_sameDate(date, now)) return context.l10n.ticketToday;
    if (_sameDate(date, now.subtract(const Duration(days: 1)))) {
      return context.l10n.chatYesterday;
    }
    return DateFormat.MMMd(Localizations.localeOf(context).toString())
        .format(date);
  }
}
