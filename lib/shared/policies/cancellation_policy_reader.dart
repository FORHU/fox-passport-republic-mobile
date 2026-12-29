import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';

/// The terms of the cancellation policy with [id]
/// (`GET /cancellation-policies/:id`), to show before paying (mobile#829).
///
/// Null when [id] is null, or the policy has no rules: then the booking
/// follows no policy, and the API refunds in full before the start
/// (`RefundSvc.computeRefund`). A failed request throws, so a policy that
/// could not be read is never shown as no policy.
Future<CancellationTerms?> readCancellationPolicy(
  ApiService api,
  String? id,
) async {
  if (id == null || id.isEmpty) return null;
  final body = await api.get(ApiEndpoints.cancellationPolicy(id));
  final data = body is Map && body['data'] is Map ? body['data'] : body;
  return CancellationTerms.fromPolicy(data);
}

/// The terms a listing's own row carries: its `cancellationPolicy` when the
/// API included it, else the one its `cancellationPolicyId` names.
Future<CancellationTerms?> readListingCancellation(
  ApiService api,
  Map<dynamic, dynamic> listing,
) async {
  final policy = listing['cancellationPolicy'];
  if (policy is Map && policy['rules'] is List) {
    return CancellationTerms.fromPolicy(policy);
  }
  final id = listing['cancellationPolicyId'];
  return readCancellationPolicy(api, id is String ? id : null);
}
