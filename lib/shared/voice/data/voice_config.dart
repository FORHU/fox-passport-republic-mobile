import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether voice comments and private voice requests are on. The API has no
/// endpoints for them yet, so `bootstrap` turns this on only with the mock
/// backend (`USE_MOCK=true`); everywhere else the mic and the Private voice
/// button stay hidden.
final voiceRequestsOnProvider = Provider<bool>((_) => false);

/// Token prices for a request and for Extend 24 h. The server's answer wins
/// where it sends one (the voice card carries the request price); these are
/// the fallbacks, set in `bootstrap` from `VOICE_REQUEST_PRICE` and
/// `VOICE_EXTEND_PRICE`.
final voicePricesProvider =
    Provider<({int request, int extend})>((_) => (request: 50, extend: 30));
