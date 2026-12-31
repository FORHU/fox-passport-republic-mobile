import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/roles/presentation/pages/roles_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/roles/role_catalog.dart';
import 'package:flutter_template/shared/roles/role_request.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#799: an applicant sees that a role application was turned down,
/// and why.

const _user = UserEntity(id: 'u1', email: 'ada@example.com', name: 'Ada');

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(user: _user);
}

const _reason = 'The portfolio links did not open, please add working ones.';

const _rejected = RoleRequestSummary(
  id: 'r1',
  roleType: 'eventFoxer',
  status: 'rejected',
  rejectionReason: _reason,
);

RoleCatalogEntry _entry(String roleType) =>
    roleCatalog.firstWhere((r) => r.roleType == roleType);

void main() {
  group('RoleRequestSummary', () {
    test('reads a rejection and its reason', () {
      final r = RoleRequestSummary.fromJson(const {
        'id': 'r1',
        'roleType': 'eventFoxer',
        'status': 'rejected',
        'rejectionReason': '  $_reason  ',
      });
      expect(r.isRejected, isTrue);
      expect(r.isOpen, isFalse);
      expect(r.rejectionReason, _reason);
    });

    test('an empty or missing reason reads as none', () {
      for (final json in const [
        {'id': 'r1', 'roleType': 'eventFoxer', 'status': 'rejected'},
        {
          'id': 'r1',
          'roleType': 'eventFoxer',
          'status': 'rejected',
          'rejectionReason': '   ',
        },
      ]) {
        expect(RoleRequestSummary.fromJson(json).rejectionReason, isNull);
      }
    });
  });

  group('the page', () {
    Future<void> open(
      WidgetTester tester,
      List<RoleRequestSummary> requests,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Session.new),
            myRoleRequestsProvider.overrideWith((ref) async => requests),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RolesPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openCard(WidgetTester tester, String roleType) async {
      final title = find.text(_entry(roleType).title);
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();
    }

    testWidgets('a rejected role says so and shows the reason', (
      tester,
    ) async {
      await open(tester, const [_rejected]);
      expect(find.text('NOT APPROVED'), findsOneWidget);

      await openCard(tester, 'eventFoxer');
      expect(find.byKey(const Key('roles-rejected-note')), findsOneWidget);
      expect(find.textContaining(_reason), findsOneWidget);
      // They can still apply again.
      await tester.scrollUntilVisible(
        find.text('Apply'),
        200,
        scrollable: find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Apply'), findsOneWidget);
    });

    testWidgets('an older rejection with no reason still says so', (
      tester,
    ) async {
      await open(tester, const [
        RoleRequestSummary(
          id: 'r1',
          roleType: 'eventFoxer',
          status: 'rejected',
        ),
      ]);
      await openCard(tester, 'eventFoxer');
      expect(
        find.text(
          'Your last application was not approved. You can apply again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a newer application hides the old rejection', (tester) async {
      await open(tester, const [
        RoleRequestSummary(id: 'r2', roleType: 'eventFoxer', status: 'pending'),
        _rejected,
      ]);
      expect(find.text('NOT APPROVED'), findsNothing);
      expect(find.text('UNDER REVIEW'), findsOneWidget);

      await openCard(tester, 'eventFoxer');
      expect(find.byKey(const Key('roles-rejected-note')), findsNothing);
    });

    testWidgets('a withdrawn later application also hides it', (
      tester,
    ) async {
      await open(tester, const [
        RoleRequestSummary(
          id: 'r2',
          roleType: 'eventFoxer',
          status: 'withdrawn',
        ),
        _rejected,
      ]);
      expect(find.text('NOT APPROVED'), findsNothing);
    });
  });
}
