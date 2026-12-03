import '../../domain/entities/bank_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../data_sources/transactions_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._dataSource);

  final TransactionsDataSource _dataSource;

  @override
  Stream<TransactionsSnapshot> watchRecent(String uid) =>
      _dataSource.watchRecent(uid).map((raw) {
        final transactions = [
          for (final doc in raw.documents) ?transactionFromDocument(doc),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return TransactionsSnapshot(
          transactions: transactions.take(recentTransactionsLimit).toList(),
          isFromCache: raw.isFromCache,
        );
      });
}
