import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the app opens with the launch animation (mobile#684). Off unless
/// `bootstrap` turns it on, so widget tests open straight onto their screen.
final launchAnimationEnabledProvider = Provider<bool>((ref) => false);

/// Whether the launch animation has opened onto the first screen. Screens
/// with their own intro (the welcome reel) wait for this before they start.
class LaunchRevealedNotifier extends Notifier<bool> {
  @override
  bool build() => !ref.watch(launchAnimationEnabledProvider);

  void reveal() => state = true;
}

final launchRevealedProvider =
    NotifierProvider<LaunchRevealedNotifier, bool>(LaunchRevealedNotifier.new);
