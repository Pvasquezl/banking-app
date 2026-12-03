import '../entities/bank_transaction.dart';

export '../entities/bank_transaction.dart' show TransactionDirection;

/// Usa el sentido declarado por el backend cuando existe; si no, lo determina por
/// la relación entre origen, destino y las cuentas del usuario. Solo si ninguna
/// cuenta coincide recurre al tipo del movimiento.
class ResolveTransactionDirection {
  const ResolveTransactionDirection();

  TransactionDirection call(
    BankTransaction transaction,
    Set<String> ownAccountIds,
  ) {
    final declared = transaction.direction;
    if (declared != null) return declared;
    final fromOwn = ownAccountIds.contains(transaction.fromAccountId);
    final toOwn = ownAccountIds.contains(transaction.toAccountId);
    if (fromOwn && toOwn) return TransactionDirection.internal;
    if (fromOwn) return TransactionDirection.outgoing;
    if (toOwn) return TransactionDirection.incoming;
    return transaction.type == TransactionType.deposit
        ? TransactionDirection.incoming
        : TransactionDirection.outgoing;
  }
}
