/// A bundle of voice messages, with its price in Tokens.
class VoicePackage {
  const VoicePackage({
    required this.id,
    required this.messages,
    required this.priceTokens,
  });

  final String id;
  final int messages;
  final int priceTokens;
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

  /// Voice messages left.
  final int remaining;

  /// Tokens that can buy a package, earned and bought.
  final int tokens;
  final List<VoicePurchase> purchases;
}
