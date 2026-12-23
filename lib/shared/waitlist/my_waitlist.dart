import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// One event package whose waitlist the person is on (mobile#656). It holds no
/// seat and is not a booking.
class WaitlistMembership extends Equatable {
  const WaitlistMembership({
    required this.id,
    required this.packageId,
    required this.packageName,
    this.joinedAt,
    this.photoUrl,
    this.placeName,
    this.city,
    this.heldUntil,
  });

  /// Null when [json] isn't one.
  static WaitlistMembership? tryParse(Object? json) {
    if (json is! Map) return null;
    String? text(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final id = text(json['id']);
    final template = json['template'];
    if (id == null || template is! Map) return null;
    final packageId = text(template['id']) ?? text(json['templateId']);
    final name = text(template['name']);
    if (packageId == null || name == null) return null;
    final images = template['images'];
    final photo = images is List && images.isNotEmpty ? images.first : null;
    final place = template['place'];
    return WaitlistMembership(
      id: id,
      packageId: packageId,
      packageName: name,
      joinedAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
      photoUrl: photo is Map ? text(photo['url']) : null,
      placeName: place is Map ? text(place['name']) : null,
      city: (place is Map ? text(place['city']) : null) ??
          text(template['targetCity']),
      heldUntil: DateTime.tryParse('${json['offerExpiresAt']}')?.toLocal(),
    );
  }

  final String id;
  final String packageId;
  final String packageName;
  final DateTime? joinedAt;
  final String? photoUrl;
  final String? placeName;
  final String? city;

  /// A spot that opened is held for you until then (api#865).
  final DateTime? heldUntil;

  @override
  List<Object?> get props => [
        id,
        packageId,
        packageName,
        joinedAt,
        photoUrl,
        placeName,
        city,
        heldUntil,
      ];
}

class MyWaitlistRepository {
  MyWaitlistRepository(this._api);

  final ApiService _api;

  Future<List<WaitlistMembership>> mine() async {
    final body = await _api.get(ApiEndpoints.waitlistMine);
    final data = body is Map ? body['data'] : null;
    if (data is! List) throw const FormatException('No waitlist in the answer');
    return data.map(WaitlistMembership.tryParse).nonNulls.toList();
  }

  Future<void> leave(String id) async {
    await _api.delete(ApiEndpoints.waitlistEntry(id));
  }
}

final myWaitlistRepositoryProvider = Provider<MyWaitlistRepository>(
  (ref) => MyWaitlistRepository(ref.watch(apiServiceProvider)),
);

class MyWaitlistController extends AsyncNotifier<List<WaitlistMembership>> {
  @override
  Future<List<WaitlistMembership>> build() async {
    // Another account is on other waitlists.
    final id = ref.watch(authControllerProvider.select((s) => s.user?.id));
    if (id == null) return const [];
    return ref.watch(myWaitlistRepositoryProvider).mine();
  }

  /// Leaves one waitlist. Throws when the server refuses, keeping it listed.
  Future<void> leave(String id) async {
    await ref.read(myWaitlistRepositoryProvider).leave(id);
    if (!ref.mounted) return;
    // Read again rather than edited here: the account may have changed while
    // the request was on its way.
    ref.invalidateSelf();
    try {
      await future;
    } on Object catch (_) {
      // They did leave; the list shows its own error.
    }
  }
}

// The type repeats the two above, so it is left inferred.
// ignore: specify_nonobvious_property_types
final myWaitlistProvider = AsyncNotifierProvider.autoDispose<
    MyWaitlistController, List<WaitlistMembership>>(MyWaitlistController.new);
