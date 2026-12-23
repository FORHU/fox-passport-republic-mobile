import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';

/// Who may send someone a private voice request.
enum VoiceRequestAudience {
  everyone('everyone'),
  following('following'),
  nobody('nobody');

  const VoiceRequestAudience(this.apiName);

  final String apiName;

  static VoiceRequestAudience parse(Object? v) => values.firstWhere(
        (a) => a.apiName == v,
        orElse: () => VoiceRequestAudience.everyone,
      );
}

/// An event two people are both going to.
class SharedEvent extends Equatable {
  const SharedEvent({required this.title, required this.when});

  static SharedEvent? tryParse(Object? json) {
    if (json is! Map || json['title'] is! String) return null;
    return SharedEvent(
      title: json['title'] as String,
      when: '${json['when'] ?? ''}',
    );
  }

  final String title;

  /// As the server words it, such as "Tonight 6 PM · Capitol Commons".
  final String when;

  @override
  List<Object?> get props => [title, when];
}

/// What the Voice card shows about a person (`GET /users/:id/voice-card`).
class VoiceCard extends Equatable {
  const VoiceCard({
    required this.userId,
    required this.name,
    required this.price,
    this.imageUrl,
    this.verified = false,
    this.roles = const [],
    this.isFoxer = false,
    this.intro,
    this.sharedEvent,
    this.friendsInCommon = const [],
    this.acceptsFrom = VoiceRequestAudience.everyone,
    this.canRequest = false,
    this.following = false,
    this.conversationId,
  });

  factory VoiceCard.fromJson(Map<String, dynamic> json, {int price = 50}) {
    final id = '${json['id'] ?? ''}';
    return VoiceCard(
      userId: id,
      name: '${json['name'] ?? ''}',
      imageUrl: json['imageUrl'] as String?,
      verified: json['verified'] == true,
      roles: [
        for (final r in json['roles'] as List? ?? const [])
          if (r is String) r,
      ],
      isFoxer: json['isFoxer'] == true,
      intro: voiceNoteFromJson(json['intro'], id: 'intro-$id'),
      sharedEvent: SharedEvent.tryParse(json['sharedEvent']),
      friendsInCommon: [
        for (final f in json['friendsInCommon'] as List? ?? const [])
          if (f is String) f,
      ],
      acceptsFrom: VoiceRequestAudience.parse(json['acceptsFrom']),
      canRequest: json['canRequest'] == true,
      price: (json['price'] as num?)?.toInt() ?? price,
      following: json['following'] == true,
      conversationId: json['conversationId'] as String?,
    );
  }

  final String userId;
  final String name;
  final String? imageUrl;

  /// An adult whose age the app checked (18+ verified).
  final bool verified;

  /// Role labels to show, such as "Citizen".
  final List<String> roles;
  final bool isFoxer;
  final VoiceNote? intro;
  final SharedEvent? sharedEvent;
  final List<String> friendsInCommon;
  final VoiceRequestAudience acceptsFrom;

  /// The server's answer to "may I send this person a request now".
  final bool canRequest;
  final int price;
  final bool following;

  /// The chat the two already have, when there is one.
  final String? conversationId;

  @override
  List<Object?> get props => [
        userId,
        name,
        imageUrl,
        verified,
        roles,
        isFoxer,
        intro,
        sharedEvent,
        friendsInCommon,
        acceptsFrom,
        canRequest,
        price,
        following,
        conversationId,
      ];
}

/// A request someone sent me, as the recipient screen shows it.
class IncomingVoiceRequest extends Equatable {
  const IncomingVoiceRequest({
    required this.request,
    required this.from,
    required this.hello,
    this.foundIn,
    this.stamps = 0,
  });

  factory IncomingVoiceRequest.fromJson(Map<String, dynamic> json) {
    final from = json['from'];
    final card = VoiceCard.fromJson(
      from is Map ? from.cast<String, dynamic>() : const {},
    );
    return IncomingVoiceRequest(
      request: voiceRequestFromJson(json),
      from: card,
      hello: voiceNoteFromJson(json['hello'], id: 'hello-${json['id']}') ??
          const VoiceNote(
            id: '',
            url: '',
            duration: Duration.zero,
            waveform: [],
          ),
      foundIn: json['foundIn'] as String?,
      stamps: (json['stamps'] as num?)?.toInt() ?? 0,
    );
  }

  final VoiceRequest request;
  final VoiceCard from;
  final VoiceNote hello;

  /// The event whose comments they found me in.
  final String? foundIn;
  final int stamps;

  @override
  List<Object?> get props => [request, from, hello, foundIn, stamps];
}

/// A request I sent, as the sender's list shows it: who it went to, and when
/// it closes.
class OutgoingVoiceRequest extends Equatable {
  const OutgoingVoiceRequest({
    required this.request,
    required this.to,
    required this.expiresAt,
  });

  factory OutgoingVoiceRequest.fromJson(Map<String, dynamic> json) {
    final to = json['to'];
    final sentAt = voiceRequestFromJson(json).sentAt;
    return OutgoingVoiceRequest(
      request: voiceRequestFromJson(json),
      to: VoiceCard.fromJson(
        to is Map ? to.cast<String, dynamic>() : const {},
      ),
      expiresAt: DateTime.tryParse('${json['expiresAt']}') ??
          sentAt.add(voiceRequestTtl),
    );
  }

  final VoiceRequest request;
  final VoiceCard to;
  final DateTime expiresAt;

  /// Still waiting for an answer.
  bool isWaiting(DateTime now) =>
      request.status == VoiceRequestStatus.pending && now.isBefore(expiresAt);

  /// Whether the Messages list shows it: waiting, or declined or unanswered
  /// within the last 48 h. An accepted request is a chat now.
  bool shownInInbox(DateTime now) {
    if (isWaiting(now)) return true;
    final closedAt = switch (request.status) {
      VoiceRequestStatus.pending => expiresAt,
      VoiceRequestStatus.declined ||
      VoiceRequestStatus.expired =>
        request.answeredAt ?? expiresAt,
      VoiceRequestStatus.accepted || VoiceRequestStatus.cancelled => null,
    };
    return closedAt != null && now.difference(closedAt) < voiceRequestTtl;
  }

  @override
  List<Object?> get props => [request, to, expiresAt];
}

/// A request as the API sends it.
VoiceRequest voiceRequestFromJson(Map<String, dynamic> json) {
  DateTime? at(Object? v) => v is String ? DateTime.tryParse(v) : null;
  return VoiceRequest(
    id: '${json['id']}',
    fromId: '${json['fromId'] ?? ''}',
    toId: '${json['toId'] ?? ''}',
    sentAt: at(json['sentAt']) ?? DateTime.now(),
    heldTokens: (json['heldTokens'] as num?)?.toInt() ?? 0,
    status: VoiceRequestStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => VoiceRequestStatus.pending,
    ),
    answeredAt: at(json['answeredAt']),
    chargedTokens: (json['chargedTokens'] as num?)?.toInt() ?? 0,
  );
}
