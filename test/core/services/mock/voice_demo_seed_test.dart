import 'dart:convert';

import 'package:flutter_template/core/services/mock/voice_demo_seed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 10);

  VoiceDemoBackend backend() => VoiceDemoBackend(
        conversations: [],
        messages: [],
        clock: () => now,
      );

  String snapshot(VoiceDemoBackend b) => jsonEncode({
        'users': b.users,
        'comments': b.comments,
        'requests': b.requests,
        'conversations': b.conversations,
        'messages': b.messages,
      });

  test('seeding twice changes nothing', () {
    final b = backend();
    final first = snapshot(b);
    b.seed();
    expect(snapshot(b), first);
    expect(b.conversations.where((c) => c['id'] == 'pv-bianca'), hasLength(1));
  });

  test('the demo data matches the brief', () {
    final b = backend();
    final thread = b.answer('GET', '/feed/$voiceDemoPostId/comments', null)!;
    expect(thread['counts'], {'all': 86, 'voice': 31, 'text': 55});
    final first = (thread['data'] as List).first as Map;
    expect(first['pinned'], isTrue);
    expect(b.tokens, 20);
    expect(b.requests['vr-rina']!['status'], 'pending');
    expect(
      b.messages.where((m) => m['conversationId'] == 'pv-bianca'),
      hasLength(4),
    );
  });

  test('a request needs 50 Tokens, holds them, and a top-up pays', () {
    final b = backend();
    expect(
      () => b.answer('POST', '/voice-requests', {'toId': 'bianca'}),
      throwsA(isA<MockHttpError>().having((e) => e.status, 'status', 402)),
    );
    b.answer('POST', '/voice/token-packs/tp-100/pay', null);
    expect(b.tokens, 120);
    b.answer('POST', '/voice-requests', {'toId': 'bianca'});
    expect(b.tokens, 70);
  });

  test('accepting Rina opens her private chat', () {
    final b = backend();
    final r = b.answer('POST', '/voice-requests/vr-rina/accept', null)!;
    expect((r['data'] as Map)['conversationId'], 'pv-rina');
    expect(b.conversations.any((c) => c['id'] == 'pv-rina'), isTrue);
    expect(
      b.messages.where((m) => m['conversationId'] == 'pv-rina'),
      hasLength(1),
    );
    expect(
      () => b.answer('POST', '/voice-requests/vr-rina/decline', null),
      throwsA(isA<MockHttpError>()),
    );
  });

  test('the query may come in the path', () {
    final b = backend();
    final mine = b.answer('GET', '/voice-requests?box=in', null)!;
    expect((mine['data'] as List).single, containsPair('id', 'vr-rina'));
  });

  test('other paths fall through', () {
    expect(backend().answer('GET', '/conversations/x/messages', null), isNull);
  });
}
