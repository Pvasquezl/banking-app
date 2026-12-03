import '../../../../core/network/firestore_snapshot.dart';
import '../../domain/entities/bank_transaction.dart';

/// Convierte un documento de Firestore en [BankTransaction]; `null` si es inválido.
BankTransaction? transactionFromDocument(RawDocument doc) {
  final data = doc.data;
  final type = _enumByName(TransactionType.values, data['type']);
  final status = _enumByName(TransactionStatus.values, data['status']);
  final description = _text(data['description']);
  final currency = _text(data['currency']);
  final amount = data['amount'];
  final createdAt = data['createdAt'];
  if (type == null ||
      status == null ||
      description == null ||
      currency == null ||
      amount is! num ||
      !amount.isFinite ||
      amount < 0 ||
      createdAt is! DateTime) {
    return null;
  }
  return BankTransaction(
    id: doc.id,
    type: type,
    status: status,
    amount: amount.toDouble(),
    currency: currency,
    description: description,
    createdAt: createdAt,
    category: _text(data['category']),
    fromAccountId: _text(data['fromAccountId']),
    toAccountId: _text(data['toAccountId']),
    merchantName: _text(data['merchantName']),
    transferId: _text(data['transferId']),
    direction: _enumByName(TransactionDirection.values, data['direction']),
  );
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

T? _enumByName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
