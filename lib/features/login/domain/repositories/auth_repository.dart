import '../../../../core/auth/entities/auth_user.dart';

/// Contrato de autenticación con correo y contraseña.
abstract interface class AuthRepository {
  /// Emite el usuario actual (o `null`) y cada cambio de sesión.
  Stream<AuthUser?> authStateChanges();

  /// Inicia sesión; lanza un `AuthFailure` si no es posible.
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Cierra la sesión activa; lanza un `AuthFailure` si no es posible.
  Future<void> signOut();
}
