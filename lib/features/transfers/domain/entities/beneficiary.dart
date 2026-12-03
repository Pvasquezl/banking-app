import '../../../accounts/domain/entities/account.dart';

/// Cuenta de otro cliente agregada como destino de transferencias.
class Beneficiary {
  const Beneficiary({
    required this.accountNumber,
    required this.accountNumberMasked,
    required this.holderName,
    required this.accountType,
    required this.currency,
    this.createdAt,
  });

  /// Diez dígitos; identificador de destino enviado a `createTransfer`.
  final String accountNumber;
  final String accountNumberMasked;
  final String holderName;
  final AccountType accountType;
  final String currency;

  /// Puede faltar mientras el servidor aún no resuelve la marca de tiempo.
  final DateTime? createdAt;
}
