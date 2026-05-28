// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => 'Lingua';

  @override
  String get languageSettings => 'Impostazioni lingua';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get loginButton => 'Accedi';

  @override
  String get loginEmail => 'Indirizzo email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginForgotPassword => 'Password dimenticata?';

  @override
  String get loginNoAccount => 'Non hai un account? Registrati';

  @override
  String get registerTitle => 'Crea account';

  @override
  String get registerButton => 'Registrati';

  @override
  String get registerName => 'Nome completo';

  @override
  String get registerEmail => 'Indirizzo email';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerConfirmPassword => 'Conferma password';

  @override
  String get registerHaveAccount => 'Hai già un account? Accedi';

  @override
  String get welcomeTitle => 'Benvenuto su Voltway';

  @override
  String get welcomeSubtitle => 'La tua rete di ricarica intelligente';

  @override
  String get welcomeLogin => 'Accedi';

  @override
  String get welcomeRegister => 'Crea account';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardMap => 'Mappa';

  @override
  String get dashboardVehicle => 'Veicolo';

  @override
  String get dashboardProfile => 'Profilo';

  @override
  String get mapTitle => 'Stazioni di ricarica';

  @override
  String get mapSearch => 'Cerca stazioni...';

  @override
  String get mapFilter => 'Filtra';

  @override
  String get mapAvailable => 'Disponibile';

  @override
  String get mapPartial => 'Parziale';

  @override
  String get mapFull => 'Piena';

  @override
  String get mapMaintenance => 'Manutenzione';

  @override
  String get mapStationStatus => 'Stato Stazioni';

  @override
  String get mapBookStation => 'Prenota';

  @override
  String get mapDirections => 'Come arrivare';

  @override
  String get mapConnectors => 'Connettori';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available di $total disponibili';
  }

  @override
  String get reservationTitle => 'Prenota punto di ricarica';

  @override
  String get reservationDate => 'Data prenotazione';

  @override
  String get reservationTime => 'Ora di inizio';

  @override
  String get reservationDuration => 'Durata';

  @override
  String get reservationNotes => 'Note aggiuntive (Facoltativo)';

  @override
  String get reservationConfirm => 'Conferma prenotazione';

  @override
  String get reservationCancel => 'Annulla';

  @override
  String get reservationSuccess => 'Prenotazione creata con successo';

  @override
  String get reservationStationInfo => 'Informazioni stazione';

  @override
  String get chargingActive => 'Ricarica attiva';

  @override
  String get chargingStop => 'Interrompi ricarica';

  @override
  String get chargingEnergy => 'Energia erogata';

  @override
  String get chargingDuration => 'Durata';

  @override
  String get chargingCost => 'Costo stimato';

  @override
  String get chargingStatus => 'Stato ricarica';

  @override
  String get historyTitle => 'Cronologia ricariche';

  @override
  String get historyEmpty => 'Nessuna sessione di ricarica precedente';

  @override
  String get historySession => 'Sessione di ricarica';

  @override
  String get historyEnergy => 'Energia';

  @override
  String get historyCost => 'Costo';

  @override
  String get historyDuration => 'Durata';

  @override
  String get historyDate => 'Data';

  @override
  String get paymentTitle => 'Pagamento';

  @override
  String get paymentMethods => 'Metodi di pagamento';

  @override
  String get paymentAddCard => 'Aggiungi carta';

  @override
  String get paymentNoMethods => 'Nessun metodo di pagamento salvato';

  @override
  String get paymentStripe => 'Carta di credito/debito';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Portafoglio Voltway';

  @override
  String get paymentTotal => 'Totale';

  @override
  String get paymentPay => 'Paga';

  @override
  String get vehicleTitle => 'Il mio veicolo';

  @override
  String get vehicleAdd => 'Aggiungi veicolo';

  @override
  String get vehicleBattery => 'Livello batteria';

  @override
  String get vehicleRange => 'Autonomia residua';

  @override
  String get vehicleBrand => 'Marca';

  @override
  String get vehicleModel => 'Modello';

  @override
  String get vehicleYear => 'Anno';

  @override
  String get vehiclePlate => 'Targa';

  @override
  String get vehicleCapacity => 'Capacità batteria (kWh)';

  @override
  String get vehicleSave => 'Salva';

  @override
  String get vehicleNoVehicle => 'Nessun veicolo registrato';

  @override
  String get profileTitle => 'Il mio profilo';

  @override
  String get profileEdit => 'Modifica profilo';

  @override
  String get profileName => 'Nome';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Telefono';

  @override
  String get profileSave => 'Salva modifiche';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Modalità scura';

  @override
  String get settingsThemeLight => 'Modalità chiara';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsChargingNotifications => 'Avvisi di ricarica';

  @override
  String get settingsSignOut => 'Esci';

  @override
  String get settingsSignOutConfirm => 'Sei sicuro di voler uscire?';

  @override
  String get settingsSignOutCancel => 'Annulla';

  @override
  String get settingsSignOutConfirmButton => 'Esci';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSupport => 'Assistenza';

  @override
  String get settingsHelp => 'Aiuto e assistenza';

  @override
  String get settingsFaq => 'Domande frequenti';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get settingsVersion => 'Versione';

  @override
  String get forgotPasswordTitle => 'Password dimenticata';

  @override
  String get forgotPasswordSubtitle =>
      'Inserisci la tua email e ti invieremo le istruzioni per reimpostare la password.';

  @override
  String get forgotPasswordButton => 'Invia link';

  @override
  String get forgotPasswordEmail => 'Indirizzo email';

  @override
  String get forgotPasswordForgot => 'Password dimenticata?';

  @override
  String get forgotPasswordSuccess => 'Email inviata con successo';

  @override
  String get forgotPasswordVerification => 'Codice di verifica';

  @override
  String get errorGeneral => 'Si è verificato un errore. Riprova.';

  @override
  String get errorNetwork =>
      'Errore di connessione. Controlla la tua connessione.';

  @override
  String get errorInvalidEmail => 'L\'indirizzo email non è valido';

  @override
  String get errorRequiredField => 'Questo campo è obbligatorio';

  @override
  String get errorPasswordMismatch => 'Le password non coincidono';

  @override
  String get errorPasswordTooShort =>
      'La password deve contenere almeno 8 caratteri';

  @override
  String get errorInvalidCredentials => 'Email o password errati';

  @override
  String get loading => 'Caricamento...';

  @override
  String get retry => 'Riprova';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get close => 'Chiudi';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Avanti';

  @override
  String get back => 'Indietro';

  @override
  String get search => 'Cerca';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get add => 'Aggiungi';
}
