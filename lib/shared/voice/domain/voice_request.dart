import 'package:equatable/equatable.dart';

/// Where a private voice request stands.
enum VoiceRequestStatus { pending, accepted, declined, expired, cancelled }

/// How long a request waits for an answer before the Tokens go back.
const voiceRequestTtl = Duration(hours: 48);

/// Requests one Citizen may send in a day. The server enforces it too.
const voiceRequestsPerDay = 10;

/// A private voice request from one Citizen to another, with its Token hold.
///
/// The hold moves only forward: held when sent, then charged (accepted) or
/// released (declined, cancelled, or no answer in 48 h). Every transition
/// returns a new value and throws on a move the state does not allow.
class VoiceRequest extends Equatable {
  const VoiceRequest({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.sentAt,
    required this.heldTokens,
    this.status = VoiceRequestStatus.pending,
    this.answeredAt,
    this.chargedTokens = 0,
  });

  final String id;
  final String fromId;
  final String toId;
  final DateTime sentAt;

  /// Tokens set aside for this request, until it is answered.
  final int heldTokens;
  final VoiceRequestStatus status;
  final DateTime? answeredAt;

  final int chargedTokens;

  DateTime get expiresAt => sentAt.add(voiceRequestTtl);

  bool isOverdue(DateTime now) =>
      status == VoiceRequestStatus.pending && !now.isBefore(expiresAt);

  /// Tokens still on hold.
  int get onHold => status == VoiceRequestStatus.pending ? heldTokens : 0;

  /// Tokens that went back to the sender.
  int get refunded => status == VoiceRequestStatus.accepted ||
          status == VoiceRequestStatus.pending
      ? 0
      : heldTokens;

  /// Pending requests that passed 48 h become expired (Tokens released).
  VoiceRequest settle(DateTime now) =>
      isOverdue(now) ? _end(VoiceRequestStatus.expired, now) : this;

  VoiceRequest accept(DateTime now) {
    _mustBePending(now);
    return VoiceRequest(
      id: id,
      fromId: fromId,
      toId: toId,
      sentAt: sentAt,
      heldTokens: heldTokens,
      status: VoiceRequestStatus.accepted,
      answeredAt: now,
      chargedTokens: heldTokens,
    );
  }

  VoiceRequest decline(DateTime now) {
    _mustBePending(now);
    return _end(VoiceRequestStatus.declined, now);
  }

  VoiceRequest cancel(DateTime now) {
    _mustBePending(now);
    return _end(VoiceRequestStatus.cancelled, now);
  }

  void _mustBePending(DateTime now) {
    if (status != VoiceRequestStatus.pending) {
      throw StateError('Request already $status');
    }
    if (isOverdue(now)) {
      throw StateError('Request expired');
    }
  }

  VoiceRequest _end(VoiceRequestStatus next, DateTime now) => VoiceRequest(
        id: id,
        fromId: fromId,
        toId: toId,
        sentAt: sentAt,
        heldTokens: heldTokens,
        status: next,
        answeredAt: now,
      );

  @override
  List<Object?> get props => [
        id,
        fromId,
        toId,
        sentAt,
        heldTokens,
        status,
        answeredAt,
        chargedTokens,
      ];
}

/// Whether a sender may send another request today.
bool underDailyLimit(Iterable<DateTime> sentAt, DateTime now) =>
    sentAt.where((t) => now.difference(t) < const Duration(days: 1)).length <
    voiceRequestsPerDay;

/// Tokens still missing for [price], zero when the balance covers it.
int tokensShort({required int balance, required int price}) =>
    price > balance ? price - balance : 0;
