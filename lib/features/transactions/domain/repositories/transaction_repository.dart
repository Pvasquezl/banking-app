import '../entities/bank_transaction.dart';

abstract interface class TransactionRepository {
  /// Últimos [recentTransactionsLimit] movimientos de [uid], del más reciente al más antiguo.
  Stream<TransactionsSnapshot> watchRecent(String uid);
}

/// Cantidad de movimientos recientes que muestra el Home.
const recentTransactionsLimit = 5;
