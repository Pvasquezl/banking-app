import '../entities/device_failure.dart';
import '../entities/device_support.dart';
import '../entities/pending_sign_out.dart';
import '../repositories/device_local_store.dart';

/// Decide si [uid] puede usar esta instalación tras autenticarse.
///
/// Se bloquea a una cuenta distinta mientras exista una desasociación pendiente
/// (`unregisterPending`) de otra. Ante un fallo de almacenamiento se bloquea.
class CheckSignInAllowed {
  const CheckSignInAllowed({required this._support, required this._store});

  final DeviceSupportPolicy _support;
  final DeviceLocalStore _store;

  Future<bool> call(String uid) async {
    if (_support.resolve() is! DeviceSupported) return true;
    try {
      final mark = await _store.readPendingSignOut();
      if (mark == null || mark.uid == uid) return true;
      if (mark.phase == SignOutPhase.unregisterPending) return false;
      // El dispositivo ya estaba desasociado y Auth se cerró: la marca es obsoleta.
      await _store.clearPendingSignOut();
      return true;
    } on DeviceFailure {
      return false;
    }
  }
}
