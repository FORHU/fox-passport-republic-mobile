import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether voice comments and private voice requests are on. `bootstrap` turns
/// this on with `VOICE_REQUESTS=true` (an API that has them) or the mock
/// backend; everywhere else the mic and the Private voice button stay hidden.
final voiceRequestsOnProvider = Provider<bool>((_) => false);
