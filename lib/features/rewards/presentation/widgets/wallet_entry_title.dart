import 'package:flutter_template/features/rewards/domain/wallet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';

/// The reason the server gives earned Tokens spent on a voice package, such as
/// "Bought 25 voice messages". A voice request's is `voice_request`.
final _voicePackageReason = RegExp(r'^Bought (\d+) voice messages$');

/// What a Wallet history line says. Bought Tokens are named by where they came
/// from or went; a change to earlier Tokens by what happened; a grant by the
/// action behind it ("attendEvent" is "Attend event").
String walletEntryTitle(AppLocalizations l10n, WalletEntry entry) {
  if (entry.isBought) {
    return switch (entry.boughtFor) {
      // Its payment was refunded or disputed, so the Tokens went back.
      'top_up' when entry.coinsDelta < 0 => l10n.rewardsLifeReversal,
      'top_up' => l10n.rewardsBoughtTopUp,
      'voice_package' when entry.messages != null =>
        l10n.rewardsVoiceMessages(entry.messages!),
      'voice_request' => l10n.rewardsVoiceRequest,
      _ => l10n.rewardsCoins,
    };
  }
  if (!entry.isGrant) {
    // Earned Tokens spent on voice messages are a redemption too, named by the
    // same words as the bought Tokens that paid the rest.
    if (entry.lifecycleType == 'REDEMPTION') {
      if (entry.reason == 'voice_request') return l10n.rewardsVoiceRequest;
      final package = _voicePackageReason.firstMatch(entry.reason ?? '');
      if (package != null) {
        return l10n.rewardsVoiceMessages(int.parse(package[1]!));
      }
    }
    return switch (entry.lifecycleType) {
      'RELEASE' => l10n.rewardsLifeRelease,
      'REDEMPTION' => l10n.rewardsLifeRedemption,
      'VOUCHER_RETURN' => l10n.rewardsLifeVoucherReturn,
      'REVERSAL' => l10n.rewardsLifeReversal,
      _ => l10n.rewardsCoins,
    };
  }
  final action = entry.action;
  if (action == null || action.isEmpty) return l10n.rewardsCoins;
  // camelCase and snake_case into words, first one capital.
  final words = action
      .replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll('_', ' ')
      .toLowerCase()
      .trim();
  return words.isEmpty
      ? l10n.rewardsCoins
      : words[0].toUpperCase() + words.substring(1);
}
