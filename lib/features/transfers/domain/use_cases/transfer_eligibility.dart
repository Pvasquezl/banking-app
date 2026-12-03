import '../../../accounts/domain/entities/account.dart';
import '../entities/beneficiary.dart';
import '../entities/transfer_destination.dart';

const _transferCurrency = 'GTQ';
const _transferTypes = {
  AccountType.monetary,
  AccountType.savings,
  AccountType.card,
};

/// Reglas de elegibilidad: solo cuentas activas en GTQ de tipo monetary,
/// savings o card; un destino además necesita un número completo válido.
class TransferEligibility {
  const TransferEligibility();

  bool _eligible(Account account) =>
      account.status == AccountStatus.active &&
      account.currency == _transferCurrency &&
      _transferTypes.contains(account.type);

  List<Account> sources(List<Account> accounts) => [
    for (final account in accounts)
      if (_eligible(account)) account,
  ];

  /// Cuentas propias elegibles con número válido, sin el origen.
  List<TransferDestination> ownDestinations(
    List<Account> accounts,
    String? sourceId,
  ) => [
    for (final account in accounts)
      if (_eligible(account) &&
          account.id != sourceId &&
          account.accountNumber != null)
        TransferDestination(
          accountNumber: account.accountNumber!,
          name: account.name,
          type: account.type,
          maskedNumber: account.maskedNumber,
          isOwn: true,
          balance: account.balance,
          currency: account.currency,
        ),
  ];

  /// Beneficiarios elegibles, sin duplicados por número y sin cuentas propias.
  List<TransferDestination> beneficiaryDestinations(
    List<Beneficiary> beneficiaries,
    Set<String> ownNumbers,
  ) {
    final seen = <String>{};
    return [
      for (final b in beneficiaries)
        if (b.currency == _transferCurrency &&
            _transferTypes.contains(b.accountType) &&
            !ownNumbers.contains(b.accountNumber) &&
            seen.add(b.accountNumber))
          TransferDestination(
            accountNumber: b.accountNumber,
            name: b.holderName,
            type: b.accountType,
            maskedNumber: b.accountNumberMasked,
            isOwn: false,
          ),
    ];
  }
}
