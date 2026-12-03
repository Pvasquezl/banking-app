import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/pending_transfer.dart';
import '../../domain/entities/transfer_result.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../data_sources/beneficiaries_data_source.dart';
import '../data_sources/transfers_functions_data_source.dart';
import '../models/beneficiary_model.dart';

/// Implementa [TransferRepository] con Firestore (lectura) y Callable Functions.
class TransferRepositoryImpl implements TransferRepository {
  TransferRepositoryImpl(this._functions, this._beneficiaries);

  final TransfersFunctionsDataSource _functions;
  final BeneficiariesDataSource _beneficiaries;

  @override
  Stream<List<Beneficiary>> watchBeneficiaries(String uid) =>
      _beneficiaries.watch(uid).map((snapshot) {
        final list = [
          for (final doc in snapshot.documents) ?beneficiaryFromDocument(doc),
        ];
        // Sin `createdAt` (escritura aún sin resolver) se considera el más reciente.
        final newest = DateTime.utc(9999);
        list.sort((a, b) {
          final byDate = (b.createdAt ?? newest).compareTo(
            a.createdAt ?? newest,
          );
          return byDate != 0 ? byDate : a.holderName.compareTo(b.holderName);
        });
        return list;
      });

  @override
  Future<AddBeneficiaryResult> addBeneficiary(String accountNumber) async {
    try {
      final body = await _functions.addBeneficiary(accountNumber);
      if (body is Map && body['success'] == true) {
        final raw = body['beneficiary'];
        final beneficiary = raw is Map ? beneficiaryFromMap(raw) : null;
        if (beneficiary != null && beneficiary.accountNumber == accountNumber) {
          return BeneficiaryAdded(beneficiary);
        }
      }
      return const AddBeneficiaryFailed(AddBeneficiaryError.unexpected);
    } on CallableError catch (e) {
      return AddBeneficiaryFailed(switch (e.code) {
        'unauthenticated' => AddBeneficiaryError.unauthenticated,
        'invalid-argument' => AddBeneficiaryError.invalidAccountNumber,
        'not-found' => AddBeneficiaryError.notFound,
        'failed-precondition' => AddBeneficiaryError.notPossible,
        'unavailable' || 'deadline-exceeded' => AddBeneficiaryError.unavailable,
        _ => AddBeneficiaryError.unexpected,
      });
    }
  }

  @override
  Future<TransferResult> createTransfer(PendingTransfer transfer) async {
    try {
      final body = await _functions.createTransfer(
        sourceAccountId: transfer.sourceAccountId,
        destinationAccountNumber: transfer.destinationAccountNumber,
        amountCents: transfer.amountCents,
        description: transfer.description,
        requestId: transfer.requestId,
      );
      return _parse(body, transfer);
    } on CallableError catch (e) {
      return TransferFailed(_mapError(e));
    }
  }

  /// Un éxito solo se confirma si la respuesta cumple el contrato.
  TransferResult _parse(Object? body, PendingTransfer transfer) {
    if (body is Map &&
        body['success'] == true &&
        body['status'] == 'completed' &&
        body['currency'] == 'GTQ') {
      final id = body['transferId'];
      final amount = body['amount'];
      if (id is String &&
          id.isNotEmpty &&
          amount is num &&
          amount.isFinite &&
          (amount * 100).round() == transfer.amountCents) {
        return TransferCompleted(id);
      }
    }
    return const TransferFailed(TransferError.uncertain);
  }

  TransferError _mapError(CallableError e) => switch (e.code) {
    'unauthenticated' => TransferError.unauthenticated,
    'invalid-argument' => TransferError.invalidArgument,
    'not-found' => TransferError.notFound,
    'failed-precondition' => switch (e.reason) {
      'INSUFFICIENT_FUNDS' => TransferError.insufficientFunds,
      'SAME_ACCOUNT' => TransferError.sameAccount,
      'BENEFICIARY_REQUIRED' => TransferError.beneficiaryRequired,
      'REQUEST_ID_CONFLICT' => TransferError.requestIdConflict,
      _ => TransferError.preconditionFailed,
    },
    _ => TransferError.uncertain,
  };
}
