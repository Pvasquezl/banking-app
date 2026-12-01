// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Banking App';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get sessionRestoring => 'Restaurando sesión';

  @override
  String get loginWelcome => 'Bienvenido';

  @override
  String get loginEmailLabel => 'Correo electrónico';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginShowPassword => 'Mostrar contraseña';

  @override
  String get loginHidePassword => 'Ocultar contraseña';

  @override
  String get loginSubmit => 'Iniciar sesión';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get loginEmailRequired => 'Ingresa tu correo electrónico';

  @override
  String get loginPasswordRequired => 'Ingresa tu contraseña';

  @override
  String get loginEmailInvalid => 'Ingresa un correo electrónico válido';

  @override
  String get loginInvalidCredentials =>
      'El correo o la contraseña no son válidos.';

  @override
  String get loginUserDisabled => 'No puedes acceder con esta cuenta.';

  @override
  String get loginNetworkError =>
      'No fue posible completar la operación. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get loginUnknownError =>
      'Ocurrió un error inesperado. Inténtalo de nuevo más tarde.';

  @override
  String get loginTooManyRequests =>
      'Demasiados intentos. Inténtalo de nuevo más tarde.';

  @override
  String get homeWelcome => 'Pantalla principal';

  @override
  String get homeSignOut => 'Cerrar sesión';

  @override
  String get homeSignOutError =>
      'No fue posible cerrar la sesión. Inténtalo de nuevo.';
}
