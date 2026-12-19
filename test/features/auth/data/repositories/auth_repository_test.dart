import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';
import 'package:flutter_template/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockStorageService extends Mock implements StorageService {}

class FakeUserModel extends Fake implements UserModel {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeUserModel());
  });
  late MockAuthRemoteDataSource mockRemote;
  late MockStorageService mockStorage;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockStorage = MockStorageService();
    repository = AuthRepositoryImpl(mockRemote, mockStorage);
  });

  group('AuthRepositoryImpl.login', () {
    const tEmail = 'test@example.com';
    const tPassword = 'password123';
    const tUser = UserModel(
      id: '1',
      email: tEmail,
      name: 'Test',
      token: 'access-token',
    );

    test('returns Right(user) and persists the session token on success',
        () async {
      // Arrange
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenAnswer((_) async => tUser);
      when(() => mockStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveUserModel(any())).thenAnswer((_) async {});
      when(() => mockRemote.checkAuth(any())).thenAnswer((_) async => tUser);

      // Act
      final result = await repository.login(tEmail, tPassword);

      // Assert
      expect(result.isRight(), isTrue);
      expect(result.getRight().toNullable(), tUser);
      verify(() => mockStorage.saveToken('access-token')).called(1);
    });

    test('returns the /profile user, which knows the identity is verified',
        () async {
      const profile = UserModel(
        id: '1',
        email: tEmail,
        name: 'Test',
        token: '',
        isIdentityVerified: true,
      );
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenAnswer((_) async => tUser);
      when(() => mockStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveUserModel(any())).thenAnswer((_) async {});
      when(
        () => mockRemote.checkAuth('access-token'),
      ).thenAnswer((_) async => profile);

      final user =
          (await repository.login(tEmail, tPassword)).getRight().toNullable()!;

      expect(user.isIdentityVerified, isTrue);
      expect((user as UserModel).token, 'access-token');
    });

    test('keeps the sign-in user when /profile cannot be read', () async {
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenAnswer((_) async => tUser);
      when(() => mockStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveUserModel(any())).thenAnswer((_) async {});
      when(
        () => mockRemote.checkAuth(any()),
      ).thenThrow(const NetworkException('offline'));

      final result = await repository.login(tEmail, tPassword);

      expect(result.getRight().toNullable(), tUser);
    });

    test('maps UnauthorizedException to UnauthorizedFailure', () async {
      // Arrange
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenThrow(const UnauthorizedException('Invalid email or password'));

      // Act
      final result = await repository.login(tEmail, tPassword);

      // Assert
      expect(result.isLeft(), isTrue);
      final failure = result.getLeft().toNullable();
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure!.message, 'Invalid email or password');
      verifyNever(() => mockStorage.saveToken(any()));
    });

    test('maps a 403 to EmailNotVerifiedFailure', () async {
      when(() => mockRemote.login(tEmail, tPassword)).thenThrow(
        const UnauthorizedException('Email not verified', statusCode: 403),
      );

      final result = await repository.login(tEmail, tPassword);

      expect(result.getLeft().toNullable(), isA<EmailNotVerifiedFailure>());
      verifyNever(() => mockStorage.saveToken(any()));
    });

    test('maps NetworkException to NetworkFailure', () async {
      // Arrange
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenThrow(const NetworkException());

      // Act
      final result = await repository.login(tEmail, tPassword);

      // Assert
      expect(result.isLeft(), isTrue);
      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    });

    test('maps ServerException to ServerFailure', () async {
      // Arrange
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenThrow(const ServerException('Boom', statusCode: 500));

      // Act
      final result = await repository.login(tEmail, tPassword);

      // Assert
      expect(result.isLeft(), isTrue);
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('maps an unexpected error to ServerFailure', () async {
      // Arrange
      when(
        () => mockRemote.login(tEmail, tPassword),
      ).thenThrow(Exception('boom'));

      // Act
      final result = await repository.login(tEmail, tPassword);

      // Assert
      expect(result.isLeft(), isTrue);
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });
  });

  group('AuthRepositoryImpl.logout', () {
    test('clears the session and returns Right(null)', () async {
      // Arrange
      when(() => mockRemote.logout()).thenAnswer((_) async {});
      when(() => mockStorage.clearSession()).thenAnswer((_) async {});

      // Act
      final result = await repository.logout();

      // Assert
      expect(result.isRight(), isTrue);
      verify(() => mockStorage.clearSession()).called(1);
    });

    test(
      'returns Left(CacheFailure) when clearing the session throws',
      () async {
        // Arrange
        when(() => mockRemote.logout()).thenAnswer((_) async {});
        when(
          () => mockStorage.clearSession(),
        ).thenThrow(Exception('disk error'));

        // Act
        final result = await repository.logout();

        // Assert
        expect(result.isLeft(), isTrue);
        expect(result.getLeft().toNullable(), isA<CacheFailure>());
      },
    );
  });

  // api#817: sign-up confirms the email before the password.
  group('AuthRepositoryImpl sign-up', () {
    const signedUp = UserModel(
      id: 'u1',
      email: 'ada@example.com',
      name: 'Ada Lovelace',
      token: 'session',
    );
    const profile = UserModel(
      id: 'u1',
      email: 'ada@example.com',
      name: 'Ada Lovelace',
      token: '',
      firstName: 'Ada',
      lastName: 'Lovelace',
      needsCredentialSetup: true,
    );

    Future<Either<Failure, UserEntity>> complete() => repository.completeSignUp(
          email: 'ada@example.com',
          token: 'sign-up-token',
          firstName: 'Ada',
          lastName: 'Lovelace',
          password: 'Abcdefghijklmn1!',
        );

    void stubComplete() => when(
          () => mockRemote.completeSignUp(
            email: any(named: 'email'),
            token: any(named: 'token'),
            firstName: any(named: 'firstName'),
            middleName: any(named: 'middleName'),
            lastName: any(named: 'lastName'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => signedUp);

    test('the code answers with its token', () async {
      when(() => mockRemote.verifySignUpEmail('ada@example.com', '123456'))
          .thenAnswer((_) async => 'sign-up-token');

      final result =
          await repository.verifySignUpEmail('ada@example.com', '123456');

      expect(result.getRight().toNullable(), 'sign-up-token');
    });

    test("a refused code is the API's message", () async {
      when(() => mockRemote.verifySignUpEmail(any(), any())).thenThrow(
        const ServerException("That code isn't right. Check it and try again."),
      );

      final result =
          await repository.verifySignUpEmail('ada@example.com', '000000');

      expect(
        result.getLeft().toNullable()?.message,
        "That code isn't right. Check it and try again.",
      );
    });

    test('completing keeps the session and reads setup from /profile',
        () async {
      stubComplete();
      when(() => mockStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveUserModel(any())).thenAnswer((_) async {});
      when(() => mockRemote.checkAuth('session'))
          .thenAnswer((_) async => profile);

      final result = await complete();

      verify(() => mockStorage.saveToken('session')).called(1);
      final user = result.getRight().toNullable()! as UserModel;
      expect(user.token, 'session');
      expect(user.needsCredentialSetup, isTrue);
      expect(user.firstName, 'Ada');
    });

    test('a refused sign-up keeps no session', () async {
      when(
        () => mockRemote.completeSignUp(
          email: any(named: 'email'),
          token: any(named: 'token'),
          firstName: any(named: 'firstName'),
          middleName: any(named: 'middleName'),
          lastName: any(named: 'lastName'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const ServerException('This sign-up has expired.'));

      final result = await complete();

      expect(result.isLeft(), isTrue);
      verifyNever(() => mockStorage.saveToken(any()));
    });
  });
}
