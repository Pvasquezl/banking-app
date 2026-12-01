/// Fallos de Device Management. Ninguno equivale a "no aplica".
sealed class DeviceFailure implements Exception {
  const DeviceFailure();
}

/// `unauthenticated`.
final class DeviceUnauthenticated extends DeviceFailure {
  const DeviceUnauthenticated();
}

/// `invalid-argument`.
final class DeviceInvalidArgument extends DeviceFailure {
  const DeviceInvalidArgument();
}

/// `failed-precondition` con `details.reason = DEVICE_ALREADY_ASSOCIATED`.
final class DeviceAlreadyAssociated extends DeviceFailure {
  const DeviceAlreadyAssociated();
}

/// `failed-precondition` sin razón definida (asociación inconsistente o dispositivo inactivo).
final class DevicePreconditionFailed extends DeviceFailure {
  const DevicePreconditionFailed();
}

/// `permission-denied`.
final class DevicePermissionDenied extends DeviceFailure {
  const DevicePermissionDenied();
}

/// `not-found`.
final class DeviceNotFound extends DeviceFailure {
  const DeviceNotFound();
}

/// `unavailable`: único fallo que admite un reintento manual controlado.
final class DeviceUnavailable extends DeviceFailure {
  const DeviceUnavailable();
}

/// `internal`.
final class DeviceInternal extends DeviceFailure {
  const DeviceInternal();
}

/// La respuesta del backend no cumple el contrato; no se da por confirmada.
final class DeviceInvalidResponse extends DeviceFailure {
  const DeviceInvalidResponse();
}

/// Fallo, corrupción o verificación fallida del almacenamiento local.
final class DeviceStorageFailure extends DeviceFailure {
  const DeviceStorageFailure(this.detail);

  final String detail;
}

/// Existe una desasociación pendiente que bloquea registro y cambio de principal.
final class DeviceUnlinkPending extends DeviceFailure {
  const DeviceUnlinkPending();
}

/// La operación pertenece a una cuenta distinta de la que originó la pendiente
/// o de la sesión actual; nunca se invoca el backend en ese caso.
final class DeviceAccountMismatch extends DeviceFailure {
  const DeviceAccountMismatch();
}

/// Cualquier otro error inesperado.
final class DeviceUnknownFailure extends DeviceFailure {
  const DeviceUnknownFailure();
}
