import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/roles/domain/provider_application.dart';
import 'package:flutter_template/features/roles/domain/role_application.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_test/flutter_test.dart';

/// api#527: an Event Coordinator is a Provider with the event_coordinators
/// specialty. The API says so on /profile as `isEventCoordinator`; until then
/// the legacy `organizer` role answers.
class _Session extends AuthController {
  _Session(this.user);

  final UserEntity user;

  @override
  AuthState build() => AuthState(user: user);
}

void main() {
  List<String> rolesFor(UserEntity user) {
    final c = ProviderContainer(
      overrides: [authControllerProvider.overrideWith(() => _Session(user))],
    );
    addTearDown(c.dispose);
    return c.read(heldRolesProvider);
  }

  UserEntity user(List<String> roles, {bool? coordinator}) => UserEntity(
        id: 'u1',
        email: 'u1@example.com',
        name: 'Ada',
        roleType: roles,
        isEventCoordinator: coordinator,
      );

  group('the Coordinator space', () {
    test('opens for a Provider the API calls an Event Coordinator', () {
      final roles = rolesFor(user(['providerFoxer'], coordinator: true));
      expect(roles, contains('organizer'));
      expect(AppSpace.availableTo(roles), contains(AppSpace.organizer));
    });

    test('stays shut once the API says they are not one, legacy role or not',
        () {
      final roles =
          rolesFor(user(['providerFoxer', 'organizer'], coordinator: false));
      expect(roles, isNot(contains('organizer')));
      expect(AppSpace.availableTo(roles), isNot(contains(AppSpace.organizer)));
    });

    test('follows the legacy role before /profile has answered', () {
      expect(rolesFor(user(['organizer'])), contains('organizer'));
      expect(rolesFor(user(['providerFoxer'])), isNot(contains('organizer')));
    });
  });

  test('reads isEventCoordinator from /profile, and null when left out', () {
    final withFlag = UserModel.fromJson(const {
      'data': {
        'id': 'u1',
        'email': 'u1@example.com',
        'name': 'Ada',
        'roleType': ['providerFoxer'],
        'isEventCoordinator': true,
      },
    });
    final without = UserModel.fromJson(const {
      'data': {'id': 'u1', 'email': 'u1@example.com', 'name': 'Ada'},
    });
    expect(withFlag.isEventCoordinator, isTrue);
    expect(without.isEventCoordinator, isNull);
  });

  test('a Provider picking Event coordinators must add a clearance', () {
    const plain = ProviderApplicationDraft(specializations: ['dj']);
    const coordinator = ProviderApplicationDraft(
      specializations: ['dj', ProviderApplicationDraft.coordinatorSpecialty],
    );
    expect(
      plain.requiredDocumentsNow,
      isNot(contains(KycDocument.backgroundClearance)),
    );
    expect(
      coordinator.requiredDocumentsNow,
      contains(KycDocument.backgroundClearance),
    );
    expect(
      coordinator.askedDocumentsNow,
      contains(KycDocument.backgroundClearance),
    );
  });
}
