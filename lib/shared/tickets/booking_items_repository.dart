import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// Gear or a service the citizen can add to a booking they have not paid.
class AddableItem {
  const AddableItem({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    this.ownerName,
  });

  factory AddableItem.fromJson(Map<String, dynamic> json) => AddableItem(
        id: '${json['id']}',
        name: '${json['name'] ?? ''}',
        price: num.tryParse('${json['price']}') ?? 0,
        currency: '${json['currency'] ?? 'PHP'}',
        ownerName: (json['owner'] as Map?)?['name'] as String?,
      );

  final String id;
  final String name;
  final num price;
  final String currency;
  final String? ownerName;
}

/// Adding gear and services to an unpaid booking (the web's "Add from
/// marketplace"). Each one waits for its Supplier to confirm before the
/// booking can be paid.
class BookingItemsRepository {
  BookingItemsRepository(this._api);

  final ApiService _api;

  /// What can be added: `asset` (gear) or `service`.
  Future<List<AddableItem>> browse(String kind) async {
    final body = await _api.get(
      kind == 'asset' ? ApiEndpoints.assetsBrowse : ApiEndpoints.servicesBrowse,
    );
    final data = body is Map ? body['data'] : body;
    return [
      for (final row in data is List ? data : const [])
        if (row is Map<String, dynamic>) AddableItem.fromJson(row),
    ];
  }

  /// Adds [itemId] to [bookingId]. Sent once however often it is retried.
  Future<void> add(String bookingId, String kind, String itemId) =>
      _api.postOnce(ApiEndpoints.bookingItems(bookingId), _key(), {
        'kind': kind,
        'itemId': itemId,
      });

  static final _random = Random.secure();
  static String _key() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
}

final bookingItemsRepositoryProvider = Provider<BookingItemsRepository>(
  (ref) => BookingItemsRepository(ref.watch(apiServiceProvider)),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final addableItemsProvider =
    FutureProvider.autoDispose.family<List<AddableItem>, String>(
  (ref, kind) => ref.watch(bookingItemsRepositoryProvider).browse(kind),
);
