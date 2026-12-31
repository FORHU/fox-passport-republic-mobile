import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'u1@example.com',
          name: 'Aya',
          roleType: ['eventFoxer', 'venueFoxer'],
        ),
      );
}

class _EventSpace extends ActiveSpaceController {
  @override
  AppSpace build() => AppSpace.event;
}

Future<void> _pump(WidgetTester tester, {int unread = 0}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Session.new),
        activeSpaceProvider.overrideWith(_EventSpace.new),
        spaceUnreadProvider.overrideWithValue(unread),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(appBar: SpaceHeaderBar()),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the space the person is in and the bell', (tester) async {
    await _pump(tester);

    expect(find.text('Event'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
    // Someone with two roles can switch, so the chevron shows.
    expect(find.byIcon(Icons.expand_more_rounded), findsOneWidget);
  });

  testWidgets('the bell has a dot only while something is unread', (
    tester,
  ) async {
    int dots() => tester
        .widgetList<Positioned>(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(Positioned),
          ),
        )
        .where((p) => p.top == 9 && p.right == 10)
        .length;

    await _pump(tester);
    expect(dots(), 0);

    await _pump(tester, unread: 3);
    expect(dots(), 1);
  });
}
