import 'dart:io';

import 'package:flutter_template/shared/voice/data/voice_note_cache.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_test/flutter_test.dart';

VoiceNote _note(String url) => VoiceNote(
      id: url,
      url: url,
      duration: const Duration(seconds: 5),
      waveform: const [],
    );

const _a = 'https://cdn.test/users/u1/uploads/aaa.m4a?Signature=one';

void main() {
  late Directory root;
  late List<String> fetched;

  setUp(() {
    root = Directory.systemTemp.createTempSync('voice-cache-test-');
    fetched = [];
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  VoiceNoteCache cache({
    String? userId = 'me',
    int bytes = 100,
    int maxBytes = VoiceNoteCache.defaultMaxBytes,
    bool fail = false,
  }) =>
      VoiceNoteCache(
        root: root,
        userId: userId,
        maxBytes: maxBytes,
        download: (url, path) async {
          fetched.add(url);
          if (fail) throw const SocketException('offline');
          await File(path).writeAsBytes(List.filled(bytes, 1));
        },
      );

  test('downloads a note once, then plays it from the phone', () async {
    final c = cache();
    final first = await c.fileFor(_note(_a), _a);
    final second = await c.fileFor(_note(_a), _a);

    expect(first, isNotNull);
    expect(second?.path, first?.path);
    expect(fetched, [_a]);
  });

  test('a new signed address for the same file is not downloaded again',
      () async {
    final c = cache();
    await c.fileFor(_note(_a), _a);
    const again = 'https://cdn.test/users/u1/uploads/aaa.m4a?Signature=two';
    await c.fileFor(_note(again), again);

    expect(fetched, hasLength(1));
  });

  test('two pills of one note download it once', () async {
    final c = cache();
    final both = await Future.wait([
      c.fileFor(_note(_a), _a),
      c.fileFor(_note(_a), _a),
    ]);

    expect(both.every((f) => f != null), isTrue);
    expect(fetched, hasLength(1));
  });

  test('keeps under its size by removing the notes played longest ago',
      () async {
    final c = cache(maxBytes: 250);
    const b = 'https://cdn.test/u/bbb.m4a';
    const d = 'https://cdn.test/u/ddd.m4a';
    final oldest = await c.fileFor(_note(_a), _a);
    await oldest!.setLastModified(DateTime(2026));
    await c.fileFor(_note(b), b);
    await c.fileFor(_note(d), d);

    expect(oldest.existsSync(), isFalse);
    expect(File('${root.path}/me/bbb.m4a').existsSync(), isTrue);
    expect(File('${root.path}/me/ddd.m4a').existsSync(), isTrue);
  });

  test('a failed download leaves nothing behind and is tried again', () async {
    final failing = cache(fail: true);
    expect(await failing.fileFor(_note(_a), _a), isNull);
    expect(
      Directory('${root.path}/me').listSync(),
      isEmpty,
    );

    expect(await cache().fileFor(_note(_a), _a), isNotNull);
    expect(fetched, hasLength(2));
  });

  test('keeps nothing while nobody is signed in', () async {
    final c = cache(userId: null);
    expect(await c.fileFor(_note(_a), _a), isNull);
    expect(fetched, isEmpty);
  });

  test("opening for one account removes the others' notes", () async {
    await cache(userId: 'someone').fileFor(_note(_a), _a);
    await cache().fileFor(_note(_a), _a);

    await cache().dropOtherAccounts();
    expect(Directory('${root.path}/someone').existsSync(), isFalse);
    expect(Directory('${root.path}/me').existsSync(), isTrue);

    await cache(userId: null).dropOtherAccounts();
    expect(root.listSync(), isEmpty);
  });

  test('only a plain file name is used as the key', () {
    expect(VoiceNoteCache.keyFor(_a), 'aaa.m4a');
    expect(VoiceNoteCache.keyFor('https://cdn.test/'), isNull);
    expect(VoiceNoteCache.keyFor('https://cdn.test/a/..'), isNull);
    expect(VoiceNoteCache.keyFor('https://cdn.test/a/.hidden'), isNull);
    expect(VoiceNoteCache.keyFor('https://cdn.test/a/n%20ame.m4a'), isNull);
  });
}
