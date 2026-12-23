import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// A card Stripe keeps for the signed-in person (api#879). The app only ever
/// sees its brand, last 4 digits and expiry.
class SavedCard extends Equatable {
  const SavedCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expMonth,
    required this.expYear,
  });

  factory SavedCard.fromJson(Map<String, dynamic> json) => SavedCard(
        id: json['id']?.toString() ?? '',
        brand: json['brand']?.toString() ?? '',
        last4: json['last4']?.toString() ?? '',
        expMonth: (json['expMonth'] as num?)?.toInt() ?? 0,
        expYear: (json['expYear'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;

  /// A card works until the end of its expiry month.
  bool expiredAt(DateTime now) => !DateTime(expYear, expMonth + 1).isAfter(now);

  /// "Visa", "Mastercard"…, as the card says it.
  String get brandName => switch (brand) {
        'visa' => 'Visa',
        'mastercard' => 'Mastercard',
        'amex' => 'American Express',
        'discover' => 'Discover',
        'jcb' => 'JCB',
        'diners' => 'Diners Club',
        'unionpay' => 'UnionPay',
        '' => 'Card',
        _ => brand[0].toUpperCase() + brand.substring(1),
      };

  /// "12/30".
  String get expiry =>
      '${expMonth.toString().padLeft(2, '0')}/${(expYear % 100).toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [id, brand, last4, expMonth, expYear];
}

/// Which card pays: one typed in now (kept for next time when [NewCard.save]),
/// or a saved one.
sealed class CardChoice {
  const CardChoice();
}

/// The card typed into Stripe's card field.
class NewCard extends CardChoice {
  const NewCard({this.save = false});

  /// "Save this card for next time" was ticked.
  final bool save;
}

/// A card Stripe already keeps for this person.
class UseSavedCard extends CardChoice {
  const UseSavedCard(this.card);

  final SavedCard card;
}

/// The signed-in person's saved cards, at `/payments/cards`.
class SavedCardsRepository {
  const SavedCardsRepository(this._api);

  final ApiService _api;

  /// Newest first. None for someone who never saved one.
  Future<List<SavedCard>> list() async {
    final body = await _api.get(ApiEndpoints.paymentCards);
    final data = body is Map ? body['data'] : null;
    return [
      for (final c in data is List ? data : const [])
        if (c is Map) SavedCard.fromJson(c.cast<String, dynamic>()),
    ];
  }

  /// Forgets [card] at Stripe.
  Future<void> remove(SavedCard card) =>
      _api.delete(ApiEndpoints.paymentCard(card.id));
}

final savedCardsRepositoryProvider = Provider<SavedCardsRepository>(
  (ref) => SavedCardsRepository(ref.watch(apiServiceProvider)),
);

/// The saved cards; read again with `ref.invalidate` after one is removed.
final FutureProvider<List<SavedCard>> savedCardsProvider =
    FutureProvider.autoDispose<List<SavedCard>>(
  (ref) => ref.watch(savedCardsRepositoryProvider).list(),
);
