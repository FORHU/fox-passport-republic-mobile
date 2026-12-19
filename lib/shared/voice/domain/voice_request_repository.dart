import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:fpdart/fpdart.dart';

/// Private voice between Citizens: the Voice card and requests with their Token
/// hold. An accepted request opens an ordinary voice chat.
abstract interface class VoiceRequestRepository {
  Future<Either<Failure, VoiceCard>> card(String userId);

  /// When I sent requests in the last day, for the client-side limit.
  Future<Either<Failure, List<DateTime>>> sentToday();

  /// Sends a request with a hello (up to 30 s) and holds the Tokens.
  Future<Either<Failure, VoiceRequest>> send({
    required String toId,
    required VoiceRecording hello,
    String? contextPostId,
  });

  Future<Either<Failure, List<IncomingVoiceRequest>>> incoming();

  /// The requests I sent, newest first, for the Messages list.
  Future<Either<Failure, List<OutgoingVoiceRequest>>> outgoing();

  Future<Either<Failure, IncomingVoiceRequest>> incomingOne(String id);

  /// Accepts and returns the private chat's conversation id.
  Future<Either<Failure, String>> accept(String id);

  Future<Either<Failure, Unit>> decline(String id);

  Future<Either<Failure, VoiceRequestAudience>> audience();

  Future<Either<Failure, Unit>> setAudience(VoiceRequestAudience audience);
}
