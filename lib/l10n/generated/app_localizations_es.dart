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

  @override
  String get homeSignOutUnlinkPending =>
      'No se pudo desasociar este dispositivo, por lo que la sesión sigue abierta. Inténtalo de nuevo.';

  @override
  String get homeSignOutAuthPending =>
      'Este dispositivo ya fue desasociado, pero falta cerrar la sesión. Inténtalo de nuevo.';

  @override
  String get loginBlockedPendingUnlink =>
      'Este dispositivo tiene una desasociación pendiente de otra cuenta. Inicia sesión con esa cuenta para completarla.';

  @override
  String get deviceRegistering => 'Registrando este dispositivo';

  @override
  String get deviceSettingPrimary => 'Cambiando el dispositivo principal';

  @override
  String get devicePrimaryStatus =>
      'Este dispositivo es el principal para recibir notificaciones.';

  @override
  String get deviceSecondaryStatus => 'Este dispositivo es secundario.';

  @override
  String get deviceRetry => 'Reintentar';

  @override
  String get deviceSetPrimaryError =>
      'No fue posible cambiar el dispositivo principal.';

  @override
  String get deviceErrorNetwork =>
      'No fue posible comunicarse con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get deviceErrorStorage =>
      'No fue posible acceder al almacenamiento de este dispositivo.';

  @override
  String get deviceErrorUnlinkPending =>
      'Hay una desasociación pendiente de este dispositivo. Cierra la sesión para completarla.';

  @override
  String get deviceErrorAccountMismatch =>
      'Esta operación pertenece a otra cuenta.';

  @override
  String get deviceErrorGeneric =>
      'No fue posible registrar este dispositivo. Inténtalo de nuevo más tarde.';

  @override
  String get devicePrimaryDialogTitle =>
      '¿Usar este dispositivo como principal?';

  @override
  String get devicePrimaryDialogBody =>
      'Ya existe otro dispositivo principal. Si continúas, este dispositivo pasará a ser el principal y recibirá las notificaciones.';

  @override
  String get devicePrimaryDialogConfirm => 'Convertir en principal';

  @override
  String get devicePrimaryDialogDecline => 'Mantener como secundario';

  @override
  String get notificationsDialogTitle => 'Activar notificaciones';

  @override
  String get notificationsDialogBody =>
      'Las notificaciones de seguridad y actividad de tu cuenta se recibirán en tu dispositivo principal. Para que este dispositivo pueda mostrarlas, Android te pedirá permiso a continuación.';

  @override
  String get notificationsDialogLater => 'Ahora no';

  @override
  String get notificationsDialogContinue => 'Continuar';

  @override
  String get notificationsDisabled =>
      'Las notificaciones están desactivadas en este dispositivo.';

  @override
  String get notificationsDisabledPrimary =>
      'Este es tu dispositivo principal, pero tiene las notificaciones desactivadas: no mostrará las alertas de tu cuenta hasta que las actives.';

  @override
  String get notificationsEnable => 'Solicitar permiso de nuevo';

  @override
  String get notificationsSettingsHelp =>
      'Para activarlas, abre Ajustes de Android, entra en Aplicaciones, selecciona esta aplicación, abre Notificaciones y permítelas.';

  @override
  String get homeGreeting => 'Bienvenido de nuevo,';

  @override
  String get homeUserFallback => 'Usuario';

  @override
  String homeProfileAvatarLabel(String name) {
    return 'Foto de perfil de $name';
  }

  @override
  String get homeAccountsTitle => 'Cuentas';

  @override
  String get homeTransactionsTitle => 'Transacciones';

  @override
  String get homeActionSend => 'Enviar';

  @override
  String get homeActionReceive => 'Recibir';

  @override
  String get homeActionMovements => 'Movimientos';

  @override
  String get homeRetry => 'Reintentar';

  @override
  String get homeOfflineData =>
      'Mostrando datos guardados en el dispositivo; pueden no estar actualizados.';

  @override
  String get homeAccountsEmptyTitle => 'Aún no tienes cuentas activas';

  @override
  String get homeAccountsEmptyBody =>
      'Cuando tengas una cuenta activa aparecerá aquí.';

  @override
  String get homeAccountsError => 'No pudimos cargar tus cuentas.';

  @override
  String get homeTransactionsEmpty => 'Aún no hay transacciones recientes.';

  @override
  String get homeTransactionsError => 'No pudimos cargar tus transacciones.';

  @override
  String homeCarouselPosition(int current, int total) {
    return 'Elemento $current de $total';
  }

  @override
  String get accountTypeCard => 'Tarjeta';

  @override
  String get accountTypeSavings => 'Ahorro';

  @override
  String get accountTypeMonetary => 'Monetaria';

  @override
  String get accountStatusActive => 'Activa';

  @override
  String get accountStatusInactive => 'Inactiva';

  @override
  String get accountStatusBlocked => 'Bloqueada';

  @override
  String get cardHolderLabel => 'Titular';

  @override
  String get cardExpiryLabel => 'Vence';

  @override
  String cardLast4(String last4) {
    return '•••• $last4';
  }

  @override
  String cardSemantics(String brand, String last4, String balance) {
    return 'Tarjeta $brand terminada en $last4, $balance';
  }

  @override
  String get transactionStatusPending => 'Pendiente';

  @override
  String get transactionStatusFailed => 'Fallida';

  @override
  String get transactionStatusReversed => 'Revertida';

  @override
  String get transactionIncoming => 'Ingreso';

  @override
  String get transactionOutgoing => 'Egreso';

  @override
  String get transactionInternal => 'Entre tus cuentas';
}
