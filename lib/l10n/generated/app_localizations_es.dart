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

  @override
  String get transfersTitle => 'Transferir';

  @override
  String get transfersSourceLabel => 'Cuenta de origen';

  @override
  String get transfersDestinationLabel => 'Cuenta de destino';

  @override
  String get transfersSelectSource => 'Selecciona la cuenta de origen';

  @override
  String get transfersSelectDestination => 'Selecciona el destino';

  @override
  String transfersAvailableBalance(String amount) {
    return 'Saldo disponible: $amount';
  }

  @override
  String transfersAccountSubtitle(String type, String masked) {
    return '$type · $masked';
  }

  @override
  String get transfersOwnAccounts => 'Mis cuentas';

  @override
  String get transfersBeneficiaries => 'Beneficiarios';

  @override
  String get transfersAddAccount => 'Agregar cuenta';

  @override
  String get transfersNoDestinations =>
      'No hay cuentas de destino disponibles.';

  @override
  String get transfersNoSources =>
      'No tienes cuentas activas en GTQ disponibles para transferir.';

  @override
  String get transfersBeneficiariesError =>
      'No pudimos cargar tus beneficiarios.';

  @override
  String get transfersAmountLabel => 'Monto (GTQ)';

  @override
  String get transfersAmountInvalid =>
      'Ingresa un monto mayor que cero con máximo dos decimales.';

  @override
  String get transfersDescriptionLabel => 'Descripción';

  @override
  String get transfersDescriptionInvalid =>
      'Ingresa una descripción de 1 a 150 caracteres.';

  @override
  String get transfersSubmit => 'Transferir';

  @override
  String get transfersSubmitting => 'Enviando transferencia';

  @override
  String get transfersConfirmTitle => 'Confirmar transferencia';

  @override
  String get transfersConfirmFrom => 'Desde';

  @override
  String get transfersConfirmTo => 'Hacia';

  @override
  String get transfersConfirmAmount => 'Monto';

  @override
  String get transfersConfirmDescription => 'Descripción';

  @override
  String get transfersConfirmAction => 'Confirmar';

  @override
  String get transfersCancel => 'Cancelar';

  @override
  String get transfersSuccess => 'Transferencia realizada correctamente.';

  @override
  String get transfersAddTitle => 'Agregar cuenta';

  @override
  String get transfersAccountNumberLabel => 'Número de cuenta';

  @override
  String get transfersAccountNumberInvalid =>
      'Ingresa un número de cuenta de 10 dígitos.';

  @override
  String get transfersAddAction => 'Agregar';

  @override
  String get transfersAddUnauthenticated =>
      'Tu sesión no es válida. Inicia sesión de nuevo.';

  @override
  String get transfersAddNotFound =>
      'No encontramos una cuenta disponible con ese número.';

  @override
  String get transfersAddNotPossible => 'No fue posible agregar la cuenta.';

  @override
  String get transfersAddUnavailable =>
      'El servicio no está disponible. Inténtalo de nuevo.';

  @override
  String get transfersAddUnexpected =>
      'No fue posible agregar la cuenta. Inténtalo de nuevo.';

  @override
  String get transfersErrorInsufficientFunds =>
      'Saldo insuficiente para esta transferencia.';

  @override
  String get transfersErrorSameAccount =>
      'El origen y el destino no pueden ser la misma cuenta.';

  @override
  String get transfersErrorBeneficiaryRequired =>
      'Agrega esta cuenta como beneficiario antes de transferir.';

  @override
  String get transfersErrorRequestIdConflict =>
      'Esta operación requiere revisión y no se puede reintentar. Hasta resolverla no puedes iniciar otra transferencia.';

  @override
  String get transfersErrorNotFound =>
      'No encontramos la cuenta de origen o de destino.';

  @override
  String get transfersErrorInvalidArgument =>
      'Los datos de la transferencia no son válidos.';

  @override
  String get transfersErrorPrecondition =>
      'No fue posible completar la transferencia.';

  @override
  String get transfersErrorUnauthenticated =>
      'Tu sesión no es válida. Tu operación pendiente se conserva.';

  @override
  String get transfersErrorUncertain =>
      'No pudimos confirmar el resultado de la transferencia. Puedes reintentar la misma operación sin duplicarla.';

  @override
  String get transfersErrorNotSent =>
      'No se envió la transferencia porque no se pudo guardar en este dispositivo. Inténtalo de nuevo.';

  @override
  String get transfersPendingTitle => 'Transferencia pendiente';

  @override
  String transfersPendingBody(String amount) {
    return 'Tienes una transferencia pendiente por $amount. Reintenta para confirmar su resultado; hasta entonces no puedes iniciar otra.';
  }

  @override
  String get transfersPendingLoadError =>
      'No pudimos revisar tus operaciones pendientes. Inténtalo de nuevo.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navAssistant => 'Asistente';

  @override
  String get navProfile => 'Perfil';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileLoadError => 'No pudimos cargar tu perfil.';

  @override
  String get profileDeviceTitle => 'Dispositivo';

  @override
  String get assistantTitle => 'Asistente financiero';

  @override
  String get assistantNewChat => 'Nueva conversación';

  @override
  String get assistantNewChatTitle => '¿Iniciar una nueva conversación?';

  @override
  String get assistantNewChatBody =>
      'Se borrará la conversación actual. Si hay una respuesta en curso, se ignorará.';

  @override
  String get assistantNewChatConfirm => 'Iniciar';

  @override
  String get assistantNewChatCancel => 'Cancelar';

  @override
  String get assistantWelcomeTitle => 'Hola, soy tu asistente financiero';

  @override
  String get assistantWelcomeBody =>
      'Puedo consultar tus cuentas y saldos, y ayudarte a aprender sobre educación financiera. No puedo realizar operaciones.';

  @override
  String get assistantSuggestionBalance => '¿Cuánto dinero tengo?';

  @override
  String get assistantSuggestionAccounts => 'Muéstrame mis cuentas activas.';

  @override
  String get assistantSuggestionSavedAmount => '¿Cuánto tengo ahorrado?';

  @override
  String get assistantSuggestionSaveMore => '¿Cómo puedo ahorrar más?';

  @override
  String get assistantInputHint => 'Escribe tu pregunta';

  @override
  String get assistantSend => 'Enviar mensaje';

  @override
  String assistantCharacterCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get assistantThinking => 'El asistente está escribiendo';

  @override
  String get assistantDisclaimer =>
      'La IA puede cometer errores. Verifica la información importante.';

  @override
  String get assistantYou => 'Tú';

  @override
  String get assistantName => 'Asistente';

  @override
  String get assistantNotSent => 'No enviado';

  @override
  String get assistantRetry => 'Reintentar';

  @override
  String get assistantDiscard => 'Descartar mensaje';

  @override
  String get assistantErrorUnauthenticated =>
      'Tu sesión no es válida. Inicia sesión de nuevo.';

  @override
  String get assistantErrorInvalidArgument =>
      'No fue posible procesar tu mensaje. Descártalo e inténtalo con otro.';

  @override
  String get assistantErrorResourceExhausted =>
      'Hay demasiadas solicitudes en este momento. Inténtalo de nuevo más tarde.';

  @override
  String get assistantErrorUnavailable =>
      'El asistente no está disponible en este momento. Inténtalo de nuevo.';

  @override
  String get assistantErrorDeadlineExceeded =>
      'El asistente tardó demasiado en responder. Inténtalo de nuevo.';

  @override
  String get assistantErrorInternal =>
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get assistantErrorNetwork =>
      'No fue posible comunicarse con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get assistantErrorInvalidResponse =>
      'Recibimos una respuesta no válida. Inténtalo de nuevo.';

  @override
  String get assistantSummaryTitle => 'Resumen de las cuentas consultadas';

  @override
  String get assistantSummaryTotalsTitle => 'Total por moneda';

  @override
  String get assistantSummaryAccountsTitle => 'Cuentas incluidas';

  @override
  String get assistantSummaryNote =>
      'Información consultada al momento de responder.';

  @override
  String get assistantSummaryEmpty =>
      'No hay cuentas que coincidan con la consulta.';

  @override
  String get assistantAccountListTitle => 'Cuentas consultadas';

  @override
  String get assistantAccountListEmpty =>
      'No hay cuentas que coincidan con la consulta.';

  @override
  String get assistantPrimaryAccount => 'Cuenta principal';

  @override
  String get assistantAccountBalance => 'Saldo';
}
