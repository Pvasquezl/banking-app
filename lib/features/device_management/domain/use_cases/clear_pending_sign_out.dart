import '../entities/device_failure.dart';
import '../entities/device_result.dart';
import '../entities/pending_sign_out.dart';
import '../repositories/device_local_store.dart';

/// Elimina la marca `authSignOutPending` cuando Firebase Auth ya no tiene sesión.
///
/// Nunca elimina `unregisterPending`: esa fase no está completada.
class ClearPendingSignOut {
  const ClearPendingSignOut(this._store);

  final DeviceLocalStore _store;

  Future<DeviceResult<void>> call() async {
    try {
      final mark = await _store.readPendingSignOut();
      if (mark?.phase == SignOutPhase.authSignOutPending) {
        await _store.clearPendingSignOut();
      }
      return const DeviceOk(null);
    } on DeviceFailure catch (failure) {
      return DeviceError(failure);
    }
  }
}
