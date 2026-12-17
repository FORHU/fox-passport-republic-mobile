import 'package:flutter_template/shared/voice/domain/voice_chat_rules.dart';

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.contextLabel,
    required this.lastMessage,
    required this.lastMessageIsMine,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.isGroup,
    required this.isInbox,
    required this.inboxType,
    required this.isPinned,
    required this.isMuted,
    required this.status,
    required this.isIncomingRequest,
    required this.otherUserId,
    required this.otherUserVerified,
    required this.otherUserRoles,
    this.lastMessageHasPost = false,
    this.lastMessageHasAttachments = false,
    this.otherUserOnline = false,
    this.avatarUrl,
    this.bookingId,
    this.voiceOnly = false,
    this.lastMessageIsVoice = false,
    this.voice,
    this.openedByVoiceRequest = false,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final otherUser = _asMap(json['otherUser']);
    final inbox = _asMap(json['inbox']);
    final lastMessage = _asMap(json['lastMessage']);
    final isInbox = json['isInbox'] == true;
    final isGroup = json['isGroup'] == true;
    final rawRoles = otherUser == null ? null : otherUser['roleType'];
    final roles = rawRoles is List
        ? rawRoles.whereType<String>().toList(growable: false)
        : const <String>[];
    final title = isInbox
        ? inbox == null
            ? null
            : inbox['name']
        : isGroup
            ? json['name']
            : otherUser == null
                ? null
                : otherUser['name'];
    final createdAt = json['createdAt'];
    final lastMessageAt = json['lastMessageAt'];

    if (json['id'] is! String ||
        title is! String ||
        createdAt is! String ||
        (lastMessageAt != null && lastMessageAt is! String)) {
      throw const FormatException('Invalid conversation response');
    }

    return Conversation(
      id: json['id'] as String,
      title: title,
      contextLabel: json['contextLabel'] as String?,
      lastMessage: lastMessage?['content'] as String?,
      lastMessageIsMine: lastMessage?['isMine'] == true,
      lastMessageAt: DateTime.tryParse(lastMessageAt as String? ?? createdAt),
      lastMessageHasPost: lastMessage?['hasSharedPost'] == true,
      lastMessageHasAttachments: lastMessage?['hasAttachments'] == true,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      isGroup: isGroup,
      isInbox: isInbox,
      inboxType: inbox == null ? null : inbox['type'] as String?,
      isPinned: json['isPinned'] == true,
      isMuted: json['isMuted'] == true,
      status: json['status'] == 'pending' ? 'pending' : 'accepted',
      isIncomingRequest: json['isIncomingRequest'] == true,
      otherUserId: otherUser?['id'] as String?,
      otherUserVerified: otherUser?['identityVerifiedAt'] != null,
      otherUserRoles: roles,
      otherUserOnline: otherUser?['isOnline'] == true,
      avatarUrl: (otherUser?['imgId'] ?? json['imgId']) as String?,
      bookingId: json['bookingId'] as String?,
      voiceOnly: json['voiceOnly'] == true,
      lastMessageIsVoice: lastMessage?['isVoice'] == true,
      voice: VoiceState.fromJson(_asMap(json['voice'])),
      openedByVoiceRequest: json['openedByVoiceRequest'] == true,
    );
  }

  final String id;
  final String title;
  final String? contextLabel;
  final String? lastMessage;
  final bool lastMessageIsMine;
  final DateTime? lastMessageAt;

  /// The last message carried a post or files (api#514). One sent without a
  /// caption has no text, so the inbox says what it was instead.
  final bool lastMessageHasPost;
  final bool lastMessageHasAttachments;
  final int unreadCount;
  final bool isGroup;
  final bool isInbox;
  final String? inboxType;
  final bool isPinned;
  final bool isMuted;
  final String status;
  final bool isIncomingRequest;
  final String? otherUserId;
  final bool otherUserVerified;
  final List<String> otherUserRoles;
  final bool otherUserOnline;

  /// The other person's photo, or the group's.
  final String? avatarUrl;

  /// Set on the group chat of a booked event (api#645).
  final String? bookingId;

  /// The server's word that this private chat is between two citizens
  /// (api#657).
  final bool voiceOnly;
  final bool lastMessageIsVoice;

  /// Who pays for the voice messages, while they are paid for (api#658).
  final VoiceState? voice;

  /// Opened by an accepted private voice request: voice only, for a window.
  final bool openedByVoiceRequest;

  /// People send recordings here instead of typing. A booked event's group
  /// chat is voice only; a one-to-one chat follows [isVoiceOnlyChat]: the
  /// server's word that both are Citizens ([voiceOnly]) never takes text
  /// from a venue or event inbox or a Foxer, and a voice request always
  /// makes it voice only.
  bool get isVoiceOnly {
    if (bookingId != null) return true;
    if (isGroup) return voiceOnly;
    return isVoiceOnlyChat(
      // The server sets voiceOnly only when neither side is a Foxer.
      meIsFoxer: !voiceOnly && !openedByVoiceRequest,
      otherIsFoxer: isInbox || hasFoxerRole(otherUserRoles),
      openedByVoiceRequest: openedByVoiceRequest,
    );
  }

  bool get hasPendingRequest => status == 'pending';

  /// What the inbox line shows, as the web does: the text when there is
  /// any, else that a post or an attachment was sent, else nothing.
  LastMessagePreview get preview {
    final text = lastMessage?.trim() ?? '';
    if (text.isNotEmpty) return LastMessageText(text);
    if (lastMessageHasPost) return const LastMessagePost();
    if (lastMessageHasAttachments) {
      // An event chat has nothing but voice messages to attach.
      return lastMessageIsVoice || bookingId != null
          ? const LastMessageVoice()
          : const LastMessageAttachment();
    }
    return const LastMessageNone();
  }
}

