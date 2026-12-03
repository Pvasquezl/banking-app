/// Tipo de cuenta; una tarjeta es una cuenta independiente.
enum AccountType { card, savings, monetary }

enum AccountStatus { active, inactive, blocked }

/// Datos no sensibles de una tarjeta (nunca PAN completo, CVV ni PIN).
class CardDetails {
  const CardDetails({
    required this.brand,
    required this.last4,
    required this.holderName,
    this.expiryMonth,
    this.expiryYear,
  });

  final String brand;
  final String last4;
  final String holderName;
  final int? expiryMonth;
  final int? expiryYear;
}

class Account {
  const Account({
    required this.id,
    required this.type,
    required this.name,
    required this.currency,
    required this.balance,
    required this.maskedNumber,
    required this.status,
    required this.isPrimary,
    required this.sortOrder,
    this.card,
    this.accountNumber,
  });

  final String id;
  final AccountType type;
  final String name;
  final String currency;
  final double balance;
  final String maskedNumber;
  final AccountStatus status;
  final bool isPrimary;
  final int sortOrder;

  /// Presente únicamente cuando [type] es [AccountType.card].
  final CardDetails? card;

  /// Número completo de diez dígitos; `null` en documentos antiguos o inválidos.
  /// Es el identificador de destino de las transferencias y nunca se deriva de
  /// [maskedNumber].
  final String? accountNumber;
}

/// Cuentas recibidas y si provienen de la caché local (sin confirmar con el servidor).
class AccountsSnapshot {
  const AccountsSnapshot({required this.accounts, this.isFromCache = false});

  final List<Account> accounts;
  final bool isFromCache;
}
