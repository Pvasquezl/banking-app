import '../entities/pending_transfer.dart';
import '../entities/transfer_result.dart';
import '../repositories/pending_transfer_store.dart';
import '../repositories/transfer_repository.dart';

/// Resultado de iniciar o reintentar una transferencia.
sealed class TransferSubmission {
  const TransferSubmission();
}

/// No se envió nada: el registro pendiente no pudo persistirse.
final class SubmissionNotSent extends TransferSubmission {
  const SubmissionNotSent();
}

/// El servidor confirmó la transferencia. [cleanupPending] indica que el
/// registro local no pudo limpiarse y sigue protegiendo el `requestId`.
final class SubmissionCompleted extends TransferSubmission {
  const SubmissionCompleted(this.transferId, {this.cleanupPending = false});

  final String transferId;
  final bool cleanupPending;
}

/// Rechazo inequívoco del servidor.
final class SubmissionRejected extends TransferSubmission {
  const SubmissionRejected(this.error, {this.cleanupPending = false});

  final TransferError error;
  final bool cleanupPending;
}

/// Resultado incierto, conflicto o pérdida de sesión: el registro se conserva.
final class SubmissionPending extends TransferSubmission {
  const SubmissionPending(this.pending, this.error);

  final PendingTransfer pending;
  final TransferError error;
}

/// Persiste la operación antes de enviarla y decide si el registro se conserva
/// según el resultado, garantizando un único `requestId` por operación.
class SubmitTransfer {
  SubmitTransfer(this._repository, this._store, this._generateId);

  final TransferRepository _repository;
  final PendingTransferStore _store;
  final String Function() _generateId;

  /// Crea la operación con un `requestId` nuevo y la envía.
  Future<TransferSubmission> start({
    required String uid,
    required String sourceAccountId,
    required String destinationAccountNumber,
    required int amountCents,
    required String description,
    required bool Function() isSessionCurrent,
  }) async {
    final pending = PendingTransfer(
      requestId: _generateId(),
      sourceAccountId: sourceAccountId,
      destinationAccountNumber: destinationAccountNumber,
      amountCents: amountCents,
      description: description,
    );
    try {
      await _store.write(uid, pending);
    } on Object {
      return const SubmissionNotSent();
    }
    return _send(uid, pending, isSessionCurrent);
  }

  /// Reenvía exactamente el mismo payload y `requestId`.
  Future<TransferSubmission> retry({
    required String uid,
    required PendingTransfer pending,
    required bool Function() isSessionCurrent,
  }) {
    if (pending.requiresReview) {
      return Future.value(
        SubmissionPending(pending, TransferError.requestIdConflict),
      );
    }
    return _send(uid, pending, isSessionCurrent);
  }

  Future<TransferSubmission> _send(
    String uid,
    PendingTransfer pending,
    bool Function() isSessionCurrent,
  ) async {
    if (!isSessionCurrent()) {
      return SubmissionPending(pending, TransferError.unauthenticated);
    }
    final result = await _repository.createTransfer(pending);
    switch (result) {
      case TransferCompleted(:final transferId):
        final cleaned = await _clear(uid);
        return SubmissionCompleted(transferId, cleanupPending: !cleaned);
      case TransferFailed(:final error) when error.keepsPending:
        var kept = pending;
        if (error == TransferError.requestIdConflict) {
          kept = pending.markForReview();
          try {
            await _store.write(uid, kept);
          } on Object {
            // El registro original sigue protegiendo el requestId.
          }
        }
        return SubmissionPending(kept, error);
      case TransferFailed(:final error):
        final cleaned = await _clear(uid);
        return SubmissionRejected(error, cleanupPending: !cleaned);
    }
  }

  Future<bool> _clear(String uid) async {
    try {
      await _store.clear(uid);
      return true;
    } on Object {
      return false;
    }
  }
}
