import '../../domain/entities/device_failure.dart';
import '../../domain/entities/device_registration.dart';

/// Valida estrictamente las respuestas de las Callable (contrato v1.0).
///
/// Cualquier desviación lanza [DeviceInvalidResponse]: no se da por confirmada.
abstract final class DeviceResponseParser {
  static DeviceRegistration registration(Object? raw, String expectedDeviceId) {
    final map = _asMap(raw);
    final isPrimary = map['isPrimary'];
    final requires = map['requiresPrimaryConfirmation'];
    _expectSuccess(map, expectedDeviceId);
    // Las únicas combinaciones válidas son (true, false) y (false, true).
    if (isPrimary is! bool || requires is! bool || isPrimary == requires) {
      throw const DeviceInvalidResponse();
    }
    return DeviceRegistration(
      deviceId: expectedDeviceId,
      isPrimary: isPrimary,
      requiresPrimaryConfirmation: requires,
    );
  }

  static void setPrimary(Object? raw, String expectedDeviceId) {
    final map = _asMap(raw);
    _expectSuccess(map, expectedDeviceId);
    if (map['isPrimary'] != true) throw const DeviceInvalidResponse();
  }

  static void unregister(Object? raw) {
    if (_asMap(raw)['success'] != true) throw const DeviceInvalidResponse();
  }

  static Map<Object?, Object?> _asMap(Object? raw) =>
      raw is Map ? raw : throw const DeviceInvalidResponse();

  static void _expectSuccess(Map<Object?, Object?> map, String deviceId) {
    if (map['success'] != true || map['deviceId'] != deviceId) {
      throw const DeviceInvalidResponse();
    }
  }
}
