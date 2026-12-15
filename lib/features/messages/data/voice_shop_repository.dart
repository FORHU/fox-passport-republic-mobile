import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';

final voiceShopRepositoryProvider = Provider<VoiceShopRepository>(
  (ref) => VoiceShopRepository(ref.watch(apiServiceProvider)),
);

/// Whether the voice shop offers paying by card in the app. Off everywhere
/// until `bootstrap` turns it on from `VOICE_CARD_IN_APP`, in a test build
/// (mobile#611).
final voiceCardInAppProvider = Provider<bool>((_) => false);

/// What is on sale, what is left and what was bought, for one account.
final FutureProvider<VoiceShop> voiceShopProvider =
    FutureProvider.autoDispose<VoiceShop>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(voiceShopRepositoryProvider).load();
});

/// Voice packages bought with Tokens (api#659). Money is spent on the web, or
/// in the app only in a test build ([payByCard]): the stores want their own
/// billing for it (mobile#611).
class VoiceShopRepository {
  const VoiceShopRepository(this._api);

  final ApiService _api;

  Future<VoiceShop> load() async {
    final answers = await Future.wait([
      _api.get(ApiEndpoints.voiceShop),
      _api.get(ApiEndpoints.voiceBalance),
      _api.get(ApiEndpoints.voicePurchases),
    ]);
    return VoiceShop.fromJson(
      shop: _data(answers[0]),
      balance: _data(answers[1]),
      purchases: _data(answers[2]),
    );
  }

  /// [key] stays the same until this purchase goes through.
  Future<void> buy(String packageId, String key) async {
    await _api.postOnce(
      ApiEndpoints.voicePackageBuy(packageId),
      key,
      {'method': 'tokens'},
    );
  }

  /// Starts a card payment and returns the secret the payment sheet needs.
  /// Only a test build uses it: the API refuses unless it is switched on.
  /// [key] stays the same until the payment goes through.
  Future<String> payByCard({
    required String itemId,
    required bool tokenPack,
    required String key,
  }) async {
    final body = await _api.postOnce(
      tokenPack
          ? ApiEndpoints.voiceTokenPackPay(itemId)
          : ApiEndpoints.voicePackagePay(itemId),
      key,
    );
    final data = _data(body);
    final secret = data is Map ? data['clientSecret'] : null;
    if (secret is! String || secret.isEmpty) {
      throw const FormatException('No client secret');
    }
    return secret;
  }

  /// Starts a payment with money for a package ([tokenPack] false) or a Token
  /// top-up (true) and returns the page to pay on. The messages or Tokens are
  /// added once the payment goes through, not by this call.
  Future<String> payWithMoney(
    String id,
    String key, {
    bool tokenPack = false,
  }) async {
    final answer = await _api.postOnce(
      tokenPack
          ? ApiEndpoints.voiceTokenPackBuy(id)
          : ApiEndpoints.voicePackageBuy(id),
      key,
      tokenPack ? <String, Object>{} : {'method': 'card'},
    );
    final url = (_data(answer) as Map?)?['checkoutUrl'];
    if (url is! String || url.isEmpty) {
      throw const FormatException('No payment page');
    }
    return url;
  }

  static Object? _data(Object? body) {
    if (body is! Map) throw const FormatException('Invalid voice response');
    return body['data'];
  }
}
