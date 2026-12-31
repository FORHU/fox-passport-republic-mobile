import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/features/messages/data/request_key.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/domain/entities/event_foxer.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';

final messagesRepositoryProvider = Provider<MessagesRepository>(
  (ref) => MessagesRepository(ref.watch(apiServiceProvider)),
);

// Both lists belong to one account: they watch the user id, so signing in as
// someone else loads that person's conversations, not the previous ones.
final FutureProvider<List<Conversation>> conversationsProvider =
    FutureProvider.autoDispose<List<Conversation>>((
  ref,
) {
  ref.watch(currentUserIdProvider);
  return ref.watch(messagesRepositoryProvider).getConversations();
});

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final chatMessagesProvider =
    FutureProvider.autoDispose.family<List<ChatMessage>, String>((
  ref,
  conversationId,
) {
  ref.watch(currentUserIdProvider);
  return ref.watch(messagesRepositoryProvider).getMessages(conversationId);
});

/// The chat's pinned message, read on its own so the banner shows it even when
/// it is older than the messages loaded on screen.
///
/// Not retried: when this fails the banner falls back to the loaded messages.
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final pinnedMessageProvider =
    FutureProvider.autoDispose.family<ChatMessage?, String>(
  (ref, conversationId) {
    ref.watch(currentUserIdProvider);
    return ref
        .watch(messagesRepositoryProvider)
        .getPinnedMessage(conversationId);
  },
  retry: (_, __) => null,
);

/// The event's Foxers-only side chats that I'm in.
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final foxerChatsProvider =
    FutureProvider.autoDispose.family<List<Conversation>, String>(
  (ref, eventId) {
    ref.watch(currentUserIdProvider);
    return ref.watch(messagesRepositoryProvider).getFoxerChats(eventId);
  },
);

/// Who can be in the event's side chats: its Foxers.
// ignore: specify_nonobvious_property_types
final eventFoxersProvider =
    FutureProvider.autoDispose.family<List<EventFoxer>, String>(
  (ref, eventId) {
    ref.watch(currentUserIdProvider);
    return ref.watch(messagesRepositoryProvider).getEventFoxers(eventId);
  },
);

enum VoicePayerAction { stop, resume, take }

class MessagesRepository {
  const MessagesRepository(this._api);

  final ApiService _api;

  Future<List<Conversation>> getConversations() async {
    final payload = await _api.get(ApiEndpoints.conversations);
    return _dataList(payload)
        .map(Conversation.fromJson)
        .toList(growable: false);
  }

  Future<List<ChatMessage>> getMessages(String conversationId) async {
    final payload = await _api.get(
      ApiEndpoints.conversationMessages(conversationId),
    );
    return _dataList(payload).map(ChatMessage.fromJson).toList(growable: false);
  }

  Future<void> sendMessage(
    String conversationId,
    String content, {
    String? replyToId,
    List<String> attachmentUrls = const [],
    String? sharedPostId,
  }) async {
    await _api.post(ApiEndpoints.conversationMessages(conversationId), {
      'content': content,
      if (replyToId != null) 'replyToId': replyToId,
      if (attachmentUrls.isNotEmpty) 'attachmentUrls': attachmentUrls,
      if (sharedPostId != null) 'sharedPostId': sharedPostId,
    });
  }

