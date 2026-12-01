/// Resultado confirmado de `registerOrCheckDevice`.
class DeviceRegistration {
  const DeviceRegistration({
    required this.deviceId,
    required this.isPrimary,
    required this.requiresPrimaryConfirmation,
  });

  final String deviceId;
  final bool isPrimary;

  /// Otro dispositivo es principal: hace falta consentimiento del usuario
  /// antes de llamar a `setPrimaryDevice`.
  final bool requiresPrimaryConfirmation;
}
