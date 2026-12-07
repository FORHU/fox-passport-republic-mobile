import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/domain/package_invite.dart';

/// Package invites this person received as a Provider, and their answers
/// (api#447).
class PackageInvitesRepository {
  PackageInvitesRepository(this._api);

  final ApiService _api;

  Future<List<PackageInvite>> list() async {
    final body = await _api.get(ApiEndpoints.packageInvitesIncoming);
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      throw const FormatException('Invites response is missing data');
    }
    return [
      for (final row in data)
        if (PackageInvite.tryParse(row) case final invite?) invite,
    ];
  }

  /// The whole package behind [invite] (api#600): what the event is, for
  /// how many, and who else is in it. The only price is this Supplier's.
  Future<PackageInvitePreview> preview(PackageInvite invite) async {
    final body = await _api.get(
      ApiEndpoints.packageInvitePreview(invite.id),
      query: {'type': invite.type},
    );
    final data = body is Map ? body['data'] : null;
    final preview = PackageInvitePreview.tryParse(data);
    if (preview == null) {
      throw const FormatException('Preview response is missing data');
    }
    return preview;
  }

  /// Joins the package, or declines it with [reason] (and [note], which the
  /// API requires for "Other").
  Future<void> respond(
    PackageInvite invite, {
    required bool accept,
    InviteDeclineReason? reason,
    String? note,
  }) async {
    await _api.patch(ApiEndpoints.packageInviteRespond(invite.id), {
      'type': invite.type,
      'status': accept ? 'accepted' : 'declined',
      if (!accept && reason != null) 'reason': reason.api,
      if (!accept && note != null && note.trim().isNotEmpty)
        'note': note.trim(),
    });
  }

  /// Leaves a package this person joined, with [reason] (and [note],
  /// required for Other). If the package is live and the item was required,
  /// it goes back to being built (api#461).
  Future<void> leave(
    PackageInvite invite, {
    required InviteDeclineReason reason,
    String? note,
  }) async {
    await _api.post(ApiEndpoints.packageInviteLeave(invite.id), {
      'type': invite.type,
      'reason': reason.api,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }
}

final Provider<PackageInvitesRepository> packageInvitesRepositoryProvider =
    Provider<PackageInvitesRepository>(
  (ref) => PackageInvitesRepository(ref.watch(apiServiceProvider)),
);

/// Every invite this person received, newest answers included.
final FutureProvider<List<PackageInvite>> packageInvitesProvider =
    FutureProvider.autoDispose<List<PackageInvite>>(
  (ref) => ref.watch(packageInvitesRepositoryProvider).list(),
);

/// The plan behind one invite, loaded when its page opens (api#600).
// ignore: specify_nonobvious_property_types
final packageInvitePreviewProvider =
    FutureProvider.autoDispose.family<PackageInvitePreview, PackageInvite>(
  (ref, invite) => ref.watch(packageInvitesRepositoryProvider).preview(invite),
);
