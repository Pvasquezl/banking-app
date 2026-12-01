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

/// Demasiados intentos; el servicio bloqueó temporalmente la operación.
final class TooManyRequestsFailure extends AuthFailure {
  const TooManyRequestsFailure();
}

/// Cualquier otro error no previsto.
final class UnknownAuthFailure extends AuthFailure {
  const UnknownAuthFailure();
}
