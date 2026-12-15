import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/device_requirements.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/logger.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/unsupported_device_app.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gives Stripe its publishable key so the payment sheet can open. Skipped
/// without a key, and on the web, where the sheet is not available.
///
/// The key is set at once; the platform call that applies it is not waited
/// for, so it no longer holds up the first screen (mobile#585). Nothing opens
/// the payment sheet in the first moments of a launch.
void _startStripe(String key) {
  if (key.isEmpty || kIsWeb) return;
  Stripe.publishableKey = key;
  unawaited(
    Stripe.instance.applySettings().catchError((Object e) {
      appLogger.w('Stripe settings were not applied: $e');
    }),
  );
}

/// Shared startup used by every entry point. Pins the chosen [config], does
/// async init (SharedPreferences, dotenv), then runs the app. Keep environment-
/// specific logic in the entry points, not here.
///
/// - `main.dart`      → `bootstrap(AppConfig.fromEnvironment())` (loads .env)
/// - `main_dev.dart`  → dev config with `.env.dev`
/// - `main_prod.dart` → `bootstrap(const AppConfig.prod())` (no .env needed)
Future<void> bootstrap(AppConfig config, {String? dotEnvFile}) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load the .env file if a path is supplied (used by the default main.dart).
  if (dotEnvFile != null) {
    await dotenv.load(fileName: dotEnvFile);
    // Re-build config from the loaded dotenv values.
    AppConfig.instance = AppConfig.fromEnvironment();
  } else {
    AppConfig.instance = config;
  }

  // The fonts are bundled in `google_fonts/` (mobile#585). Fetching one over
  // the network is how a phone on a poor connection gets late text, so a debug
  // build refuses to, to show a font that is not bundled. A release build
  // still fetches an unexpected one rather than show the wrong face.
  GoogleFonts.config.allowRuntimeFetching = kReleaseMode;

  final prefs = await SharedPreferences.getInstance();

  if (AppConfig.instance.enableLogging) {
    appLogger.i(
      'Starting ${AppConfig.instance.appName} '
      '[${AppConfig.instance.environment.name}] '
      '-> ${AppConfig.instance.baseUrl}',
    );
  }

  // A phone below the minimum requirements gets an explanation, not the app.
  final specs = await readDeviceSpecs();
  final problems = specs == null ? <String>[] : unmetRequirements(specs);
  if (problems.isNotEmpty) {
    runApp(UnsupportedDeviceApp(problems: problems));
    return;
  }

  // After the first frame, so Stripe's platform setup never delays the first
  // screen (mobile#585).
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _startStripe(AppConfig.instance.stripePublishableKey);
  });
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        publicEventsEnabledProvider
            .overrideWithValue(AppConfig.instance.publicEventsEnabled),
      ],
      child: const MyApp(),
    ),
  );
}