  /// Records into a voice-only chat (api#645); the server makes the message.
  ///
  /// [waveform] is the bars the recorder drew, kept so the note is drawn
  /// before it is played.
  Future<void> sendVoice(
    String conversationId,
    VoiceClip clip, {
    List<double> waveform = const [],
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(clip.bytes, filename: clip.name),
      if (waveform.isNotEmpty) 'waveform': jsonEncode(waveform),
    });
    // A recording sent again after a timeout is not charged again.
    await _api.postOnce(
      ApiEndpoints.conversationVoice(conversationId),
      newRequestKey(),
      form,
    );
  }

  /// Stop paying for a chat, resume, or take over (api#658).
  Future<void> setVoicePayer(
    String conversationId,
    VoicePayerAction action,
  ) async {
    await _api.post(
      ApiEndpoints.conversationVoicePayer(conversationId),
      {'action': action.name},
    );
  }

  /// Uploads a photo and returns its public URL, to send as an attachment.
  Future<String> uploadPhoto(PickedPhoto photo) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(photo.bytes, filename: photo.name),
    });
    final body = await _api.post(ApiEndpoints.uploadFile, form);
    final file = body is Map ? body['file'] : null;
    final url = (file is Map ? file['url'] : null) ??
        (body is Map ? body['url'] : null);
    if (url is! String) throw const FormatException('No url in the upload');
    return url;
  }

  /// Opens (or finds) the one-to-one chat with a user and returns its id.
  Future<String> startWithUser(String userId) async {
    final body = await _api.post(ApiEndpoints.conversations, {
      'otherUserId': userId,
    });
    return _conversationId(body);
  }

  /// Opens (or finds) the owner-inbox chat for a venue and returns its id.
  Future<String> startVenueInbox(String venueId) async {
    final body = await _api.post(ApiEndpoints.conversationsInbox, {
      'venueId': venueId,
    });
    return _conversationId(body);
  }

  /// Opens (or finds) the caller's text thread with an event's Foxers, its
  /// inbox, and returns its id.
  Future<String> startEventInbox(String eventId) async {
    final body = await _api.post(ApiEndpoints.conversationsInbox, {
      'eventId': eventId,
    });
    return _conversationId(body);
  }

  /// [emoji] null removes the user's reaction.
  Future<void> react(
    String conversationId,
    String messageId,
    String? emoji,
  ) async {
    await _api.post(
      ApiEndpoints.conversationReaction(conversationId, messageId),
      {'emoji': emoji},
    );
  }

  Future<void> editMessage(
    String conversationId,
    String messageId,
    String content,
  ) async {
    await _api.patch(
      ApiEndpoints.conversationMessage(conversationId, messageId),
      {'content': content},
    );
  }

  Future<void> deleteMessage(String conversationId, String messageId) async {
    await _api.delete(
      ApiEndpoints.conversationMessage(conversationId, messageId),
    );
  }

  Future<void> setMuted(String conversationId, {required bool muted}) async {
    await _api.patch(
      ApiEndpoints.conversationMute(conversationId),
      {'muted': muted},
    );
  }

  Future<void> setPinned(
    String conversationId, {
    required bool pinned,
  }) async {
    await _api.patch(
      ApiEndpoints.conversationPin(conversationId),
      {'pinned': pinned},
    );
  }

  /// The chat's pinned message, or null when none is pinned.
  Future<ChatMessage?> getPinnedMessage(String conversationId) async {
    final payload = await _api.get(
      ApiEndpoints.conversationPinnedMessage(conversationId),
    );
    if (payload is! Map) {
      throw const FormatException('Invalid pinned message response');
    }
    final data = payload['data'];
    if (data == null) return null;
    if (data is! Map) {
      throw const FormatException('Invalid pinned message response');
    }
    return ChatMessage.fromJson(Map<String, dynamic>.from(data));
  }

  /// Pins or unpins a message; in an event chat only its Foxers (api#888).
  Future<void> setMessagePinned(
    String conversationId,
    String messageId, {
    required bool pinned,
  }) async {
    await _api.patch(
      ApiEndpoints.conversationMessagePin(conversationId, messageId),
      {'pinned': pinned},
    );
  }

  /// Lets only an event chat's Foxers send, or everyone again (api#888).
  /// Takes me out of a group chat (`DELETE /conversations/:id/participants/me`).
  Future<void> leaveGroup(String conversationId) async {
    await _api
        .delete(ApiEndpoints.conversationParticipant(conversationId, 'me'));
  }

  Future<void> setAdminsOnly(String conversationId, {required bool on}) async {
    await _api.patch(
      ApiEndpoints.conversationAdminsOnly(conversationId),
      {'on': on},
    );
  }

  /// An event chat's Foxer takes a citizen out of it (api#888).
  Future<List<Conversation>> getFoxerChats(String eventId) async {
    final payload = await _api.get(ApiEndpoints.eventFoxerChats(eventId));
    return _dataList(payload)
        .map(Conversation.fromJson)
        .toList(growable: false);
  }

  Future<List<EventFoxer>> getEventFoxers(String eventId) async {
    final payload = await _api.get(ApiEndpoints.eventFoxers(eventId));
    return EventFoxer.listFrom(_dataList(payload));
  }

  /// Starts a Foxers-only side chat of the event and returns its id.
  Future<String> createFoxerChat(
    String eventId, {
    required String name,
    required List<String> memberIds,
  }) async {
    final body = await _api.post(ApiEndpoints.eventFoxerChats(eventId), {
      'name': name,
      'memberIds': memberIds,
    });
    return _conversationId(body);
  }

  Future<void> addMembers(String conversationId, List<String> userIds) async {
    await _api.post(ApiEndpoints.conversationParticipants(conversationId), {
      'userIds': userIds,
    });
  }

  Future<void> removeMember(String conversationId, String userId) async {
    await _api.delete(
      ApiEndpoints.conversationParticipant(conversationId, userId),
    );
  }

  static String _conversationId(Object? body) {
    final data = body is Map ? body['data'] : null;
    final id = data is Map ? data['id'] : null;
    if (id is! String) throw const FormatException('No conversation id');
    return id;
  }

  Future<void> markRead(String conversationId) async {
    await _api.patch(ApiEndpoints.conversationRead(conversationId));
  }

  Future<void> acceptRequest(String conversationId) async {
    await _api.post(ApiEndpoints.conversationAccept(conversationId));
  }

  Future<void> declineRequest(String conversationId) async {
    await _api.post(ApiEndpoints.conversationDecline(conversationId));
  }

  static List<Map<String, dynamic>> _dataList(Object? payload) {
    if (payload is! Map) {
      throw const FormatException('Invalid messages response');
    }
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('Invalid messages response');
    }
    return data.map((item) {
      if (item is Map<String, dynamic>) return item;
      if (item is Map) return Map<String, dynamic>.from(item);
      throw const FormatException('Invalid messages response');
    }).toList(growable: false);
  }
}
