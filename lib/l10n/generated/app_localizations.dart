import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Título de la aplicación
  ///
  /// In es, this message translates to:
  /// **'Banking App'**
  String get appTitle;

  /// Etiqueta de accesibilidad de los indicadores de carga
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get commonLoading;

  /// Etiqueta del indicador mientras se verifica la sesión al iniciar
  ///
  /// In es, this message translates to:
  /// **'Restaurando sesión'**
  String get sessionRestoring;

  /// No description provided for @loginWelcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get loginWelcome;

  /// No description provided for @loginEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get loginPasswordLabel;

  /// No description provided for @loginShowPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get loginHidePassword;

  /// No description provided for @loginSubmit.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginSubmit;

  /// No description provided for @loginForgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get loginForgotPassword;

  /// No description provided for @loginEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico'**
  String get loginEmailRequired;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña'**
  String get loginPasswordRequired;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo electrónico válido'**
  String get loginEmailInvalid;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'El correo o la contraseña no son válidos.'**
  String get loginInvalidCredentials;

  /// No description provided for @loginUserDisabled.
  ///
  /// In es, this message translates to:
  /// **'No puedes acceder con esta cuenta.'**
  String get loginUserDisabled;

  /// No description provided for @loginNetworkError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible completar la operación. Revisa tu conexión e inténtalo de nuevo.'**
  String get loginNetworkError;

  /// No description provided for @loginUnknownError.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado. Inténtalo de nuevo más tarde.'**
  String get loginUnknownError;

  /// No description provided for @loginTooManyRequests.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Inténtalo de nuevo más tarde.'**
  String get loginTooManyRequests;

  /// No description provided for @homeWelcome.
  ///
  /// In es, this message translates to:
  /// **'Pantalla principal'**
  String get homeWelcome;

  /// No description provided for @homeSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get homeSignOut;

  /// No description provided for @homeSignOutError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible cerrar la sesión. Inténtalo de nuevo.'**
  String get homeSignOutError;

  /// No description provided for @homeSignOutUnlinkPending.
  ///
  /// In es, this message translates to:
  /// **'No se pudo desasociar este dispositivo, por lo que la sesión sigue abierta. Inténtalo de nuevo.'**
  String get homeSignOutUnlinkPending;

  /// No description provided for @homeSignOutAuthPending.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo ya fue desasociado, pero falta cerrar la sesión. Inténtalo de nuevo.'**
  String get homeSignOutAuthPending;

  /// No description provided for @loginBlockedPendingUnlink.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo tiene una desasociación pendiente de otra cuenta. Inicia sesión con esa cuenta para completarla.'**
  String get loginBlockedPendingUnlink;

  /// No description provided for @deviceRegistering.
  ///
  /// In es, this message translates to:
  /// **'Registrando este dispositivo'**
  String get deviceRegistering;

  /// No description provided for @deviceSettingPrimary.
  ///
  /// In es, this message translates to:
  /// **'Cambiando el dispositivo principal'**
  String get deviceSettingPrimary;

  /// No description provided for @devicePrimaryStatus.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo es el principal para recibir notificaciones.'**
  String get devicePrimaryStatus;

  /// No description provided for @deviceSecondaryStatus.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo es secundario.'**
  String get deviceSecondaryStatus;

  /// No description provided for @deviceRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get deviceRetry;

  /// No description provided for @deviceSetPrimaryError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible cambiar el dispositivo principal.'**
  String get deviceSetPrimaryError;

  /// No description provided for @deviceErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No fue posible comunicarse con el servidor. Revisa tu conexión e inténtalo de nuevo.'**
  String get deviceErrorNetwork;

  /// No description provided for @deviceErrorStorage.
  ///
  /// In es, this message translates to:
  /// **'No fue posible acceder al almacenamiento de este dispositivo.'**
  String get deviceErrorStorage;

  /// No description provided for @deviceErrorUnlinkPending.
  ///
  /// In es, this message translates to:
  /// **'Hay una desasociación pendiente de este dispositivo. Cierra la sesión para completarla.'**
  String get deviceErrorUnlinkPending;

  /// No description provided for @deviceErrorAccountMismatch.
  ///
  /// In es, this message translates to:
  /// **'Esta operación pertenece a otra cuenta.'**
  String get deviceErrorAccountMismatch;

  /// No description provided for @deviceErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No fue posible registrar este dispositivo. Inténtalo de nuevo más tarde.'**
  String get deviceErrorGeneric;

  /// No description provided for @devicePrimaryDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Usar este dispositivo como principal?'**
  String get devicePrimaryDialogTitle;

  /// No description provided for @devicePrimaryDialogBody.
  ///
  /// In es, this message translates to:
  /// **'Ya existe otro dispositivo principal. Si continúas, este dispositivo pasará a ser el principal y recibirá las notificaciones.'**
  String get devicePrimaryDialogBody;

  /// No description provided for @devicePrimaryDialogConfirm.
  ///
  /// In es, this message translates to:
  /// **'Convertir en principal'**
  String get devicePrimaryDialogConfirm;

  /// No description provided for @devicePrimaryDialogDecline.
  ///
  /// In es, this message translates to:
  /// **'Mantener como secundario'**
  String get devicePrimaryDialogDecline;

  /// No description provided for @notificationsDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Activar notificaciones'**
  String get notificationsDialogTitle;

  /// No description provided for @notificationsDialogBody.
  ///
  /// In es, this message translates to:
  /// **'Las notificaciones de seguridad y actividad de tu cuenta se recibirán en tu dispositivo principal. Para que este dispositivo pueda mostrarlas, Android te pedirá permiso a continuación.'**
  String get notificationsDialogBody;

  /// No description provided for @notificationsDialogLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notificationsDialogLater;

  /// No description provided for @notificationsDialogContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get notificationsDialogContinue;

  /// No description provided for @notificationsDisabled.
  ///
  /// In es, this message translates to:
  /// **'Las notificaciones están desactivadas en este dispositivo.'**
  String get notificationsDisabled;

  /// No description provided for @notificationsDisabledPrimary.
  ///
  /// In es, this message translates to:
  /// **'Este es tu dispositivo principal, pero tiene las notificaciones desactivadas: no mostrará las alertas de tu cuenta hasta que las actives.'**
  String get notificationsDisabledPrimary;

  /// No description provided for @notificationsEnable.
  ///
  /// In es, this message translates to:
  /// **'Solicitar permiso de nuevo'**
  String get notificationsEnable;

  /// No description provided for @notificationsSettingsHelp.
  ///
  /// In es, this message translates to:
  /// **'Para activarlas, abre Ajustes de Android, entra en Aplicaciones, selecciona esta aplicación, abre Notificaciones y permítelas.'**
  String get notificationsSettingsHelp;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido de nuevo,'**
  String get homeGreeting;

  /// No description provided for @homeUserFallback.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get homeUserFallback;

  /// Etiqueta de accesibilidad del avatar del usuario
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil de {name}'**
  String homeProfileAvatarLabel(String name);

  /// No description provided for @homeAccountsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get homeAccountsTitle;

  /// No description provided for @homeTransactionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Transacciones'**
  String get homeTransactionsTitle;

  /// No description provided for @homeActionSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get homeActionSend;

  /// No description provided for @homeActionReceive.
  ///
  /// In es, this message translates to:
  /// **'Recibir'**
  String get homeActionReceive;

  /// No description provided for @homeActionMovements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get homeActionMovements;

  /// No description provided for @homeRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get homeRetry;

  /// No description provided for @homeOfflineData.
  ///
  /// In es, this message translates to:
  /// **'Mostrando datos guardados en el dispositivo; pueden no estar actualizados.'**
  String get homeOfflineData;

  /// No description provided for @homeAccountsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes cuentas activas'**
  String get homeAccountsEmptyTitle;

  /// No description provided for @homeAccountsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando tengas una cuenta activa aparecerá aquí.'**
  String get homeAccountsEmptyBody;

  /// No description provided for @homeAccountsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tus cuentas.'**
  String get homeAccountsError;

  /// No description provided for @homeTransactionsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay transacciones recientes.'**
  String get homeTransactionsEmpty;

  /// No description provided for @homeTransactionsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tus transacciones.'**
  String get homeTransactionsError;

  /// Etiqueta de accesibilidad del indicador del carrusel
  ///
  /// In es, this message translates to:
  /// **'Elemento {current} de {total}'**
  String homeCarouselPosition(int current, int total);

  /// No description provided for @accountTypeCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get accountTypeCard;

  /// No description provided for @accountTypeSavings.
  ///
  /// In es, this message translates to:
  /// **'Ahorro'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeMonetary.
  ///
  /// In es, this message translates to:
  /// **'Monetaria'**
  String get accountTypeMonetary;

  /// No description provided for @accountStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get accountStatusActive;

  /// No description provided for @accountStatusInactive.
  ///
  /// In es, this message translates to:
  /// **'Inactiva'**
  String get accountStatusInactive;

  /// No description provided for @accountStatusBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueada'**
  String get accountStatusBlocked;

  /// No description provided for @cardHolderLabel.
  ///
  /// In es, this message translates to:
  /// **'Titular'**
  String get cardHolderLabel;

  /// No description provided for @cardExpiryLabel.
  ///
  /// In es, this message translates to:
  /// **'Vence'**
  String get cardExpiryLabel;

  /// Últimos cuatro dígitos de la tarjeta
  ///
  /// In es, this message translates to:
  /// **'•••• {last4}'**
  String cardLast4(String last4);

  /// Etiqueta de accesibilidad de la tarjeta destacada
  ///
  /// In es, this message translates to:
  /// **'Tarjeta {brand} terminada en {last4}, {balance}'**
  String cardSemantics(String brand, String last4, String balance);

  /// No description provided for @transactionStatusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get transactionStatusPending;

  /// No description provided for @transactionStatusFailed.
  ///
  /// In es, this message translates to:
  /// **'Fallida'**
  String get transactionStatusFailed;

  /// No description provided for @transactionStatusReversed.
  ///
  /// In es, this message translates to:
  /// **'Revertida'**
  String get transactionStatusReversed;

  /// No description provided for @transactionIncoming.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get transactionIncoming;

  /// No description provided for @transactionOutgoing.
  ///
  /// In es, this message translates to:
  /// **'Egreso'**
  String get transactionOutgoing;

  /// No description provided for @transactionInternal.
  ///
  /// In es, this message translates to:
  /// **'Entre tus cuentas'**
  String get transactionInternal;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
