/// Decide si la presentación de notificaciones está disponible.
///
/// Solo consulta: nunca solicita el permiso. La solicitud y su momento
/// pertenecen al flujo existente de Device Management.
abstract interface class NotificationPermissionGate {
  /// Whether la plataforma participa en notificaciones (Android en la v1).
  bool get isSupported;

  /// Whether el sistema permite mostrar notificaciones en este momento.
  Future<bool> canShow();
}
