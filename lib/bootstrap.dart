import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/device_requirements.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/logger.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/shared/launch/launch_providers.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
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

  _useBundledFonts();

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
        launchAnimationEnabledProvider.overrideWithValue(true),
        nightfallMotionProvider.overrideWithValue(true),
        publicEventsEnabledProvider.overrideWithValue(
          AppConfig.instance.publicEventsEnabled,
        ),
        spaceUnreadProvider.overrideWith(
          (ref) => ref.watch(notificationInboxProvider).value?.unreadCount ?? 0,
        ),
        voiceCardInAppProvider
            .overrideWithValue(AppConfig.instance.voiceCardInApp),
        voiceRequestsOnProvider.overrideWithValue(
          AppConfig.instance.voiceRequests || AppConfig.instance.useMock,
        ),
      ],
      child: const MyApp(),
    ),
  );
}
