import '../entities/device_registration.dart';

/// Contrato de las tres operaciones del backend (v1.0).
///
/// Todas lanzan un `DeviceFailure` ante cualquier fallo.
abstract interface class DeviceRepository {
  /// `registerOrCheckDevice`. [fcmToken] se omite del payload cuando es `null`.
  Future<DeviceRegistration> register({
    required String deviceId,
    required String platform,
    String? fcmToken,
  });

  /// `setPrimaryDevice`; solo se llama tras el consentimiento del usuario.
  Future<void> setPrimary(String deviceId);

  /// `unregisterDevice`; debe llamarse con la identidad anterior aún autenticada.
  Future<void> unregister(String deviceId);
}
