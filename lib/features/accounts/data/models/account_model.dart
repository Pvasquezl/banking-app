import '../../../../core/network/firestore_snapshot.dart';
import '../../domain/entities/account.dart';

/// Convierte un documento de Firestore en [Account]; `null` si es inválido o incompleto.
Account? accountFromDocument(RawDocument doc) {
  final data = doc.data;
  final type = _enumByName(AccountType.values, data['accountType']);
  final status = _enumByName(AccountStatus.values, data['status']);
  final name = _text(data['name']);
  final currency = _text(data['currency']);
  final masked = _text(data['accountNumberMasked']);
  final balance = data['balance'];
  final sortOrder = data['sortOrder'];
  if (type == null ||
      status == null ||
      name == null ||
      currency == null ||
      masked == null ||
      balance is! num ||
      !balance.isFinite ||
      sortOrder is! num ||
      !sortOrder.isFinite) {
    return null;
  }

  CardDetails? card;
  if (type == AccountType.card) {
    card = _cardFrom(data['card']);
    if (card == null) return null;
  }

  return Account(
    id: doc.id,
    type: type,
    name: name,
    currency: currency,
    balance: balance.toDouble(),
    maskedNumber: masked,
    status: status,
    isPrimary: data['isPrimary'] == true,
    sortOrder: sortOrder.toInt(),
    card: card,
    accountNumber: _accountNumber(data['accountNumber']),
  );
}

final _tenDigits = RegExp(r'^[0-9]{10}$');

String? _accountNumber(Object? value) =>
    value is String && _tenDigits.hasMatch(value) ? value : null;

CardDetails? _cardFrom(Object? raw) {
  if (raw is! Map) return null;
  final brand = _text(raw['brand']);
  final last4 = _text(raw['last4']);
  final holder = _text(raw['holderName']);
  if (brand == null || holder == null || last4 == null || last4.length != 4) {
    return null;
  }
  final month = raw['expiryMonth'];
  final year = raw['expiryYear'];
  final validMonth = month is num && month >= 1 && month <= 12;
  final validYear = year is num && year > 0;
  return CardDetails(
    brand: brand,
    last4: last4,
    holderName: holder,
    expiryMonth: validMonth && validYear ? month.toInt() : null,
    expiryYear: validMonth && validYear ? year.toInt() : null,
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
