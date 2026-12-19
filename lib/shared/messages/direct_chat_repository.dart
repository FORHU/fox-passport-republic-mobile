import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// Opens a one-to-one chat from a screen outside the Messages feature, which
/// features may not import (tools/check_feature_isolation.sh).
class DirectChatRepository {
  const DirectChatRepository(this._api);

  final ApiService _api;

  /// Opens (or finds) the one-to-one chat with [userId] and returns its id.
  Future<String> startWithUser(String userId) async {
    final body = await _api.post(ApiEndpoints.conversations, {
      'otherUserId': userId,
    });
    final data = body is Map ? body['data'] : null;
    final id = data is Map ? data['id'] : null;
    if (id is! String) throw const FormatException('No conversation id');
    return id;
  }
}

final directChatRepositoryProvider = Provider<DirectChatRepository>(
  (ref) => DirectChatRepository(ref.watch(apiServiceProvider)),
);
