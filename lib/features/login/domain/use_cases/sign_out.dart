import '../entities/auth_failure.dart';
import '../repositories/auth_repository.dart';

/// Resultado de intentar cerrar la sesión.
sealed class SignOutResult {
  const SignOutResult();
}

final class SignOutSuccess extends SignOutResult {
  const SignOutSuccess();
}

final class SignOutFailed extends SignOutResult {
  const SignOutFailed(this.failure);

  final AuthFailure failure;
}

/// Cierra la sesión activa del usuario.
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<SignOutResult> call() async {
    try {
      await _repository.signOut();
      return const SignOutSuccess();
    } on AuthFailure catch (failure) {
      return SignOutFailed(failure);
    }
  }
}
