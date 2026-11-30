/// Fallos de autenticación que la aplicación sabe interpretar.
sealed class AuthFailure implements Exception {
  const AuthFailure();
}

/// Correo o contraseña incorrectos, o cuenta inexistente.
final class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure();
}

/// No fue posible comunicarse con el servicio de autenticación.
final class NetworkFailure extends AuthFailure {
  const NetworkFailure();
}

/// La cuenta fue deshabilitada.
final class UserDisabledFailure extends AuthFailure {
  const UserDisabledFailure();
}

/// Cualquier otro error no previsto.
final class UnknownAuthFailure extends AuthFailure {
  const UnknownAuthFailure();
}
