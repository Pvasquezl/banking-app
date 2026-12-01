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
}
