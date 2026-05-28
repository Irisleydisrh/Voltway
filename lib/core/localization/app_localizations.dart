import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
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
    Locale('fr'),
    Locale('it'),
    Locale('ko'),
    Locale('pt'),
    Locale('zh')
  ];

  /// Nombre de la aplicación
  ///
  /// In es, this message translates to:
  /// **'Voltway'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @languageSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración de idioma'**
  String get languageSettings;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginTitle;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginButton;

  /// No description provided for @loginEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get loginPassword;

  /// No description provided for @loginForgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get loginForgotPassword;

  /// No description provided for @loginNoAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? Regístrate'**
  String get loginNoAccount;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get registerTitle;

  /// No description provided for @registerButton.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get registerButton;

  /// No description provided for @registerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get registerName;

  /// No description provided for @registerEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get registerEmail;

  /// No description provided for @registerPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get registerPassword;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get registerConfirmPassword;

  /// No description provided for @registerHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? Inicia sesión'**
  String get registerHaveAccount;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Voltway'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu red de carga inteligente'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeLogin.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get welcomeLogin;

  /// No description provided for @welcomeRegister.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get welcomeRegister;

  /// No description provided for @dashboardTitle.
  ///
  /// In es, this message translates to:
  /// **'Panel Principal'**
  String get dashboardTitle;

  /// No description provided for @dashboardMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get dashboardMap;

  /// No description provided for @dashboardVehicle.
  ///
  /// In es, this message translates to:
  /// **'Vehículo'**
  String get dashboardVehicle;

  /// No description provided for @dashboardProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get dashboardProfile;

  /// No description provided for @mapTitle.
  ///
  /// In es, this message translates to:
  /// **'Estaciones de Carga'**
  String get mapTitle;

  /// No description provided for @mapSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar estaciones...'**
  String get mapSearch;

  /// No description provided for @mapFilter.
  ///
  /// In es, this message translates to:
  /// **'Filtrar'**
  String get mapFilter;

  /// No description provided for @mapAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get mapAvailable;

  /// No description provided for @mapPartial.
  ///
  /// In es, this message translates to:
  /// **'Parcial'**
  String get mapPartial;

  /// No description provided for @mapFull.
  ///
  /// In es, this message translates to:
  /// **'Completa'**
  String get mapFull;

  /// No description provided for @mapMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get mapMaintenance;

  /// No description provided for @mapStationStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado de Estaciones'**
  String get mapStationStatus;

  /// No description provided for @mapBookStation.
  ///
  /// In es, this message translates to:
  /// **'Reservar'**
  String get mapBookStation;

  /// No description provided for @mapDirections.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar'**
  String get mapDirections;

  /// No description provided for @mapConnectors.
  ///
  /// In es, this message translates to:
  /// **'Conectores'**
  String get mapConnectors;

  /// No description provided for @mapAvailableSpots.
  ///
  /// In es, this message translates to:
  /// **'{available} de {total} disponibles'**
  String mapAvailableSpots(int available, int total);

  /// No description provided for @reservationTitle.
  ///
  /// In es, this message translates to:
  /// **'Reservar Punto de Carga'**
  String get reservationTitle;

  /// No description provided for @reservationDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de Reserva'**
  String get reservationDate;

  /// No description provided for @reservationTime.
  ///
  /// In es, this message translates to:
  /// **'Hora de Inicio'**
  String get reservationTime;

  /// No description provided for @reservationDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración de la Reserva'**
  String get reservationDuration;

  /// No description provided for @reservationNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas Adicionales (Opcional)'**
  String get reservationNotes;

  /// No description provided for @reservationConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar Reserva'**
  String get reservationConfirm;

  /// No description provided for @reservationCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get reservationCancel;

  /// No description provided for @reservationSuccess.
  ///
  /// In es, this message translates to:
  /// **'Reserva creada exitosamente'**
  String get reservationSuccess;

  /// No description provided for @reservationStationInfo.
  ///
  /// In es, this message translates to:
  /// **'Información de la Estación'**
  String get reservationStationInfo;

  /// No description provided for @chargingActive.
  ///
  /// In es, this message translates to:
  /// **'Carga Activa'**
  String get chargingActive;

  /// No description provided for @chargingStop.
  ///
  /// In es, this message translates to:
  /// **'Detener Carga'**
  String get chargingStop;

  /// No description provided for @chargingEnergy.
  ///
  /// In es, this message translates to:
  /// **'Energía entregada'**
  String get chargingEnergy;

  /// No description provided for @chargingDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get chargingDuration;

  /// No description provided for @chargingCost.
  ///
  /// In es, this message translates to:
  /// **'Costo estimado'**
  String get chargingCost;

  /// No description provided for @chargingStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado de carga'**
  String get chargingStatus;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Cargas'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes sesiones de carga anteriores'**
  String get historyEmpty;

  /// No description provided for @historySession.
  ///
  /// In es, this message translates to:
  /// **'Sesión de carga'**
  String get historySession;

  /// No description provided for @historyEnergy.
  ///
  /// In es, this message translates to:
  /// **'Energía'**
  String get historyEnergy;

  /// No description provided for @historyCost.
  ///
  /// In es, this message translates to:
  /// **'Costo'**
  String get historyCost;

  /// No description provided for @historyDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get historyDuration;

  /// No description provided for @historyDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get historyDate;

  /// No description provided for @paymentTitle.
  ///
  /// In es, this message translates to:
  /// **'Pago'**
  String get paymentTitle;

  /// No description provided for @paymentMethods.
  ///
  /// In es, this message translates to:
  /// **'Métodos de Pago'**
  String get paymentMethods;

  /// No description provided for @paymentAddCard.
  ///
  /// In es, this message translates to:
  /// **'Agregar tarjeta'**
  String get paymentAddCard;

  /// No description provided for @paymentNoMethods.
  ///
  /// In es, this message translates to:
  /// **'No tienes métodos de pago guardados'**
  String get paymentNoMethods;

  /// No description provided for @paymentStripe.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de crédito/débito'**
  String get paymentStripe;

  /// No description provided for @paymentPaypal.
  ///
  /// In es, this message translates to:
  /// **'PayPal'**
  String get paymentPaypal;

  /// No description provided for @paymentBraintree.
  ///
  /// In es, this message translates to:
  /// **'Braintree'**
  String get paymentBraintree;

  /// No description provided for @paymentWallet.
  ///
  /// In es, this message translates to:
  /// **'Billetera Voltway'**
  String get paymentWallet;

  /// No description provided for @paymentTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get paymentTotal;

  /// No description provided for @paymentPay.
  ///
  /// In es, this message translates to:
  /// **'Pagar'**
  String get paymentPay;

  /// No description provided for @vehicleTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi Vehículo'**
  String get vehicleTitle;

  /// No description provided for @vehicleAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar vehículo'**
  String get vehicleAdd;

  /// No description provided for @vehicleBattery.
  ///
  /// In es, this message translates to:
  /// **'Nivel de Batería'**
  String get vehicleBattery;

  /// No description provided for @vehicleRange.
  ///
  /// In es, this message translates to:
  /// **'Autonomía Restante'**
  String get vehicleRange;

  /// No description provided for @vehicleBrand.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get vehicleBrand;

  /// No description provided for @vehicleModel.
  ///
  /// In es, this message translates to:
  /// **'Modelo'**
  String get vehicleModel;

  /// No description provided for @vehicleYear.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get vehicleYear;

  /// No description provided for @vehiclePlate.
  ///
  /// In es, this message translates to:
  /// **'Matrícula'**
  String get vehiclePlate;

  /// No description provided for @vehicleCapacity.
  ///
  /// In es, this message translates to:
  /// **'Capacidad de batería (kWh)'**
  String get vehicleCapacity;

  /// No description provided for @vehicleSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get vehicleSave;

  /// No description provided for @vehicleNoVehicle.
  ///
  /// In es, this message translates to:
  /// **'No tienes vehículos registrados'**
  String get vehicleNoVehicle;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi Perfil'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get profileEdit;

  /// No description provided for @profileName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get profilePhone;

  /// No description provided for @profileSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get profileSave;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In es, this message translates to:
  /// **'Modo claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get settingsNotifications;

  /// No description provided for @settingsChargingNotifications.
  ///
  /// In es, this message translates to:
  /// **'Alertas de carga'**
  String get settingsChargingNotifications;

  /// No description provided for @settingsSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que deseas cerrar sesión?'**
  String get settingsSignOutConfirm;

  /// No description provided for @settingsSignOutCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get settingsSignOutCancel;

  /// No description provided for @settingsSignOutConfirmButton.
  ///
  /// In es, this message translates to:
  /// **'Cerrar Sesión'**
  String get settingsSignOutConfirmButton;

  /// No description provided for @settingsAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get settingsAccount;

  /// No description provided for @settingsSupport.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get settingsSupport;

  /// No description provided for @settingsHelp.
  ///
  /// In es, this message translates to:
  /// **'Ayuda y soporte'**
  String get settingsHelp;

  /// No description provided for @settingsFaq.
  ///
  /// In es, this message translates to:
  /// **'Preguntas frecuentes'**
  String get settingsFaq;

  /// No description provided for @settingsPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos de servicio'**
  String get settingsTerms;

  /// No description provided for @settingsVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get settingsVersion;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar Contraseña'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico y te enviaremos instrucciones para restablecer tu contraseña.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get forgotPasswordButton;

  /// No description provided for @forgotPasswordEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get forgotPasswordEmail;

  /// No description provided for @forgotPasswordForgot.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPasswordForgot;

  /// No description provided for @forgotPasswordSuccess.
  ///
  /// In es, this message translates to:
  /// **'Correo enviado exitosamente'**
  String get forgotPasswordSuccess;

  /// No description provided for @forgotPasswordVerification.
  ///
  /// In es, this message translates to:
  /// **'Código de verificación'**
  String get forgotPasswordVerification;

  /// No description provided for @errorGeneral.
  ///
  /// In es, this message translates to:
  /// **'Ha ocurrido un error. Intenta de nuevo.'**
  String get errorGeneral;

  /// No description provided for @errorNetwork.
  ///
  /// In es, this message translates to:
  /// **'Error de conexión. Verifica tu internet.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'El correo electrónico no es válido'**
  String get errorInvalidEmail;

  /// No description provided for @errorRequiredField.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio'**
  String get errorRequiredField;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get errorPasswordMismatch;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres'**
  String get errorPasswordTooShort;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos'**
  String get errorInvalidCredentials;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get ok;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Regresar'**
  String get back;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get add;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'en',
        'es',
        'fr',
        'it',
        'ko',
        'pt',
        'zh'
      ].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
