import '../entities/beneficiary.dart';
import '../entities/pending_transfer.dart';
import '../entities/transfer_result.dart';

/// Acceso a beneficiarios y a las operaciones de transferencia del backend.
abstract interface class TransferRepository {
  /// Beneficiarios de [uid], ordenados del más reciente al más antiguo.
  Stream<List<Beneficiary>> watchBeneficiaries(String uid);

  /// Nunca lanza: los fallos se devuelven como [AddBeneficiaryFailed].
  Future<AddBeneficiaryResult> addBeneficiary(String accountNumber);

  /// Nunca lanza: los fallos se devuelven como [TransferFailed].
  Future<TransferResult> createTransfer(PendingTransfer transfer);
}
