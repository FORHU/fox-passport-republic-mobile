import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/domain/voice_request_repository.dart';
import 'package:fpdart/fpdart.dart';

final voiceRequestRepositoryProvider = Provider<VoiceRequestRepository>(
  (ref) => ApiVoiceRequestRepository(
    ref.watch(apiServiceProvider),
    meId: () => ref.read(currentUserIdProvider) ?? '',
  ),
);

/// Requests sent to me, for the Messages Requests list.
final FutureProvider<List<IncomingVoiceRequest>> incomingVoiceRequestsProvider =
    FutureProvider.autoDispose<List<IncomingVoiceRequest>>((ref) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(voiceRequestRepositoryProvider).incoming().then(
        (r) => r.getOrElse((_) => const []),
      );
});

/// [VoiceRequestRepository] over `/api/v1`, with the paths in the PR's
/// contract.
class ApiVoiceRequestRepository implements VoiceRequestRepository {
  ApiVoiceRequestRepository(this._api, {required this.meId});

  final ApiService _api;
  final String Function() meId;

  Future<Either<Failure, T>> _run<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  static Map<String, dynamic> _map(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('Invalid voice response');
    return data.cast<String, dynamic>();
  }

  static List<Map<String, dynamic>> _list(Object? body) {
    final data = body is Map ? body['data'] : null;
    return [
      for (final d in data as List? ?? const [])
        if (d is Map) d.cast<String, dynamic>(),
    ];
  }

  static FormData _form(
    VoiceRecording r, [
    Map<String, Object?> more = const {},
  ]) =>
      FormData.fromMap({
        'file': MultipartFile.fromBytes(r.clip.bytes, filename: r.clip.name),
        'durationMs': r.duration.inMilliseconds,
        'waveform': jsonEncode(r.waveform),
        for (final e in more.entries)
          if (e.value != null) e.key: e.value,
      });

  @override
  Future<Either<Failure, VoiceCard>> card(String userId) => _run(
        () async => VoiceCard.fromJson(
          _map(await _api.get(ApiEndpoints.userVoiceCard(userId))),
        ),
      );

  @override
  Future<Either<Failure, List<DateTime>>> sentToday() => _run(() async {
        final body =
            await _api.get('${ApiEndpoints.voiceRequests}?box=out&within=24h');
        return [
          for (final r in _list(body))
            if (DateTime.tryParse('${r['sentAt']}') case final t?) t,
        ];
      });

  @override
  Future<Either<Failure, VoiceRequest>> send({
    required String toId,
    required VoiceRecording hello,
    String? contextPostId,
  }) =>
      _run(() async {
        final body = await _api.upload(
          ApiEndpoints.voiceRequests,
          _form(hello, {'toId': toId, 'contextPostId': contextPostId}),
          timeout: const Duration(minutes: 1),
        );
        return voiceRequestFromJson(_map(body));
      });

  @override
  Future<Either<Failure, List<IncomingVoiceRequest>>> incoming() => _run(
        () async => [
          for (final r in _list(
            await _api.get('${ApiEndpoints.voiceRequests}?box=in'),
          ))
            IncomingVoiceRequest.fromJson(r),
        ],
      );

  @override
  Future<Either<Failure, IncomingVoiceRequest>> incomingOne(String id) => _run(
        () async => IncomingVoiceRequest.fromJson(
          _map(await _api.get(ApiEndpoints.voiceRequest(id))),
        ),
      );

  @override
  Future<Either<Failure, String>> accept(String id) => _run(() async {
        final data = _map(await _api.post(ApiEndpoints.voiceRequestAccept(id)));
        return '${data['conversationId']}';
      });

  @override
  Future<Either<Failure, Unit>> decline(String id) => _run(() async {
        await _api.post(ApiEndpoints.voiceRequestDecline(id));
        return unit;
      });

  @override
  Future<Either<Failure, PrivateVoiceChat>> chat(String conversationId) =>
      _run(() async {
        final data =
            _map(await _api.get(ApiEndpoints.privateVoice(conversationId)));
        final me = meId();
        final other = data['other'];
        return PrivateVoiceChat(
          conversationId: conversationId,
          other: VoiceCard.fromJson(
            other is Map ? other.cast<String, dynamic>() : const {},
          ),
          request: voiceRequestFromJson(
            (data['request'] as Map).cast<String, dynamic>(),
          ),
          notes: [
            for (final n in data['notes'] as List? ?? const [])
              if (n is Map) VoiceChatNote.fromJson(n.cast(), me),
          ],
        );
      });

  @override
  Future<Either<Failure, Unit>> sendNote(
    String conversationId,
    VoiceRecording note,
  ) =>
      _run(() async {
        await _api.upload(
          ApiEndpoints.conversationVoice(conversationId),
          _form(note),
          timeout: const Duration(minutes: 1),
        );
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> heard(String conversationId, String noteId) =>
      _run(() async {
        await _api.post(ApiEndpoints.privateVoiceHeard(conversationId, noteId));
        return unit;
      });

  @override
  Future<Either<Failure, VoiceRequest>> extend(String conversationId) => _run(
        () async => voiceRequestFromJson(
          _map(
            await _api.post(ApiEndpoints.privateVoiceExtend(conversationId)),
          ),
        ),
      );

  @override
  Future<Either<Failure, VoiceRequestAudience>> audience() => _run(
        () async => VoiceRequestAudience.parse(
          _map(
            await _api.get(ApiEndpoints.voiceRequestSettings),
          )['acceptsFrom'],
        ),
      );

  @override
  Future<Either<Failure, Unit>> setAudience(VoiceRequestAudience audience) =>
      _run(() async {
        await _api.put(
          ApiEndpoints.voiceRequestSettings,
          {'acceptsFrom': audience.apiName},
        );
        return unit;
      });
}
