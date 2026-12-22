import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/event/data/waitlist_repository.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/waitlist_section.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/waitlist/my_waitlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );

  void become(String? id) => state = AuthState(
        user:
            id == null ? null : UserEntity(id: id, email: '$id@b.co', name: id),
      );
}

Map<String, Object?> _row(String id, {String? name}) => {
      'id': id,
      'templateId': 'ev-$id',
      'createdAt': '2026-12-01T02:00:00.000Z',
      'template': {
        'id': 'ev-$id',
        'name': name ?? 'Party $id',
        'targetCity': 'Baguio City',
        'images': <Object>[],
        'place': {'name': 'Sky Hall', 'city': 'Baguio City'},
      },
    };

void main() {
  late _MockApi api;
  late List<Map<String, Object?>> rows;

  setUp(() {
    api = _MockApi();
    rows = [_row('w1', name: 'Garden Birthday')];
    when(() => api.get('/waitlist/me')).thenAnswer((_) async => {'data': rows});
    when(() => api.delete(any())).thenAnswer((_) async {
      rows = [];
      return null;
    });
  });

  ProviderContainer container() {
    final c = ProviderContainer(
      retry: (_, __) => null,
      overrides: [
        apiServiceProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(_Session.new),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<ProviderContainer> pump(WidgetTester tester, {double? width}) async {
    if (width != null) {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final c = container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const Scaffold(
                  body: SingleChildScrollView(child: WaitlistSection()),
                ),
              ),
              GoRoute(
                path: '/event/:id',
                builder: (_, s) => Text('package ${s.pathParameters['id']}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  test('a row without its package is left out', () {
    expect(WaitlistMembership.tryParse({'id': 'x', 'template': null}), isNull);
    expect(WaitlistMembership.tryParse('x'), isNull);
    final row = WaitlistMembership.tryParse(_row('w1'))!;
    expect(row.packageId, 'ev-w1');
    expect(row.placeName, 'Sky Hall');
  });

  test('another account never sees the previous one’s list', () async {
    final c = container()..listen(myWaitlistProvider, (_, __) {});
    expect(await c.read(myWaitlistProvider.future), hasLength(1));

    rows = [_row('w2')];
    final session = c.read(authControllerProvider.notifier) as _Session
      ..become('other');
    expect((await c.read(myWaitlistProvider.future)).single.id, 'w2');

    session.become(null);
    expect(await c.read(myWaitlistProvider.future), isEmpty);
  });

  test('joining on the event page adds it to the list', () async {
    rows = [];
    when(() => api.get('/waitlist', query: any(named: 'query')))
        .thenAnswer((_) async => {'data': <String, Object?>{}});
    when(() => api.post('/waitlist', any())).thenAnswer((_) async {
      rows = [_row('w1')];
      return {
        'data': {
          'entry': {'id': 'w1'},
          'position': 1,
        },
      };
    });
    final c = container()
      ..listen(myWaitlistProvider, (_, __) {})
      ..listen(waitlistProvider('ev-w1'), (_, __) {});
    expect(await c.read(myWaitlistProvider.future), isEmpty);
    await c.read(waitlistProvider('ev-w1').future);

    await c.read(waitlistProvider('ev-w1').notifier).join();
    expect(await c.read(myWaitlistProvider.future), hasLength(1));
  });

  testWidgets('lists the package and opens it, on a narrow phone', (
    tester,
  ) async {
    await pump(tester, width: 320);
    expect(find.text('WAITLIST'), findsOneWidget);
    expect(find.text('Sky Hall, Baguio City'), findsOneWidget);
    expect(find.textContaining('Nothing is booked'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Garden Birthday'));
    await tester.pumpAndSettle();
    expect(find.text('package ev-w1'), findsOneWidget);
  });

  testWidgets('a spot held for you says until when (api#865)', (
    tester,
  ) async {
    rows = [
      {
        ..._row('w1', name: 'Garden Birthday'),
        'offerExpiresAt':
            DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
      },
    ];
    await pump(tester, width: 320);
    expect(find.byKey(const Key('waitlist-held-w1')), findsOneWidget);
    expect(find.textContaining('Spot held for you until'), findsOneWidget);
    expect(find.textContaining('On the waitlist since'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows nothing when on no waitlist', (tester) async {
    rows = [];
    await pump(tester);
    expect(find.text('WAITLIST'), findsNothing);
  });

  testWidgets('leaving asks first, then takes it off', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Leave waitlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stay on it'));
    await tester.pumpAndSettle();
    verifyNever(() => api.delete(any()));

    await tester.tap(find.text('Leave waitlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave waitlist').last);
    await tester.pumpAndSettle();
    verify(() => api.delete('/waitlist/w1')).called(1);
    expect(find.text('Garden Birthday'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a refused leave keeps it listed', (tester) async {
    when(() => api.delete(any())).thenThrow(const ServerException('Nope'));
    await pump(tester);
    await tester.tap(find.text('Leave waitlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave waitlist').last);
    await tester.pumpAndSettle();
    expect(find.text('Garden Birthday'), findsOneWidget);
    expect(find.text('Nope'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a failed read can be tried again', (tester) async {
    when(() => api.get('/waitlist/me')).thenThrow(const ServerException('x'));
    await pump(tester);
    expect(find.text("Couldn't load your waitlist."), findsOneWidget);

    when(() => api.get('/waitlist/me')).thenAnswer((_) async => {'data': rows});
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Garden Birthday'), findsOneWidget);
  });
}
