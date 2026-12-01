import '../../../../core/auth/sign_out_precondition.dart';
import '../entities/auth_failure.dart';
import '../repositories/auth_repository.dart';

/// Resultado de intentar cerrar la sesión.
sealed class SignOutResult {
  const SignOutResult();
}

final class SignOutSuccess extends SignOutResult {
  const SignOutSuccess();
}

/// El cierre de Firebase Auth falló.
final class SignOutFailed extends SignOutResult {
  const SignOutFailed(this.failure, {this.preconditionConfirmed = false});

  final AuthFailure failure;

  /// Lo previo (desvinculación del dispositivo) ya estaba confirmado.
  final bool preconditionConfirmed;
}

/// Lo previo al cierre no se confirmó; la sesión sigue abierta y se puede reintentar.
final class SignOutBlockedByPrecondition extends SignOutResult {
  const SignOutBlockedByPrecondition();
}

/// Cierra la sesión activa del usuario, tras completar el paso previo exigido.
class SignOut {
  const SignOut(this._repository, this._precondition);

  final AuthRepository _repository;
  final SignOutPrecondition _precondition;

  /// [uid] es la identidad que sigue autenticada; `null` si no hay sesión.
  Future<SignOutResult> call({String? uid}) async {
    var confirmed = false;
    if (uid != null) {
      switch (await _precondition.prepare(uid)) {
        case SignOutPreconditionPending():
          return const SignOutBlockedByPrecondition();
        case SignOutPreconditionConfirmed():
          confirmed = true;
        case SignOutPreconditionNotApplicable():
          break;
      }
    }

    try {
      await _repository.signOut();
    } on AuthFailure catch (failure) {
      return SignOutFailed(failure, preconditionConfirmed: confirmed);
    }
    await _precondition.signOutCompleted();
    return const SignOutSuccess();
  }
}
