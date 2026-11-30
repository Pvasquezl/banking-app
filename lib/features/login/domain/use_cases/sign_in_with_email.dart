import '../entities/auth_failure.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Motivo por el que un campo no es válido.
enum LoginFieldError { empty, invalidFormat }

/// Resultado de intentar iniciar sesión.
sealed class SignInResult {
  const SignInResult();
}

final class SignInSuccess extends SignInResult {
  const SignInSuccess(this.user);

  final AuthUser user;
}

/// Los campos no superaron la validación; no se contactó al servicio.
final class SignInInvalidInput extends SignInResult {
  const SignInInvalidInput({this.emailError, this.passwordError});

  final LoginFieldError? emailError;
  final LoginFieldError? passwordError;
}

final class SignInFailed extends SignInResult {
  const SignInFailed(this.failure);

  final AuthFailure failure;
}

/// Valida las credenciales y, solo si son válidas, solicita la autenticación.
class SignInWithEmail {
  const SignInWithEmail(this._repository);

  final AuthRepository _repository;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<SignInResult> call({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final emailError = trimmedEmail.isEmpty
        ? LoginFieldError.empty
        : (_emailPattern.hasMatch(trimmedEmail)
              ? null
              : LoginFieldError.invalidFormat);
    final passwordError = password.isEmpty ? LoginFieldError.empty : null;

    if (emailError != null || passwordError != null) {
      return SignInInvalidInput(
        emailError: emailError,
        passwordError: passwordError,
      );
    }

    try {
      final user = await _repository.signInWithEmail(
        email: trimmedEmail,
        password: password,
      );
      return SignInSuccess(user);
    } on AuthFailure catch (failure) {
      return SignInFailed(failure);
    }
  }
}
