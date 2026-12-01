import '../entities/device_failure.dart';
import '../entities/device_registration.dart';
import '../entities/device_result.dart';
import '../entities/device_support.dart';
import '../repositories/device_local_store.dart';
import '../repositories/device_repository.dart';
import '../repositories/push_messaging.dart';

/// Registra o sincroniza la instalación (`registerOrCheckDevice`).
class RegisterDevice {
  const RegisterDevice({
    required this._support,
    required this._store,
    required this._push,
    required this._repository,
  });

  final DeviceSupportPolicy _support;
  final DeviceLocalStore _store;
  final PushMessaging _push;
  final DeviceRepository _repository;

  /// Registro de sesión: envía el token FCM si está disponible; si no, omite
  /// `fcmToken` (nunca `null` explícito) y el backend conserva el existente.
  Future<DeviceResult<DeviceRegistration>> call() => _run(_currentToken);

  /// Sincroniza un token renovado; el principal no cambia con un principal válido.
  Future<DeviceResult<DeviceRegistration>> withToken(String token) =>
      _run(() async => token.trim().isEmpty ? null : token);

  /// El permiso de notificaciones no interviene: el token FCM se obtiene aunque
  /// Android no pueda mostrar notificaciones.
  Future<String?> _currentToken() async {
    try {
      final token = await _push.getToken();
      return token == null || token.trim().isEmpty ? null : token;
    } on Object {
      // Sin token el dispositivo se registra igualmente.
      return null;
    }
  }

  Future<DeviceResult<DeviceRegistration>> _run(
    Future<String?> Function() tokenSource,
  ) async {
    final support = _support.resolve();
    if (support is! DeviceSupported) return const DeviceSkipped();
    try {
      if (await _store.readPendingSignOut() != null) {
        return const DeviceError(DeviceUnlinkPending());
      }
      final deviceId = await _store.getOrCreateDeviceId();
      final token = await tokenSource();
      final registration = await _repository.register(
        deviceId: deviceId,
        platform: support.platform.wireName,
        fcmToken: token,
      );
      return DeviceOk(registration);
    } on DeviceFailure catch (failure) {
      return DeviceError(failure);
    }
  }
}
