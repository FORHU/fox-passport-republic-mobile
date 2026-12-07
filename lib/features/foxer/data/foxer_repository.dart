import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/foxers/foxer_profile.dart';
import 'package:flutter_template/shared/foxers/foxer_reputation.dart';

/// Reads a Foxer's profile and reputation. Match requests are sent through
/// `MatchRequestsRepository` (mobile#534).
class FoxerRepository {
  FoxerRepository(this._api);

  final ApiService _api;

  Future<FoxerProfile> load(CatalogItem item) async {
    if (item.isSample) return FoxerProfile.sample(item);
    final body = await _api.get(ApiEndpoints.foxerById(item.id));
    final data = body is Map ? (body['data'] ?? body) : null;
    if (data is! Map) throw const FormatException('No Foxer in the response');
    return FoxerProfile.fromJson(data.cast<String, dynamic>());
  }

  /// How a Foxer is doing: bookings, replies, cancellations and labels.
  Future<FoxerReputation> reputation(String userId) async {
    final body = await _api.get(ApiEndpoints.foxerScoreFor(userId));
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('No reputation in the response');
    }
    return FoxerReputation.fromJson(data.cast<String, dynamic>());
  }
}

final foxerRepositoryProvider = Provider<FoxerRepository>(
  (ref) => FoxerRepository(ref.watch(apiServiceProvider)),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final foxerReputationProvider =
    FutureProvider.autoDispose.family<FoxerReputation, String>(
  (ref, userId) => ref.watch(foxerRepositoryProvider).reputation(userId),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final foxerProfileProvider =
    FutureProvider.autoDispose.family<FoxerProfile, CatalogItem>(
  (ref, item) => ref.watch(foxerRepositoryProvider).load(item),
);
