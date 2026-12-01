/// Puerto que decide si una cuenta puede usar esta instalación tras autenticarse.
abstract interface class SignInGuard {
  Future<bool> isAllowed(String uid);
}

/// Implementación neutra: permite cualquier cuenta.
class AllowAllSignInGuard implements SignInGuard {
  const AllowAllSignInGuard();

  @override
  Future<bool> isAllowed(String uid) async => true;
}
