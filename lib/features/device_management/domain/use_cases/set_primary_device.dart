import '../entities/device_failure.dart';
import '../entities/device_result.dart';
import '../entities/device_support.dart';
import '../repositories/device_local_store.dart';
import '../repositories/device_repository.dart';

/// Convierte este dispositivo en principal (`setPrimaryDevice`).
///
/// El consentimiento del usuario se obtiene antes, en Presentation.
class SetPrimaryDevice {
  const SetPrimaryDevice({
    required this._support,
    required this._store,
    required this._repository,
  });

  final DeviceSupportPolicy _support;
  final DeviceLocalStore _store;
  final DeviceRepository _repository;

  Future<DeviceResult<void>> call() async {
    if (_support.resolve() is! DeviceSupported) return const DeviceSkipped();
    try {
      if (await _store.readPendingSignOut() != null) {
        return const DeviceError(DeviceUnlinkPending());
      }
      final deviceId = await _store.readDeviceId();
      if (deviceId == null) {
        return const DeviceError(
          DeviceStorageFailure('El dispositivo aún no está registrado.'),
        );
      }
      await _repository.setPrimary(deviceId);
      return const DeviceOk(null);
    } on DeviceFailure catch (failure) {
      return DeviceError(failure);
    }
  }
}
