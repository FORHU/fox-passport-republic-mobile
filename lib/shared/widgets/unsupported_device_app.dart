import 'package:flutter/material.dart';
import 'package:flutter_template/theme/app_theme.dart';

/// Shown instead of the app when the phone is below the minimum requirements
/// (mobile#585). [problems] are plain sentences from `unmetRequirements`.
class UnsupportedDeviceApp extends StatelessWidget {
  const UnsupportedDeviceApp({required this.problems, super.key});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The builder's context is below this MaterialApp, so the
                // headline takes the dark theme, not the default light one.
                Builder(
                  builder: (context) => Text(
                    "This phone can't run Fox Passport smoothly",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('The app needs:'),
                const SizedBox(height: 8),
                for (final p in problems) Text('• $p'),
                const SizedBox(height: 16),
                Text(
                  problems.any((p) => p.contains('storage'))
                      ? 'Free up storage, or open Fox Passport on '
                          'a newer phone.'
                      : 'Open Fox Passport on a newer phone.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
