enum TransactionType { purchase, transfer, deposit, withdrawal, payment, fee }

enum TransactionStatus { pending, completed, failed, reversed }

/// Sentido de un movimiento desde la perspectiva del usuario.
enum TransactionDirection { incoming, outgoing, internal }

/// Un movimiento; una transferencia entre cuentas propias es un único documento.
class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.type,
    required this.status,
    required this.amount,
    required this.currency,
    required this.description,
    required this.createdAt,
    this.category,
    this.fromAccountId,
    this.toAccountId,
    this.merchantName,
    this.transferId,
    this.direction,
  });

  final String id;
  final TransactionType type;
  final TransactionStatus status;

  /// Siempre positivo; el sentido lo da `TransactionDirection`.
  final double amount;
  final String currency;
  final String description;
  final DateTime createdAt;
  final String? category;
  final String? fromAccountId;
  final String? toAccountId;
  final String? merchantName;

  /// Presente solo en movimientos creados por una transferencia.
  final String? transferId;

  /// Sentido declarado por el backend; `null` en movimientos anteriores.
  final TransactionDirection? direction;
}

/// Movimientos recibidos y si provienen de la caché local.
class TransactionsSnapshot {
  const TransactionsSnapshot({
    required this.transactions,
    this.isFromCache = false,
  });

  final List<BankTransaction> transactions;
  final bool isFromCache;
}