/// Why nobody can send in a paid chat right now.
enum VoiceBlock { empty, payerStopped, waitingForPayer }

/// Who pays for a private chat between citizens, and whether you can send.
class VoiceState {
  const VoiceState({
    required this.payerIsMe,
    this.remaining,
    this.stopped = false,
    this.canSend = true,
    this.canTakeOver = false,
    this.block,
  });

  /// Null for a chat that isn't paid for.
  static VoiceState? fromJson(Map<String, dynamic>? json) {
    if (json == null || json['charged'] != true) return null;
    return VoiceState(
      payerIsMe: json['payerIsMe'] == true,
      remaining: (json['remaining'] as num?)?.toInt(),
      stopped: json['stopped'] == true,
      canSend: json['canSend'] == true,
      canTakeOver: json['canTakeOver'] == true,
      block: switch (json['reason']) {
        'VOICE_EMPTY' => VoiceBlock.empty,
        'VOICE_PAYER_STOPPED' => VoiceBlock.payerStopped,
        'VOICE_WAIT_FOR_PAYER' => VoiceBlock.waitingForPayer,
        _ => null,
      },
    );
  }

  final bool payerIsMe;

  /// Messages left, told to the person paying only.
  final int? remaining;
  final bool stopped;
  final bool canSend;
  final bool canTakeOver;
  final VoiceBlock? block;
}

/// What a conversation's last message was, for the inbox line.
sealed class LastMessagePreview {
  const LastMessagePreview();
}

class LastMessageText extends LastMessagePreview {
  const LastMessageText(this.text);

  final String text;
}

/// A post sent without a caption.
class LastMessagePost extends LastMessagePreview {
  const LastMessagePost();
}

/// Files sent without a caption.
class LastMessageAttachment extends LastMessagePreview {
  const LastMessageAttachment();
}

/// A voice message, in a chat that takes nothing else.
class LastMessageVoice extends LastMessagePreview {
  const LastMessageVoice();
}

/// No message yet, or one with nothing to show.
class LastMessageNone extends LastMessagePreview {
  const LastMessageNone();
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value == null) return null;
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const FormatException('Invalid conversation response');
}
