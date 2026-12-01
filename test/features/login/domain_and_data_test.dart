import 'package:banking_app/core/auth/sign_in_guard.dart';
import 'package:banking_app/features/login/data/repositories/auth_repository_impl.dart';
import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:banking_app/features/login/domain/use_cases/sign_in_with_email.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';

void main() {
  group('SignInWithEmail', () {
    late FakeAuthRepository repo;
    late SignInWithEmail useCase;

    setUp(() {
      repo = FakeAuthRepository();
      useCase = SignInWithEmail(repo, const AllowAllSignInGuard());
    });

    test('campos vacíos no llaman al repositorio', () async {
      final result = await useCase(email: '', password: '');
      expect(result, isA<SignInInvalidInput>());
      final invalid = result as SignInInvalidInput;
      expect(invalid.emailError, LoginFieldError.empty);
      expect(invalid.passwordError, LoginFieldError.empty);
      expect(repo.signInCalls, 0);
    });

    test('correo con formato inválido no llama al repositorio', () async {
      final result = await useCase(email: 'abc', password: '123456');
      expect(
        (result as SignInInvalidInput).emailError,
        LoginFieldError.invalidFormat,
      );
      expect(repo.signInCalls, 0);
    });

    test('credenciales válidas devuelven éxito', () async {
      final result = await useCase(email: ' a@b.com ', password: 'x');
      expect(result, isA<SignInSuccess>());
      expect((result as SignInSuccess).user.email, 'a@b.com');
    });

    test('un fallo del repositorio se devuelve como SignInFailed', () async {
      repo.failure = const NetworkFailure();
      final result = await useCase(email: 'a@b.com', password: 'x');
      expect((result as SignInFailed).failure, isA<NetworkFailure>());
    });
  });

  test('mapFirebaseAuthCode traduce códigos conocidos', () {
    expect(
      mapFirebaseAuthCode('invalid-credential'),
      isA<InvalidCredentialsFailure>(),
    );
    expect(
      mapFirebaseAuthCode('wrong-password'),
      isA<InvalidCredentialsFailure>(),
    );
    expect(mapFirebaseAuthCode('user-disabled'), isA<UserDisabledFailure>());
    expect(
      mapFirebaseAuthCode('too-many-requests'),
      isA<TooManyRequestsFailure>(),
    );
    expect(
      mapFirebaseAuthCode('network-request-failed'),
      isA<NetworkFailure>(),
    );
    expect(mapFirebaseAuthCode('otro'), isA<UnknownAuthFailure>());
  });
}
