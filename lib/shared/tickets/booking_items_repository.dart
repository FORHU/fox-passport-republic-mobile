import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// A Provider's listing the citizen can add to a booking they have not paid.
class AddableItem {
  const AddableItem({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    this.kind = 'service',
    this.ownerName,
  });

  factory AddableItem.fromJson(
    Map<String, dynamic> json, {
    String kind = 'service',
  }) =>
      AddableItem(
        id: '${json['id']}',
        kind: kind,
        name: '${json['name'] ?? ''}',
        price: num.tryParse('${json['price']}') ?? 0,
        currency: '${json['currency'] ?? 'PHP'}',
        ownerName: (json['owner'] as Map?)?['name'] as String?,
      );

  final String id;

  /// `asset` (gear) or `service`: which list the API keeps it in.
  final String kind;
  final String name;
  final num price;
  final String currency;
  final String? ownerName;
}

/// Adding Provider listings to an unpaid booking (the web's "Add from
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
        if (row is Map<String, dynamic>) AddableItem.fromJson(row, kind: kind),
    ];
  }

  /// Every Provider listing: services and gear, taken in turn. One list
  /// failing still shows the other.
  Future<List<AddableItem>> browseAll() async {
    final lists = await Future.wait([
      for (final kind in const ['service', 'asset'])
        browse(kind).then<List<AddableItem>?>(
          (l) => l,
          onError: (Object _) => null,
        ),
    ]);
    final ok = lists.whereType<List<AddableItem>>().toList();
    if (ok.isEmpty) throw StateError('Provider listings could not be read');
    final out = <AddableItem>[];
    final longest = ok.fold<int>(0, (n, l) => l.length > n ? l.length : n);
    for (var i = 0; i < longest; i++) {
      for (final l in ok) {
        if (i < l.length) out.add(l[i]);
      }
    }
    return out;
  }

  /// What each of [items] would add to [bookingId]'s total, every fee
  /// included. One the API doesn't price is left out.
  Future<Map<String, ({num amount, String currency})>> prices(
    String bookingId,
    List<AddableItem> items,
  ) async {
    // The API prices at most this many in one request.
    const most = 100;
    final asks = <Future<dynamic>>[];
    for (final kind in const ['service', 'asset']) {
      final ids = [
        for (final item in items)
          if (item.kind == kind) item.id,
      ];
      for (var i = 0; i < ids.length; i += most) {
        asks.add(
          _api.get(
            ApiEndpoints.bookingItemPrices(bookingId),
            query: {
              'kind': kind,
              'itemIds': ids.skip(i).take(most).join(','),
            },
          ),
        );
      }
    }
    return {
      for (final body in await Future.wait(asks))
        if (body case {'data': {'items': final List<dynamic> rows}})
          for (final row in rows)
            if (row
                case {'itemId': final String id, 'amount': final num amount})
              id: (amount: amount, currency: '${row['currency'] ?? 'PHP'}'),
    };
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

final FutureProvider<List<AddableItem>> addableItemsProvider =
    FutureProvider.autoDispose<List<AddableItem>>(
  (ref) => ref.watch(bookingItemsRepositoryProvider).browseAll(),
);

/// What each listing adds to the booking's total. Read again after each add.
// ignore: specify_nonobvious_property_types -- Riverpod family type is verbose.
final addableItemPricesProvider = FutureProvider.autoDispose
    .family<Map<String, ({num amount, String currency})>, String>(
  (ref, bookingId) async => ref
      .watch(bookingItemsRepositoryProvider)
      .prices(bookingId, await ref.watch(addableItemsProvider.future)),
);
