import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// The link the signed-in citizen's personal QR holds (api#605), the code the
/// door scans to check them in at any event. Null when signed out or when it
/// cannot be had.
///
/// Lives here so a booking's ticket can show it without going through My QR.
/// Fetched again each time it is shown, so a code replaced on My QR is never
/// shown stale.
final FutureProvider<String?> myPersonalQrProvider =
    FutureProvider.autoDispose<String?>((ref) async {
  final signedIn = ref.watch(
    authControllerProvider.select((s) => s.isAuthenticated),
  );
  if (!signedIn) return null;
  try {
    final body = await ref.watch(apiServiceProvider).get(
          ApiEndpoints.personalCodeMe,
        );
    final data = body is Map ? body['data'] : null;
    final url = data is Map ? data['url'] : null;
    return url is String && url.isNotEmpty ? url : null;
  } on Object {
    return null;
  }
});
