import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where to go once someone signs in, for a screen that sent them to do it.
/// Kept in memory only: an invitation's link is private to one guest.
class ReturnAfterSignIn {
  String? path;

  /// The remembered path, once.
  String? take() {
    final back = path;
    path = null;
    return back;
  }
}

final returnAfterSignInProvider =
    Provider<ReturnAfterSignIn>((ref) => ReturnAfterSignIn());
