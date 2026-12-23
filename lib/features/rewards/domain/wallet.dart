/// One line in the Wallet history: a grant of Tokens, something that changed
/// Tokens afterwards (spent, released, returned, reversed), or bought Tokens
/// moving (a top-up, or bought Tokens spent on voice messages).
class WalletEntry {
  const WalletEntry({
    required this.id,
    required this.isGrant,
    required this.coinsDelta,
    required this.createdAt,
    this.action,
    this.lifecycleType,
    this.reason,
    this.refType,
    this.refId,
    this.isPending = false,
    this.boughtFor,
    this.messages,
  });

  factory WalletEntry.fromJson(Map<String, dynamic> json) => WalletEntry(
        id: '${json['id']}',
        isGrant: json['type'] != 'lifecycle' && json['type'] != 'bought',
        action: json['action'] as String?,
        lifecycleType: json['lifecycleType'] as String?,
        coinsDelta: (json['coinsDelta'] as num?)?.toInt() ?? 0,
        reason: json['reason'] as String?,
        refType: json['refType'] as String?,
        refId: json['refId'] == null ? null : '${json['refId']}',
        isPending: json['isPending'] == true,
        boughtFor:
            json['type'] == 'bought' ? '${json['boughtFor'] ?? ''}' : null,
        messages: (json['messages'] as num?)?.toInt(),
        createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal() ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  final String id;

  /// A grant is what an action paid; otherwise it changed an earlier grant.
  final bool isGrant;

  /// The reward rule behind a grant, such as `attendEvent`.
  final String? action;

  /// `RELEASE`, `REDEMPTION`, `VOUCHER_RETURN` or `REVERSAL`, for a change.
  final String? lifecycleType;

  /// Plus for Tokens earned or returned, minus for Tokens spent or reversed.
  final int coinsDelta;
  final String? reason;

  /// What a grant was for: `booking` and the booking's id, for an event
  /// attended.
  final String? refType;
  final String? refId;

  /// A grant whose Tokens are held until the first attended paid booking: they
  /// show as pending in the Wallet and are not counted as earned.
  final bool isPending;

  /// For bought Tokens: `top_up`, or what they paid for (`voice_package`,
  /// `voice_request`). Null for earned Tokens.
  final String? boughtFor;

  /// On a voice package line: the messages it gave.
  final int? messages;
  final DateTime createdAt;

  /// Bought Tokens moving, not earned ones.
  bool get isBought => boughtFor != null;
}

/// The signed-in person's Tokens: what can be spent, what is waiting, and the
/// history behind both. Computed by the server; the app never adds Tokens up.
/// (The data and the API field names still say `coins`.)
class WalletSummary {
  const WalletSummary({
    required this.coins,
    required this.pendingCoins,
    required this.totalEarnedCoins,
    required this.history,
    this.purchasedCoins = 0,
    this.boughtHistory = const [],
  });

  factory WalletSummary.fromJson(Map<String, dynamic> json) => WalletSummary(
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        pendingCoins: (json['pendingCoins'] as num?)?.toInt() ?? 0,
        totalEarnedCoins: (json['totalEarnedCoins'] as num?)?.toInt() ?? 0,
        history: [
          for (final e in (json['history'] as List? ?? const []))
            if (e is Map) WalletEntry.fromJson(e.cast<String, dynamic>()),
        ],
        purchasedCoins: (json['purchasedCoins'] as num?)?.toInt() ?? 0,
        boughtHistory: [
          for (final e in (json['boughtHistory'] as List? ?? const []))
            if (e is Map)
              WalletEntry.fromJson({
                ...e.cast<String, dynamic>(),
                'type': 'bought',
              }),
        ],
      );

  /// Spendable now.
  final int coins;

  /// Earned, but not spendable until it is safe from a refund.
  final int pendingCoins;
  final int totalEarnedCoins;

  /// Earned Tokens moving. Read for reward moments, so it never holds bought
  /// Tokens.
  final List<WalletEntry> history;

  /// Bought Tokens, kept apart from earned ones: they pay for voice messages
  /// only, never for rewards.
  final int purchasedCoins;

  /// Bought Tokens moving, newest first: top-ups, and bought Tokens spent on
  /// voice messages.
  final List<WalletEntry> boughtHistory;

  /// Every Token held, earned and bought: what the Tokens chip and the
  /// Wallet's balance show. Only [coins] pay for rewards.
  int get totalCoins => coins + purchasedCoins;

  /// Both histories as one, newest first, for the Wallet's list.
  List<WalletEntry> get allHistory => [...history, ...boughtHistory]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Nothing earned, bought, spent or waiting yet.
  bool get isEmpty =>
      coins == 0 &&
      pendingCoins == 0 &&
      purchasedCoins == 0 &&
      history.isEmpty &&
      boughtHistory.isEmpty;
}
