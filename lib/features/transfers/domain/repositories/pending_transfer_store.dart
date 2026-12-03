import '../entities/pending_transfer.dart';

/// Registro local de la operación pendiente, aislado por UID. Los métodos
/// lanzan si el almacenamiento falla.
abstract interface class PendingTransferStore {
  Future<PendingTransfer?> read(String uid);

  Future<void> write(String uid, PendingTransfer transfer);

  Future<void> clear(String uid);
}
