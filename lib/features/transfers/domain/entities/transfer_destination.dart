import '../../../accounts/domain/entities/account.dart';

/// Destino seleccionable: una cuenta propia o un beneficiario.
class TransferDestination {
  const TransferDestination({
    required this.accountNumber,
    required this.name,
    required this.type,
    required this.maskedNumber,
    required this.isOwn,
    this.balance,
    this.currency,
  });

  final String accountNumber;
  final String name;
  final AccountType type;
  final String maskedNumber;
  final bool isOwn;

  /// Solo para cuentas propias.
  final double? balance;
  final String? currency;
}
