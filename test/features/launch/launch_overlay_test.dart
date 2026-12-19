import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/launch/presentation/widgets/launch_overlay.dart';
import 'package:flutter_template/features/launch/presentation/widgets/launch_painter.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/launch/launch_providers.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

/// A session check the test answers by hand.
class _Session extends AuthController {
  static Completer<Failure?> check = Completer();
  static int retries = 0;

  @override
  AuthState build() => const AuthState();

  @override
  Future<Failure?> get startupCheck => check.future;

  @override
  Future<Failure?> retryStartupCheck() {
    retries++;
    check = Completer();
    return check.future;
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool enabled = true,
  bool nightfallMoves = false,
}) async {
  // Made inside the test, so the fake clock delivers its answer.
  _Session.check = Completer();
  _Session.retries = 0;
  final container = ProviderContainer(
    overrides: [
      launchAnimationEnabledProvider.overrideWithValue(enabled),
      nightfallMotionProvider.overrideWithValue(nightfallMoves),
      authControllerProvider.overrideWith(_Session.new),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => LaunchOverlay(child: child!),
        home: Scaffold(
          body: TextButton(onPressed: () {}, child: const Text('Behind')),
        ),
      ),
    ),
  );
  return container;
}

final Finder _curtain = find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is LaunchPainter,
);

LaunchPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_curtain).painter! as LaunchPainter;

void main() {
  testWidgets('a fast load opens onto the first screen through the keyhole',
      (tester) async {
    final container = await _pump(tester);
    expect(container.read(launchRevealedProvider), isFalse);
    expect(_curtain, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    _Session.check.complete(null);
    await tester.pump();

    // Revealed at 2.55 s, settled by 2.9 s.
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(container.read(launchRevealedProvider), isTrue);
    expect(_curtain, findsNothing);
    expect(find.text('Behind'), findsOneWidget);
    expect(find.text('STILL GETTING THINGS READY'), findsNothing);
    await tester.tap(find.text('Behind'));
  });

  testWidgets('a slow load says so after 2.5 s', (tester) async {
    await _pump(tester);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('STILL GETTING THINGS READY'), findsOneWidget);

    _Session.check.complete(null);
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('STILL GETTING THINGS READY'), findsNothing);
  });

  testWidgets('no connection offers Try again, which checks again',
      (tester) async {
    final container = await _pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    _Session.check.complete(const NetworkFailure('offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text("Can't reach FoxPassport"), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(_Session.retries, 1);
    expect(find.text("Can't reach FoxPassport"), findsNothing);

    _Session.check.complete(null);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(container.read(launchRevealedProvider), isTrue);
  });

  testWidgets('no answer after 10 s offers Try again', (tester) async {
    await _pump(tester);
    for (var i = 0; i < 105; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text("Can't reach FoxPassport"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('off, the app opens straight onto its screen', (tester) async {
    final container = await _pump(tester, enabled: false);
    expect(container.read(launchRevealedProvider), isTrue);
    expect(_curtain, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nightfall moves behind the fox, and keeps moving on an error',
      (tester) async {
    await _pump(tester, nightfallMoves: true);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_painter(tester).nightfall, closeTo(0.5, 0.05));

    _Session.check.complete(const NetworkFailure());
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Try again'), findsOneWidget);
    final at = _painter(tester).nightfall;
    await tester.pump(const Duration(seconds: 1));
    expect(_painter(tester).nightfall, greaterThan(at));
  });

  testWidgets('Nightfall stays still when motion is off', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_painter(tester).nightfall, 0);
  });
}
