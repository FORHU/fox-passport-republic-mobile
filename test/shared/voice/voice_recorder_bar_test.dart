import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/voice/widgets/voice_recorder_bar.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRecorder implements VoiceRecorder {
  int cancelled = 0;
  int stopped = 0;

  @override
  Future<bool> start() async => true;

  @override
  Future<VoiceClip?> stop() async {
    stopped++;
    return VoiceClip(bytes: Uint8List.fromList([1, 2, 3]), name: 'voice.m4a');
  }

  @override
  Future<void> cancel() async => cancelled++;

  @override
  Future<void> dispose() async {}

  @override
  Stream<double> get levels => const Stream.empty();
}

void main() {
  late _FakeRecorder recorder;
  late List<VoiceRecording> sent;
  late bool accept;
  late ValueNotifier<bool> draft;

  setUp(() {
    recorder = _FakeRecorder();
    sent = [];
    accept = true;
    draft = ValueNotifier(false);
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceRecorderProvider.overrideWithValue(() => recorder)],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // No looping dot, so frames settle between steps.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: VoiceRecorderBar(
                hasDraft: draft,
                idle: const Text('field'),
                onSend: (r) async {
                  sent.add(r);
                  return accept;
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The clip is written to a temporary file for playback: real file work
  /// in a few steps, each needing real time, then a pump to carry on.
  Future<void> settleClip(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump();
  }

  Finder mic() => find.byIcon(Icons.mic_rounded);

  testWidgets('tap records, Stop goes to review, nothing is sent', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(mic());
    await tester.pump();
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    expect(draft.value, isTrue);

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settleClip(tester);

    expect(find.byType(VoicePill), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('hold and let go goes to review, nothing is sent', (
    tester,
  ) async {
    await pump(tester);
    final hold = await tester.startGesture(tester.getCenter(mic()));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Slide left to cancel'), findsOneWidget);

    await hold.up();
    await settleClip(tester);

    expect(find.byType(VoicePill), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('a hold shorter than 0.6 s is dropped', (tester) async {
    await pump(tester);
    final hold = await tester.startGesture(tester.getCenter(mic()));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 200));
    await hold.up();
    await settleClip(tester);

    expect(recorder.cancelled, 1);
    expect(find.byType(VoicePill), findsNothing);
    expect(find.text('field'), findsOneWidget);
    expect(draft.value, isFalse);
  });

  testWidgets('sliding left while holding cancels', (tester) async {
    await pump(tester);
    final hold = await tester.startGesture(tester.getCenter(mic()));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 2));
    await hold.moveBy(const Offset(-100, 0));
    await tester.pump();
    await hold.up();
    await settleClip(tester);

    expect(recorder.cancelled, 1);
    expect(recorder.stopped, 0);
    expect(find.text('field'), findsOneWidget);
  });

  testWidgets('at 60 s it stops into review, not send', (tester) async {
    await pump(tester);
    await tester.tap(mic());
    await tester.pump();
    await tester.pump(const Duration(seconds: 61));
    await settleClip(tester);

    expect(find.byType(VoicePill), findsOneWidget);
    expect(sent, isEmpty);
  });

  Future<void> review(WidgetTester tester) async {
    await pump(tester);
    await tester.tap(mic());
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settleClip(tester);
  }

  testWidgets('Delete throws the note away', (tester) async {
    await review(tester);
    await tester.tap(find.byTooltip('Delete recording'));
    await tester.pump();
    await tester.pump();

    expect(find.text('field'), findsOneWidget);
    expect(draft.value, isFalse);
    expect(sent, isEmpty);
  });

  testWidgets('Send sends once, then the field is back', (tester) async {
    await review(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump();

    expect(sent, hasLength(1));
    expect(sent.single.duration, const Duration(seconds: 3));
    expect(find.text('field'), findsOneWidget);
    expect(draft.value, isFalse);
  });

  testWidgets('a failed send keeps the note in review', (tester) async {
    accept = false;
    await review(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump();

    expect(sent, hasLength(1));
    expect(find.byType(VoicePill), findsOneWidget);
    expect(draft.value, isTrue);
  });

  testWidgets('the mic is a button a screen reader can tap', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Record a voice comment')),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
