import '../../../device_management/data/data_sources/string_key_value_store.dart';
import '../../domain/entities/pending_transfer.dart';
import '../../domain/repositories/pending_transfer_store.dart';
import '../models/pending_transfer_model.dart';

/// Guarda la operación pendiente bajo una clave por UID.
class PendingTransferStoreImpl implements PendingTransferStore {
  PendingTransferStoreImpl(this._store);

  final StringKeyValueStore _store;

  static String keyFor(String uid) => 'transfers.pending.$uid';

  @override
  Future<PendingTransfer?> read(String uid) async {
    final raw = await _store.read(keyFor(uid));
    return raw == null ? null : decodePendingTransfer(uid, raw);
  }

  @override
  Future<void> write(String uid, PendingTransfer transfer) =>
      _store.write(keyFor(uid), encodePendingTransfer(uid, transfer));

  @override
  Future<void> clear(String uid) => _store.remove(keyFor(uid));
}
