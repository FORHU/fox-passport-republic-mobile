import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_page.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _now = DateTime.now();

OutgoingVoiceRequest _sent(
  String name, {
  VoiceRequestStatus status = VoiceRequestStatus.pending,
  Duration sentAgo = const Duration(hours: 1),
  Duration? answeredAgo,
}) {
  final sentAt = _now.subtract(sentAgo);
  final id = 'id-${name.split(' ').first}';
  return OutgoingVoiceRequest.fromJson({
    'id': 'vr-$name',
    'fromId': 'me',
    'toId': id,
    'sentAt': sentAt.toIso8601String(),
    'expiresAt': sentAt.add(voiceRequestTtl).toIso8601String(),
    'heldTokens': 0,
    'status': status.name,
    if (answeredAgo != null)
      'answeredAt': _now.subtract(answeredAgo).toIso8601String(),
    'to': {
      'id': id,
      'name': name,
      'verified': true,
      'roles': const ['Citizen'],
    },
  });
}

void main() {
  group('OutgoingVoiceRequest.shownInInbox', () {
    test('waiting shows, until it closes', () {
      expect(_sent('Ben').shownInInbox(_now), isTrue);
      final late =
          _sent('Ben', sentAgo: const Duration(hours: 47, minutes: 59));
      expect(late.shownInInbox(_now), isTrue);
    });

    test('unanswered past 48 h shows for 48 h more, then goes', () {
      final just = _sent('Ben', sentAgo: const Duration(hours: 49));
      expect(just.shownInInbox(_now), isTrue);
      final old = _sent('Ben', sentAgo: const Duration(hours: 97));
      expect(old.shownInInbox(_now), isFalse);
    });

    test('declined shows for 48 h after the answer', () {
      final fresh = _sent(
        'Ben',
        status: VoiceRequestStatus.declined,
        answeredAgo: const Duration(hours: 5),
      );
      final stale = _sent(
        'Ben',
        status: VoiceRequestStatus.declined,
        sentAgo: const Duration(days: 5),
        answeredAgo: const Duration(hours: 49),
      );
      expect(fresh.shownInInbox(_now), isTrue);
      expect(stale.shownInInbox(_now), isFalse);
    });

    test('accepted and cancelled never show', () {
      expect(
        _sent('Ben', status: VoiceRequestStatus.accepted).shownInInbox(_now),
        isFalse,
      );
      expect(
        _sent('Ben', status: VoiceRequestStatus.cancelled).shownInInbox(_now),
        isFalse,
      );
    });
  });

  Future<void> pump(
    WidgetTester tester,
    List<OutgoingVoiceRequest> sent,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith((ref) async => []),
          voiceRequestsOnProvider.overrideWithValue(true),
          incomingVoiceRequestsProvider.overrideWith((ref) async => []),
          outgoingVoiceRequestsProvider.overrideWith((ref) async => sent),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            errorBuilder: (_, state) => Text('elsewhere ${state.uri.path}'),
            routes: [
              GoRoute(path: '/', builder: (_, __) => const MessagesPage()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a waiting request shows who it went to and when it closes',
      (tester) async {
    await pump(tester, [_sent('Ben Reyes')]);

    expect(find.text('SENT REQUESTS'), findsOneWidget);
    expect(find.text('To Ben Reyes'), findsOneWidget);
    expect(find.text('Waiting · closes in 46h'), findsOneWidget);
  });

  testWidgets('declined and unanswered say so; accepted is hidden',
      (tester) async {
    await pump(tester, [
      _sent(
        'Ana',
        status: VoiceRequestStatus.declined,
        answeredAgo: const Duration(hours: 2),
      ),
      _sent('Cy', sentAgo: const Duration(hours: 50)),
      _sent('Dee', status: VoiceRequestStatus.accepted),
    ]);

    expect(find.text('Declined'), findsOneWidget);
    expect(find.text('No answer'), findsOneWidget);
    expect(find.text('To Dee'), findsNothing);
  });

  testWidgets('no sent requests, no section', (tester) async {
    await pump(tester, const []);

    expect(find.text('SENT REQUESTS'), findsNothing);
  });

  testWidgets('tapping a row opens their Voice card', (tester) async {
    await pump(tester, [_sent('Ben Reyes')]);
    await tester.tap(find.text('To Ben Reyes'));
    await tester.pumpAndSettle();

    expect(find.text('elsewhere /voice/card/id-Ben'), findsOneWidget);
  });
}
