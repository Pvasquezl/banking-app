// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Banking App';

  @override
  String get commonLoading => 'Loading';

  @override
  String get sessionRestoring => 'Restoring session';

  @override
  String get loginWelcome => 'Welcome';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String get loginEmailRequired => 'Enter your email';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginEmailInvalid => 'Enter a valid email address';

  @override
  String get loginInvalidCredentials => 'The email or password is not valid.';

  @override
  String get loginUserDisabled => 'You cannot sign in with this account.';

  @override
  String get loginNetworkError =>
      'The operation could not be completed. Check your connection and try again.';

  @override
  String get loginUnknownError =>
      'An unexpected error occurred. Please try again later.';

  @override
  String get loginTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get homeWelcome => 'Home';

  @override
  String get homeSignOut => 'Sign out';

  @override
  String get homeSignOutError => 'Could not sign out. Please try again.';

  @override
  String get homeSignOutUnlinkPending =>
      'This device could not be unlinked, so you are still signed in. Please try again.';

  @override
  String get homeSignOutAuthPending =>
      'This device was already unlinked, but signing out is still pending. Please try again.';

  @override
  String get loginBlockedPendingUnlink =>
      'This device has a pending unlink from another account. Sign in with that account to complete it.';

  @override
  String get deviceRegistering => 'Registering this device';

  @override
  String get deviceSettingPrimary => 'Changing the primary device';

  @override
  String get devicePrimaryStatus =>
      'This device is the primary one for receiving notifications.';

  @override
  String get deviceSecondaryStatus => 'This device is secondary.';

  @override
  String get deviceRetry => 'Retry';

  @override
  String get deviceSetPrimaryError => 'Could not change the primary device.';

  @override
  String get deviceErrorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get deviceErrorStorage => 'Could not access this device\'s storage.';

  @override
  String get deviceErrorUnlinkPending =>
      'This device has a pending unlink. Sign out to complete it.';

  @override
  String get deviceErrorAccountMismatch =>
      'This operation belongs to another account.';

  @override
  String get deviceErrorGeneric =>
      'Could not register this device. Please try again later.';

  @override
  String get devicePrimaryDialogTitle => 'Use this device as primary?';

  @override
  String get devicePrimaryDialogBody =>
      'Another device is already the primary one. If you continue, this device becomes the primary one and receives the notifications.';

  @override
  String get devicePrimaryDialogConfirm => 'Make primary';

  @override
  String get devicePrimaryDialogDecline => 'Keep as secondary';

  @override
  String get notificationsDialogTitle => 'Turn on notifications';

  @override
  String get notificationsDialogBody =>
      'Security and activity notifications for your account are delivered to your primary device. So that this device can show them, Android will ask for permission next.';

  @override
  String get notificationsDialogLater => 'Not now';

  @override
  String get notificationsDialogContinue => 'Continue';

  @override
  String get notificationsDisabled =>
      'Notifications are turned off on this device.';

  @override
  String get notificationsDisabledPrimary =>
      'This is your primary device, but its notifications are turned off: it will not show your account alerts until you turn them on.';

  @override
  String get notificationsEnable => 'Ask for permission again';

  @override
  String get notificationsSettingsHelp =>
      'To turn them on, open Android Settings, go to Apps, select this app, open Notifications and allow them.';

  @override
  String get homeGreeting => 'Welcome back,';

  @override
  String get homeUserFallback => 'User';

  @override
  String homeProfileAvatarLabel(String name) {
    return 'Profile picture of $name';
  }

  @override
  String get homeAccountsTitle => 'Accounts';

  @override
  String get homeTransactionsTitle => 'Transactions';

  @override
  String get homeActionSend => 'Send';

  @override
  String get homeActionReceive => 'Receive';

  @override
  String get homeActionMovements => 'Movements';

  @override
  String get homeRetry => 'Retry';

  @override
  String get homeOfflineData =>
      'Showing data saved on this device; it may be out of date.';

  @override
  String get homeAccountsEmptyTitle => 'You have no active accounts yet';

  @override
  String get homeAccountsEmptyBody => 'Your active accounts will appear here.';

  @override
  String get homeAccountsError => 'We could not load your accounts.';

  @override
  String get homeTransactionsEmpty => 'There are no recent transactions yet.';

  @override
  String get homeTransactionsError => 'We could not load your transactions.';

  @override
  String homeCarouselPosition(int current, int total) {
    return 'Item $current of $total';
  }

  @override
  String get accountTypeCard => 'Card';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get accountTypeMonetary => 'Checking';

  @override
  String get accountStatusActive => 'Active';

  @override
  String get accountStatusInactive => 'Inactive';

  @override
  String get accountStatusBlocked => 'Blocked';

  @override
  String get cardHolderLabel => 'Card holder';

  @override
  String get cardExpiryLabel => 'Expires';

  @override
  String cardLast4(String last4) {
    return '•••• $last4';
  }

  @override
  String cardSemantics(String brand, String last4, String balance) {
    return '$brand card ending in $last4, $balance';
  }

  @override
  String get transactionStatusPending => 'Pending';

  @override
  String get transactionStatusFailed => 'Failed';

  @override
  String get transactionStatusReversed => 'Reversed';

  @override
  String get transactionIncoming => 'Incoming';

  @override
  String get transactionOutgoing => 'Outgoing';

  @override
  String get transactionInternal => 'Between your accounts';

  @override
  String get transfersTitle => 'Transfer';

  @override
  String get transfersSourceLabel => 'Source account';

  @override
  String get transfersDestinationLabel => 'Destination account';

  @override
  String get transfersSelectSource => 'Select the source account';

  @override
  String get transfersSelectDestination => 'Select the destination';

  @override
  String transfersAvailableBalance(String amount) {
    return 'Available balance: $amount';
  }

  @override
  String transfersAccountSubtitle(String type, String masked) {
    return '$type · $masked';
  }

  @override
  String get transfersOwnAccounts => 'My accounts';

  @override
  String get transfersBeneficiaries => 'Beneficiaries';

  @override
  String get transfersAddAccount => 'Add account';

  @override
  String get transfersNoDestinations =>
      'There are no destination accounts available.';

  @override
  String get transfersNoSources =>
      'You have no active GTQ accounts available to transfer from.';

  @override
  String get transfersBeneficiariesError =>
      'We could not load your beneficiaries.';

  @override
  String get transfersAmountLabel => 'Amount (GTQ)';

  @override
  String get transfersAmountInvalid =>
      'Enter an amount greater than zero with at most two decimals.';

  @override
  String get transfersDescriptionLabel => 'Description';

  @override
  String get transfersDescriptionInvalid =>
      'Enter a description of 1 to 150 characters.';

  @override
  String get transfersSubmit => 'Transfer';

  @override
  String get transfersSubmitting => 'Sending transfer';

  @override
  String get transfersConfirmTitle => 'Confirm transfer';

  @override
  String get transfersConfirmFrom => 'From';

  @override
  String get transfersConfirmTo => 'To';

  @override
  String get transfersConfirmAmount => 'Amount';

  @override
  String get transfersConfirmDescription => 'Description';

  @override
  String get transfersConfirmAction => 'Confirm';

  @override
  String get transfersCancel => 'Cancel';

  @override
  String get transfersSuccess => 'Transfer completed successfully.';

  @override
  String get transfersAddTitle => 'Add account';

  @override
  String get transfersAccountNumberLabel => 'Account number';

  @override
  String get transfersAccountNumberInvalid =>
      'Enter a 10-digit account number.';

  @override
  String get transfersAddAction => 'Add';

  @override
  String get transfersAddUnauthenticated =>
      'Your session is not valid. Sign in again.';

  @override
  String get transfersAddNotFound =>
      'We could not find an available account with that number.';

  @override
  String get transfersAddNotPossible => 'The account could not be added.';

  @override
  String get transfersAddUnavailable =>
      'The service is unavailable. Try again.';

  @override
  String get transfersAddUnexpected =>
      'The account could not be added. Try again.';

  @override
  String get transfersErrorInsufficientFunds =>
      'Insufficient funds for this transfer.';

  @override
  String get transfersErrorSameAccount =>
      'The source and destination cannot be the same account.';

  @override
  String get transfersErrorBeneficiaryRequired =>
      'Add this account as a beneficiary before transferring.';

  @override
  String get transfersErrorRequestIdConflict =>
      'This operation needs review and cannot be retried. You cannot start another transfer until it is resolved.';

  @override
  String get transfersErrorNotFound =>
      'We could not find the source or destination account.';

  @override
  String get transfersErrorInvalidArgument => 'The transfer data is not valid.';

  @override
  String get transfersErrorPrecondition =>
      'The transfer could not be completed.';

  @override
  String get transfersErrorUnauthenticated =>
      'Your session is not valid. Your pending operation is kept.';

  @override
  String get transfersErrorUncertain =>
      'We could not confirm the result of the transfer. You can retry the same operation without duplicating it.';

  @override
  String get transfersErrorNotSent =>
      'The transfer was not sent because it could not be saved on this device. Try again.';

  @override
  String get transfersPendingTitle => 'Pending transfer';

  @override
  String transfersPendingBody(String amount) {
    return 'You have a pending transfer for $amount. Retry to confirm its result; you cannot start another until then.';
  }

  @override
  String get transfersPendingLoadError =>
      'We could not check your pending operations. Try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navProfile => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileLoadError => 'We could not load your profile.';

  @override
  String get profileDeviceTitle => 'Device';

  @override
  String get assistantTitle => 'Financial assistant';

  @override
  String get assistantNewChat => 'New conversation';

  @override
  String get assistantNewChatTitle => 'Start a new conversation?';

  @override
  String get assistantNewChatBody =>
      'The current conversation will be cleared. If a reply is in progress, it will be ignored.';

  @override
  String get assistantNewChatConfirm => 'Start';

  @override
  String get assistantNewChatCancel => 'Cancel';

  @override
  String get assistantWelcomeTitle => 'Hi, I\'m your financial assistant';

  @override
  String get assistantWelcomeBody =>
      'I can look up your accounts and balances, and help you learn about financial education. I can\'t perform operations.';

  @override
  String get assistantSuggestionBalance => 'How much money do I have?';

  @override
  String get assistantSuggestionAccounts => 'Show me my active accounts.';

  @override
  String get assistantSuggestionSavedAmount => 'How much do I have in savings?';

  @override
  String get assistantSuggestionSaveMore => 'How can I save more money?';

  @override
  String get assistantInputHint => 'Type your question';

  @override
  String get assistantSend => 'Send message';

  @override
  String assistantCharacterCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get assistantThinking => 'The assistant is typing';

  @override
  String get assistantDisclaimer =>
      'AI can make mistakes. Verify important information.';

  @override
  String get assistantYou => 'You';

  @override
  String get assistantName => 'Assistant';

  @override
  String get assistantNotSent => 'Not sent';

  @override
  String get assistantRetry => 'Retry';

  @override
  String get assistantDiscard => 'Discard message';

  @override
  String get assistantErrorUnauthenticated =>
      'Your session is not valid. Sign in again.';

  @override
  String get assistantErrorInvalidArgument =>
      'We could not process your message. Discard it and try another one.';

  @override
  String get assistantErrorResourceExhausted =>
      'There are too many requests right now. Try again later.';

  @override
  String get assistantErrorUnavailable =>
      'The assistant is not available right now. Try again.';

  @override
  String get assistantErrorDeadlineExceeded =>
      'The assistant took too long to respond. Try again.';

  @override
  String get assistantErrorInternal =>
      'An unexpected error occurred. Try again.';

  @override
  String get assistantErrorNetwork =>
      'We could not reach the server. Check your connection and try again.';

  @override
  String get assistantErrorInvalidResponse =>
      'We received an invalid response. Try again.';

  @override
  String get assistantSummaryTitle => 'Summary of the accounts consulted';

  @override
  String get assistantSummaryTotalsTitle => 'Total by currency';

  @override
  String get assistantSummaryAccountsTitle => 'Included accounts';

  @override
  String get assistantSummaryNote =>
      'Information consulted at the time of the reply.';

  @override
  String get assistantSummaryEmpty => 'No accounts match the query.';

  @override
  String get assistantAccountListTitle => 'Accounts consulted';

  @override
  String get assistantAccountListEmpty => 'No accounts match the query.';

  @override
  String get assistantPrimaryAccount => 'Primary account';

  @override
  String get assistantAccountBalance => 'Balance';
}
