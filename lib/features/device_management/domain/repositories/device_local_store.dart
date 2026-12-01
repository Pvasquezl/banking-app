import '../entities/pending_sign_out.dart';

/// Persistencia local del identificador de instalación y de la marca de logout.
///
/// Lanza `DeviceStorageFailure` ante cualquier fallo.
abstract interface class DeviceLocalStore {
  /// Devuelve el UUID persistido; si no existe, lo genera, lo persiste y lo
  /// relee antes de devolverlo. Nunca regenera si hay una marca de logout.
  Future<String> getOrCreateDeviceId();

  /// UUID persistido o `null` si nunca se creó. No genera nada.
  Future<String?> readDeviceId();

  Future<PendingSignOut?> readPendingSignOut();

  /// Persiste y relee la marca; solo completa si la lectura coincide.
  Future<void> writePendingSignOut(PendingSignOut mark);

  Future<void> clearPendingSignOut();
}
