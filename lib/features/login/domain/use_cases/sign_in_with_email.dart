import '../../../../core/auth/entities/auth_user.dart';
import '../../../../core/auth/sign_in_guard.dart';
import '../entities/auth_failure.dart';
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

/// La cuenta no puede usar esta instalación (otra cuenta tiene una
/// desvinculación pendiente, o no se pudo comprobar). [signedOut] indica si
/// la sesión recién abierta se cerró; si no, sigue abierta y debe ocultarse.
final class SignInBlockedByPendingUnlink extends SignInResult {
  const SignInBlockedByPendingUnlink({
    required this.uid,
    required this.signedOut,
  });

  final String uid;
  final bool signedOut;
}

/// Valida las credenciales y, solo si son válidas, solicita la autenticación.
class SignInWithEmail {
  const SignInWithEmail(this._repository, this._guard);

  final AuthRepository _repository;
  final SignInGuard _guard;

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
      if (!await _isAllowed(user.uid)) {
        // Sin llamar a ningún servicio de dispositivos con la cuenta equivocada.
        var signedOut = true;
        try {
          await _repository.signOut();
        } on AuthFailure {
          signedOut = false;
        }
        return SignInBlockedByPendingUnlink(
          uid: user.uid,
          signedOut: signedOut,
        );
      }
      return SignInSuccess(user);
    } on AuthFailure catch (failure) {
      return SignInFailed(failure);
    }
  }

  /// Falla cerrado: si el guard lanza, la cuenta no se acepta.
  Future<bool> _isAllowed(String uid) async {
    try {
      return await _guard.isAllowed(uid);
    } on Object {
      return false;
    }
  }
}
