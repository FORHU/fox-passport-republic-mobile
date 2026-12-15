import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/logger.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gives Stripe its publishable key so the payment sheet can open. Skipped
/// without a key, and on the web, where the sheet is not available.
Future<void> _startStripe(String key) async {
  if (key.isEmpty || kIsWeb) return;
  Stripe.publishableKey = key;
  await Stripe.instance.applySettings();
}

/// The bundled families, each with its OFL text under
/// `assets/google_fonts/licenses/`. Cormorant Garamond is only for the
/// invitation script in the welcome reel.
const _fontLicenses = {
  'Space Grotesk': 'SpaceGrotesk',
  'Plus Jakarta Sans': 'PlusJakartaSans',
  'Space Mono': 'SpaceMono',
  'Archivo': 'Archivo',
  'Cormorant Garamond': 'CormorantGaramond',
};

/// Fonts ship in the app, so none are fetched at runtime, and each family's
/// licence shows on the app's licence page.
void _useBundledFonts() {
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final entry in _fontLicenses.entries) {
      final text = await rootBundle.loadString(
        'assets/google_fonts/licenses/${entry.value}-OFL.txt',
      );
      yield LicenseEntryWithLineBreaks([entry.key], text);
    }
  });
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
  _useBundledFonts();

  // Load the .env file if a path is supplied (used by the default main.dart).
  if (dotEnvFile != null) {
    await dotenv.load(fileName: dotEnvFile);
    // Re-build config from the loaded dotenv values.
    AppConfig.instance = AppConfig.fromEnvironment();
  } else {
    AppConfig.instance = config;
  }

  await _startStripe(AppConfig.instance.stripePublishableKey);

  final prefs = await SharedPreferences.getInstance();

  if (AppConfig.instance.enableLogging) {
    appLogger.i(
      'Starting ${AppConfig.instance.appName} '
      '[${AppConfig.instance.environment.name}] '
      '-> ${AppConfig.instance.baseUrl}',
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        publicEventsEnabledProvider.overrideWithValue(
          AppConfig.instance.publicEventsEnabled,
        ),
        voiceCardInAppProvider
            .overrideWithValue(AppConfig.instance.voiceCardInApp),
        // Voice comments and private voice requests have no API yet: on with
        // the mock backend only.
        voiceRequestsOnProvider.overrideWithValue(AppConfig.instance.useMock),
        voicePricesProvider.overrideWithValue(
          (
            request:
                int.tryParse(dotenv.env['VOICE_REQUEST_PRICE'] ?? '') ?? 50,
            extend: int.tryParse(dotenv.env['VOICE_EXTEND_PRICE'] ?? '') ?? 30,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
