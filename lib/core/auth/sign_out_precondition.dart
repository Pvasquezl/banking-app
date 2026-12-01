/// Resultado del paso previo al cierre de sesión.
sealed class SignOutPreconditionResult {
  const SignOutPreconditionResult();
}

/// El paso previo se completó y se confirmó.
final class SignOutPreconditionConfirmed extends SignOutPreconditionResult {
  const SignOutPreconditionConfirmed();
}

/// No aplica en esta plataforma; el cierre de sesión procede normalmente.
final class SignOutPreconditionNotApplicable extends SignOutPreconditionResult {
  const SignOutPreconditionNotApplicable();
}

/// No se pudo confirmar; la sesión debe seguir abierta para reintentar.
final class SignOutPreconditionPending extends SignOutPreconditionResult {
  const SignOutPreconditionPending();
}

/// Puerto que permite al cierre de sesión exigir un paso previo sin conocer
/// la implementación concreta (por ejemplo, desvincular el dispositivo).
abstract interface class SignOutPrecondition {
  /// Ejecuta el paso previo para [uid], que sigue autenticado.
  Future<SignOutPreconditionResult> prepare(String uid);

  /// Notifica que Firebase Auth cerró la sesión correctamente.
  Future<void> signOutCompleted();
}

/// Implementación neutra: nada que preparar.
class NoSignOutPrecondition implements SignOutPrecondition {
  const NoSignOutPrecondition();

  @override
  Future<SignOutPreconditionResult> prepare(String uid) async =>
      const SignOutPreconditionNotApplicable();

  @override
  Future<void> signOutCompleted() async {}
}
