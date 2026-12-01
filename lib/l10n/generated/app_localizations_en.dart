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
}
