import 'package:equatable/equatable.dart';

/// Pure domain object — no JSON, no framework types. Equatable gives value
/// equality so two users with the same fields compare equal.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.username = '',
    this.systemRole = 'user',
    this.roleType = const [],
    this.isEmailVerified = false,
    this.imageUrl,
    this.hasPassword = true,
    this.needsCredentialSetup = false,
    this.needsPasswordSetup = false,
    this.isEventCoordinator,
    this.isIdentityVerified = false,
    this.firstName,
    this.middleName,
    this.lastName,
  });

  final String id;
  final String email;
  final String name;
  final String username;

  /// `user` | `admin_secretary` | `admin` — mirrors the API's `SystemRole`.
  final String systemRole;

  /// Supply-side capabilities (`venueFoxer`, `eventFoxer`, `providerFoxer`,
  /// `investor`, `organizer`). Empty for a
  /// plain Citizen — see CONTEXT.md in the web repo.
  final List<String> roleType;
  final bool isEmailVerified;

  /// Profile photo (the API's `imgId`), or null when they have none.
  final String? imageUrl;

  /// Whether email and password sign-in works for this account.
  final bool hasPassword;

  /// An account still without a username (api#817), or a Google one still
  /// without a password (api#419): the router keeps it on account setup
  /// until what is missing is set.
  final bool needsCredentialSetup;

  /// Whether account setup asks for a password too, not only a username.
  final bool needsPasswordSetup;

  /// The parts of [name], asked separately at sign-up (api#817). Null on
  /// accounts made before, and on Google and Facebook ones; [name] is always
  /// the whole name.
  final String? firstName;
  final String? middleName;
  final String? lastName;

  /// A Provider with the event_coordinators specialty (api#527), sent by
  /// /profile. Null until /profile has answered.
  final bool? isEventCoordinator;

  /// An admin approved their government ID (`identityVerifiedAt`, sent by
  /// /profile). Opens a package's priority booking window (api#675); the API
  /// still decides every booking.
  final bool isIdentityVerified;

  /// Whether they are an Event Coordinator. Before /profile answers, the
  /// legacy `organizer` role decides, which every Coordinator migrated
  /// before the change still holds.
  bool get eventCoordinator =>
      isEventCoordinator ?? roleType.contains('organizer');

  /// The same user with another [name], as after they edit their profile.
  UserEntity withName(String name) => withProfile(name: name);

  /// The same user with the parts of their profile that changed, as after
  /// they edit it. A part left out stays as it was.
  UserEntity withProfile({String? name, String? username, String? imageUrl}) =>
      UserEntity(
        id: id,
        email: email,
        name: name ?? this.name,
        username: username ?? this.username,
        systemRole: systemRole,
        roleType: roleType,
        isEmailVerified: isEmailVerified,
        imageUrl: imageUrl ?? this.imageUrl,
        hasPassword: hasPassword,
        needsCredentialSetup: needsCredentialSetup,
        needsPasswordSetup: needsPasswordSetup,
        isEventCoordinator: isEventCoordinator,
        isIdentityVerified: isIdentityVerified,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
      );

  /// A Citizen holds no RoleType.
  bool get isCitizen => roleType.isEmpty;
  bool get isAdmin => systemRole == 'admin' || systemRole == 'admin_secretary';
  bool hasRole(String role) => roleType.contains(role);

  /// Whether their Republic posts take a Foxer's allowance, 10 photos and a
  /// video: venue, provider and event Foxers, Partners, and admins. Everyone
  /// else posts too, with up to 4 photos or one video (api#882).
  bool get hasFullPostAllowance =>
      systemRole == 'admin' || roleType.any(_postingRoles.contains);

  static const _postingRoles = {
    'venueFoxer',
    'providerFoxer',
    'eventFoxer',
    'investor',
  };

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        username,
        systemRole,
        roleType,
        isEmailVerified,
        imageUrl,
        hasPassword,
        needsCredentialSetup,
        needsPasswordSetup,
        isEventCoordinator,
        isIdentityVerified,
        firstName,
        middleName,
        lastName,
      ];
}
