import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';

/// Data-layer extension of [UserEntity] that knows how to (de)serialize and
/// carries the auth token returned by the API.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required this.token,
    super.username,
    super.systemRole,
    super.roleType,
    super.isEmailVerified,
    super.imageUrl,
    super.hasPassword,
    super.needsCredentialSetup,
    super.needsPasswordSetup,
    super.isEventCoordinator,
    super.isIdentityVerified,
    super.firstName,
    super.middleName,
    super.lastName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final payload = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : (json['data'] is Map)
            ? (json['data'] as Map).cast<String, dynamic>()
            : json;
    final user = (payload['user'] is Map<String, dynamic>)
        ? payload['user'] as Map<String, dynamic>
        : (payload['user'] is Map)
            ? (payload['user'] as Map).cast<String, dynamic>()
            : payload;

    final token = (payload['token'] ?? payload['accessToken'] ?? '').toString();

    final rawRoles = user['roleType'];
    final roles = rawRoles is List
        ? rawRoles.map((r) => r.toString()).toList()
        : const <String>[];

    return UserModel(
      id: (user['id'] ?? payload['id'] ?? '').toString(),
      email: (user['email'] ?? payload['email'] ?? '').toString(),
      name: (user['name'] ?? user['username'] ?? payload['name'] ?? '')
          .toString(),
      token: token,
      username: (user['username'] ?? '').toString(),
      systemRole: (user['systemRole'] ?? 'user').toString(),
      roleType: roles,
      // The API's login payload omits this flag, but it refuses to sign in an
      // unverified account — so a user we received at all is verified.
      isEmailVerified: user['isEmailVerified'] != false,
      imageUrl: _photo(user),
      // Sent by /profile (api#419). The sign-in payloads leave them out, so
      // a missing field means nothing is asked of the account.
      hasPassword: user['hasPassword'] != false,
      needsCredentialSetup: user['needsCredentialSetup'] == true,
      // Sent by /profile (api#817). Before it, setup asked a password of
      // any account without one.
      needsPasswordSetup: user['needsPasswordSetup'] is bool
          ? user['needsPasswordSetup'] as bool
          : user['hasPassword'] == false,
      // Sent by /profile (api#527); null when the payload leaves it out.
      isEventCoordinator: user['isEventCoordinator'] is bool
          ? user['isEventCoordinator'] as bool
          : null,
      // Sent by /profile as `identityVerifiedAt` (a date, or null); stored
      // by [toJson] as `isIdentityVerified`.
      isIdentityVerified: user['identityVerifiedAt'] != null ||
          user['isIdentityVerified'] == true,
      firstName: _text(user['firstName']),
      middleName: _text(user['middleName']),
      lastName: _text(user['lastName']),
    );
  }

  /// [value] trimmed, or null when it is missing or blank.
  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// The same user carrying the session [token] — for a /profile read, whose
  /// response has no token of its own.
  UserModel withToken(String token) => UserModel(
        id: id,
        email: email,
        name: name,
        token: token,
        username: username,
        systemRole: systemRole,
        roleType: roleType,
        isEmailVerified: isEmailVerified,
        imageUrl: imageUrl,
        hasPassword: hasPassword,
        needsCredentialSetup: needsCredentialSetup,
        needsPasswordSetup: needsPasswordSetup,
        isEventCoordinator: isEventCoordinator,
        isIdentityVerified: isIdentityVerified,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
      );

  /// The profile photo, from whichever field the response carries it in.
  static String? _photo(Map<String, dynamic> user) {
    for (final key in const ['imgId', 'image', 'profileImage']) {
      final value = user[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  /// The Better Auth session token, sent as a bearer token.
  final String token;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'username': username,
        'systemRole': systemRole,
        'roleType': roleType,
        'isEmailVerified': isEmailVerified,
        'imgId': imageUrl,
        'token': token,
        'hasPassword': hasPassword,
        'needsCredentialSetup': needsCredentialSetup,
        'needsPasswordSetup': needsPasswordSetup,
        if (firstName != null) 'firstName': firstName,
        if (middleName != null) 'middleName': middleName,
        if (lastName != null) 'lastName': lastName,
        if (isEventCoordinator != null)
          'isEventCoordinator': isEventCoordinator,
        'isIdentityVerified': isIdentityVerified,
      };

  @override
  List<Object?> get props => [...super.props, token];
}
