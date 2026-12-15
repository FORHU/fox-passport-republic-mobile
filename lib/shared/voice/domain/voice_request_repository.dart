import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:fpdart/fpdart.dart';

/// Private voice between Citizens: the Voice card, requests with their Token
/// hold, and the voice-only chat an accepted request opens.
///
/// The API has none of this yet (contracts in the PR); the mock backend
/// answers every call.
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

  Future<Either<Failure, IncomingVoiceRequest>> incomingOne(String id);

  /// Accepts and returns the private chat's conversation id.
  Future<Either<Failure, String>> accept(String id);

  Future<Either<Failure, Unit>> decline(String id);

  Future<Either<Failure, PrivateVoiceChat>> chat(String conversationId);

  Future<Either<Failure, Unit>> sendNote(
    String conversationId,
    VoiceRecording note,
  );

  /// Tells the sender I played their note ("Heard").
  Future<Either<Failure, Unit>> heard(String conversationId, String noteId);

  /// Another 24 h of voice, paid in Tokens.
  Future<Either<Failure, VoiceRequest>> extend(String conversationId);

  Future<Either<Failure, VoiceRequestAudience>> audience();

  Future<Either<Failure, Unit>> setAudience(VoiceRequestAudience audience);
}
