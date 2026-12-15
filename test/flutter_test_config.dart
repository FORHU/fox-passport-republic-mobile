import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Runs before every test file. Visibility is reported at once instead of
/// after the detector's usual 500 ms pause, so widget tests that show a post
/// leave no timer behind (the package's advice for tests). Fonts come from
/// `assets/google_fonts/`, never the network, as in the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  VisibilityDetectorController.instance.updateInterval = Duration.zero;
  await testMain();
}
