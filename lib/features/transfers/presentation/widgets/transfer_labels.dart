import '../../../../l10n/generated/app_localizations.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../domain/entities/transfer_result.dart';

String accountTypeLabel(AppLocalizations l10n, AccountType type) =>
    switch (type) {
      AccountType.card => l10n.accountTypeCard,
      AccountType.savings => l10n.accountTypeSavings,
      AccountType.monetary => l10n.accountTypeMonetary,
    };

/// Mensaje localizado; nunca incluye texto del backend.
String transferErrorMessage(AppLocalizations l10n, TransferError error) =>
    switch (error) {
      TransferError.insufficientFunds => l10n.transfersErrorInsufficientFunds,
      TransferError.sameAccount => l10n.transfersErrorSameAccount,
      TransferError.beneficiaryRequired =>
        l10n.transfersErrorBeneficiaryRequired,
      TransferError.requestIdConflict => l10n.transfersErrorRequestIdConflict,
      TransferError.notFound => l10n.transfersErrorNotFound,
      TransferError.invalidArgument => l10n.transfersErrorInvalidArgument,
      TransferError.preconditionFailed => l10n.transfersErrorPrecondition,
      TransferError.unauthenticated => l10n.transfersErrorUnauthenticated,
      TransferError.uncertain => l10n.transfersErrorUncertain,
    };

String addBeneficiaryErrorMessage(
  AppLocalizations l10n,
  AddBeneficiaryError error,
) => switch (error) {
  AddBeneficiaryError.unauthenticated => l10n.transfersAddUnauthenticated,
  AddBeneficiaryError.invalidAccountNumber =>
    l10n.transfersAccountNumberInvalid,
  AddBeneficiaryError.notFound => l10n.transfersAddNotFound,
  AddBeneficiaryError.notPossible => l10n.transfersAddNotPossible,
  AddBeneficiaryError.unavailable => l10n.transfersAddUnavailable,
  AddBeneficiaryError.unexpected => l10n.transfersAddUnexpected,
};
