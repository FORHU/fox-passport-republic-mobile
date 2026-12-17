import 'package:flutter_template/shared/voice/domain/voice_chat_rules.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isVoiceOnlyChat', () {
    test('two Citizens: voice only', () {
      expect(isVoiceOnlyChat(meIsFoxer: false, otherIsFoxer: false), isTrue);
    });
    test('a Foxer on either side keeps text', () {
      expect(isVoiceOnlyChat(meIsFoxer: false, otherIsFoxer: true), isFalse);
      expect(isVoiceOnlyChat(meIsFoxer: true, otherIsFoxer: false), isFalse);
      expect(isVoiceOnlyChat(meIsFoxer: true, otherIsFoxer: true), isFalse);
    });
    test('a private voice request makes it voice only', () {
      expect(
        isVoiceOnlyChat(
          meIsFoxer: false,
          otherIsFoxer: true,
          openedByVoiceRequest: true,
        ),
        isTrue,
      );
    });
  });

  group('VoiceRequest', () {
    final t0 = DateTime.utc(2026, 12, 15, 10);
    final pending = VoiceRequest(
      id: 'r',
      fromId: 'a',
      toId: 'b',
      sentAt: t0,
      heldTokens: 50,
    );

    test('pending holds the Tokens', () {
      expect(pending.onHold, 50);
      expect(pending.refunded, 0);
      expect(pending.chargedTokens, 0);
    });

    test('accept charges the hold and opens 24 h', () {
      final now = t0.add(const Duration(hours: 1));
      final r = pending.accept(now);
      expect(r.status, VoiceRequestStatus.accepted);
      expect(r.onHold, 0);
      expect(r.chargedTokens, 50);
      expect(r.refunded, 0);
      expect(r.windowLeft(now), voiceWindow);
      expect(r.windowOpen(now.add(const Duration(hours: 23))), isTrue);
      expect(r.windowOpen(now.add(const Duration(hours: 24))), isFalse);
    });

    test('decline and cancel give the Tokens back', () {
      final now = t0.add(const Duration(hours: 2));
      for (final r in [pending.decline(now), pending.cancel(now)]) {
        expect(r.onHold, 0);
        expect(r.refunded, 50);
        expect(r.chargedTokens, 0);
      }
    });

    test('no answer in 48 h expires and refunds', () {
      final before = t0.add(const Duration(hours: 47, minutes: 59));
      final after = t0.add(voiceRequestTtl);
      expect(pending.isOverdue(before), isFalse);
      expect(pending.settle(before), pending);
      final r = pending.settle(after);
      expect(r.status, VoiceRequestStatus.expired);
      expect(r.refunded, 50);
    });

    test('answering twice or after expiry throws', () {
      final now = t0.add(const Duration(hours: 1));
      expect(() => pending.accept(now).decline(now), throwsStateError);
      expect(() => pending.accept(t0.add(voiceRequestTtl)), throwsStateError);
    });

    test('extend adds 24 h to the end of the window', () {
      final now = t0.add(const Duration(hours: 1));
      final open = pending.accept(now);
      final more = open.extend(now.add(const Duration(hours: 20)));
      expect(more.opensUntil, open.opensUntil!.add(voiceWindow));
      // A closed window restarts from now.
      final late = now.add(const Duration(hours: 30));
      expect(open.extend(late).opensUntil, late.add(voiceWindow));
      expect(() => pending.extend(now), throwsStateError);
    });
  });

  test('daily limit counts requests in the last 24 h', () {
    final now = DateTime.utc(2026, 12, 15, 12);
    final nine = List.generate(9, (i) => now.subtract(Duration(hours: i)));
    expect(underDailyLimit(nine, now), isTrue);
    expect(underDailyLimit([...nine, now], now), isFalse);
    final old = List.generate(10, (_) => now.subtract(const Duration(days: 2)));
    expect(underDailyLimit(old, now), isTrue);
  });

  test('tokensShort reports what is missing', () {
    expect(tokensShort(balance: 20, price: 50), 30);
    expect(tokensShort(balance: 80, price: 50), 0);
  });
}
