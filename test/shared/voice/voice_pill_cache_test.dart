import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_note_cache.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers from a list instead of the phone's folder.
class _FakeCache extends VoiceNoteCache {
  _FakeCache() : super(root: Directory.systemTemp, userId: 'me');

  final asked = <String>[];

  @override
  Future<File?> fileFor(VoiceNote note, String url) async {
    asked.add(url);
    return null;
  }
}

void main() {
  testWidgets('playing a note asks the phone for it first', (tester) async {
    final cache = _FakeCache();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceNoteCacheProvider.overrideWithValue(cache)],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Center(
              child: VoicePill(
                note: VoiceNote(
                  id: 'm1',
                  url: 'https://cdn.test/u/aaa.m4a?Signature=x',
                  duration: Duration(seconds: 5),
                  waveform: [0.3, 0.6],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();

    expect(cache.asked, ['https://cdn.test/u/aaa.m4a?Signature=x']);

    // Nothing was saved, so it streams; tests have no player, so let its
    // timeout pass and take the pill away.
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
