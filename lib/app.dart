import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/launch/presentation/widgets/launch_overlay.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/app_routes.dart';
import 'package:flutter_template/shared/widgets/release_focus_on_background.dart';
import 'package:flutter_template/theme/app_theme.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConfig.instance.appName,
      // Night out, light only for now (HANDOFF.md Phase 0). The dark theme is
      // defined; a toggle ships later.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      // The launch animation opens onto whatever the router shows first
      // (mobile#684).
      builder: (context, child) => LaunchOverlay(
        child:
            ReleaseFocusOnBackground(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
