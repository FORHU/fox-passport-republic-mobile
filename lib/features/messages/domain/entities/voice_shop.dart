/// A bundle of voice messages, with its price in Tokens and in pesos.
class VoicePackage {
  const VoicePackage({
    required this.id,
    required this.messages,
    required this.priceTokens,
    this.pricePhp = 0,
  });

  final String id;
  final int messages;
  final int priceTokens;

  /// What the package costs in pesos; 0 when the server did not say.
  final num pricePhp;
}

/// Tokens bought with money. Bought Tokens buy voice messages only.
class VoiceTokenPack {
  const VoiceTokenPack({
    required this.id,
    required this.tokens,
    required this.pricePhp,
  });

  final String id;
  final int tokens;
  final num pricePhp;
}

/// Something bought before.
class VoicePurchase {
  const VoicePurchase({
    required this.messages,
    required this.tokens,
    this.completedAt,
  });

  /// Messages bought, or 0 for a Token top-up.
  final int messages;
  final int tokens;
  final DateTime? completedAt;
}

class VoiceShop {
  const VoiceShop({
    required this.packages,
    required this.remaining,
    required this.tokens,
    required this.purchases,
    this.money = false,
    this.tokenPacks = const [],
  });

  factory VoiceShop.fromJson({
    required Object? shop,
    required Object? balance,
    required Object? purchases,
  }) {
    if (shop is! Map || balance is! Map || purchases is! List) {
      throw const FormatException('Invalid voice response');
    }
    final tokens = balance['tokens'];
    int number(Object? value) => (value as num?)?.toInt() ?? 0;
    return VoiceShop(
      packages: [
        for (final p in shop['packages'] as List? ?? const [])
          if (p is Map && p['id'] is String)
            VoicePackage(
              id: p['id'] as String,
              messages: number(p['messages']),
              priceTokens: number(p['priceTokens']),
              pricePhp: (p['pricePhp'] as num?) ?? 0,
            ),
      ],
      money: shop['money'] == true,
      tokenPacks: [
        for (final p in shop['tokenPacks'] as List? ?? const [])
          if (p is Map && p['id'] is String)
            VoiceTokenPack(
              id: p['id'] as String,
              tokens: number(p['tokens']),
              pricePhp: (p['pricePhp'] as num?) ?? 0,
            ),
      ],
      remaining: number(balance['remaining']),
      tokens: tokens is Map
          ? number(tokens['earned']) + number(tokens['bought'])
          : 0,
      purchases: [
        for (final p in purchases)
          if (p is Map)
            VoicePurchase(
              messages: number(p['messages']),
              tokens: number(p['tokens']),
              completedAt: DateTime.tryParse(p['completedAt'] as String? ?? ''),
            ),
      ],
    );
  }

  final List<VoicePackage> packages;

  /// Whether anything is sold for money yet.
  final bool money;

  /// Token top-ups, which the server lists only while it sells for money.
  final List<VoiceTokenPack> tokenPacks;

  /// Voice messages left.
  final int remaining;

  /// Tokens that can buy a package, earned and bought.
  final int tokens;
  final List<VoicePurchase> purchases;
}
