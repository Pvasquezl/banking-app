import 'beneficiary.dart';

/// Errores de `createTransfer` independientes del idioma.
enum TransferError {
  insufficientFunds,
  sameAccount,
  beneficiaryRequired,
  requestIdConflict,
  notFound,
  invalidArgument,
  preconditionFailed,
  unauthenticated,

  /// Timeout, desconexión, error interno o respuesta inválida: el servidor pudo
  /// haber procesado la solicitud.
  uncertain;

  /// Si el servidor no rechazó la operación de forma inequívoca, se conserva el
  /// registro pendiente para reintentar con el mismo `requestId`.
  bool get keepsPending => switch (this) {
    TransferError.requestIdConflict ||
    TransferError.unauthenticated ||
    TransferError.uncertain => true,
    _ => false,
  };
}

/// Resultado de `createTransfer` según el contrato del backend.
sealed class TransferResult {
  const TransferResult();
}

final class TransferCompleted extends TransferResult {
  const TransferCompleted(this.transferId);

  final String transferId;
}

final class TransferFailed extends TransferResult {
  const TransferFailed(this.error);

  final TransferError error;
}

/// Errores de `addBeneficiary`; no hay razones específicas en `details.reason`.
enum AddBeneficiaryError {
  unauthenticated,
  invalidAccountNumber,
  notFound,
  notPossible,
  unavailable,
  unexpected,
}

sealed class AddBeneficiaryResult {
  const AddBeneficiaryResult();
}

final class BeneficiaryAdded extends AddBeneficiaryResult {
  const BeneficiaryAdded(this.beneficiary);

  final Beneficiary beneficiary;
}

final class AddBeneficiaryFailed extends AddBeneficiaryResult {
  const AddBeneficiaryFailed(this.error);

  final AddBeneficiaryError error;
}
