/// Fase de un cierre de sesión interrumpido.
enum SignOutPhase {
  /// Falta desasociar el dispositivo (`unregisterDevice`).
  unregisterPending,

  /// El dispositivo ya se desasoció; solo falta cerrar Firebase Auth.
  authSignOutPending,
}

/// Marca persistente del cierre de sesión en curso.
class PendingSignOut {
  const PendingSignOut({required this.uid, required this.phase});

  /// Cuenta que originó la operación; solo con ella se puede continuar.
  final String uid;
  final SignOutPhase phase;

  @override
  bool operator ==(Object other) =>
      other is PendingSignOut && other.uid == uid && other.phase == phase;

  @override
  int get hashCode => Object.hash(uid, phase);
}
