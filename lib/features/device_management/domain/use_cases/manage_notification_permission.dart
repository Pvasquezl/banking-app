import '../entities/device_failure.dart';
import '../entities/device_result.dart';
import '../entities/device_support.dart';
import '../repositories/push_messaging.dart';

/// Consulta y solicita el permiso de notificaciones del sistema.
///
/// Es independiente del registro del dispositivo y del token FCM, y nunca
/// modifica el dispositivo principal. En plataformas no soportadas devuelve
/// `DeviceSkipped` sin tocar el plugin.
class ManageNotificationPermission {
  const ManageNotificationPermission({
    required this._support,
    required this._push,
  });

  final DeviceSupportPolicy _support;
  final PushMessaging _push;

  Future<DeviceResult<PushPermission>> current() => _run(_push.permission);

  /// Muestra el aviso del sistema solo cuando el sistema lo permite; con el
  /// permiso denegado de forma permanente devuelve el estado sin preguntar.
  Future<DeviceResult<PushPermission>> request() =>
      _run(_push.requestPermission);

  Future<DeviceResult<PushPermission>> _run(
    Future<PushPermission> Function() operation,
  ) async {
    if (_support.resolve() is! DeviceSupported) return const DeviceSkipped();
    try {
      return DeviceOk(await operation());
    } on Object {
      return const DeviceError(DeviceUnknownFailure());
    }
  }
}
