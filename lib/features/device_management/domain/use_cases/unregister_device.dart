import '../entities/device_failure.dart';
import '../entities/device_result.dart';
import '../entities/device_support.dart';
import '../entities/pending_sign_out.dart';
import '../repositories/device_local_store.dart';
import '../repositories/device_repository.dart';

/// Desasocia el dispositivo de [uid] antes del cierre de Firebase Auth.
///
/// Orden: marca `unregisterPending` (persistida y releída) → `unregisterDevice`
/// → marca `authSignOutPending`. Ninguna marca se elimina aquí.
class UnregisterDevice {
  const UnregisterDevice({
    required this._support,
    required this._store,
    required this._repository,
  });

  final DeviceSupportPolicy _support;
  final DeviceLocalStore _store;
  final DeviceRepository _repository;

  Future<DeviceResult<void>> call(String uid) async {
    if (_support.resolve() is! DeviceSupported) return const DeviceSkipped();
    try {
      final mark = await _store.readPendingSignOut();
      if (mark != null && mark.uid != uid) {
        // Nunca se desasocia con una cuenta distinta de la que originó la marca.
        return const DeviceError(DeviceAccountMismatch());
      }
      if (mark?.phase == SignOutPhase.authSignOutPending) {
        // Ya desasociado: solo falta Firebase Auth.
        return const DeviceOk(null);
      }

      final deviceId = await _store.readDeviceId();
      if (deviceId == null) {
        if (mark != null) {
          return const DeviceError(
            DeviceStorageFailure(
              'Falta el identificador con una marca pendiente.',
            ),
          );
        }
        // Nunca se registró en esta instalación: no hay nada que desasociar.
        return const DeviceOk(null);
      }

      if (mark == null) {
        await _store.writePendingSignOut(
          PendingSignOut(uid: uid, phase: SignOutPhase.unregisterPending),
        );
      }
      await _repository.unregister(deviceId);
      await _store.writePendingSignOut(
        PendingSignOut(uid: uid, phase: SignOutPhase.authSignOutPending),
      );
      return const DeviceOk(null);
    } on DeviceFailure catch (failure) {
      return DeviceError(failure);
    }
  }
}
