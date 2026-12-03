import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../domain/entities/bank_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/use_cases/resolve_transaction_direction.dart';

/// Se sobrescribe en la raíz de composición (`main.dart`) con la implementación real.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) =>
      throw UnimplementedError('transactionRepositoryProvider no inicializado'),
);

List<Override> transactionsOverrides(TransactionRepository repository) => [
  transactionRepositoryProvider.overrideWithValue(repository),
];

/// Últimos movimientos del usuario [uid]; indexado por UID para no mezclar sesiones.
final recentTransactionsProvider = StreamProvider.autoDispose
    .family<TransactionsSnapshot, String>(
      (ref, uid) => ref.watch(transactionRepositoryProvider).watchRecent(uid),
      retry: (_, _) => null,
    );

final resolveTransactionDirectionProvider =
    Provider<ResolveTransactionDirection>(
      (ref) => const ResolveTransactionDirection(),
    );
