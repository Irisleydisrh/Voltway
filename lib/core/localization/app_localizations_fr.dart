// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => 'Langue';

  @override
  String get languageSettings => 'Paramètres de langue';

  @override
  String get loginTitle => 'Se connecter';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginEmail => 'Adresse e-mail';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginNoAccount => 'Pas de compte ? S\'inscrire';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerButton => 'S\'inscrire';

  @override
  String get registerName => 'Nom complet';

  @override
  String get registerEmail => 'Adresse e-mail';

  @override
  String get registerPassword => 'Mot de passe';

  @override
  String get registerConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get registerHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get welcomeTitle => 'Bienvenue sur Voltway';

  @override
  String get welcomeSubtitle => 'Votre réseau de recharge intelligent';

  @override
  String get welcomeLogin => 'Se connecter';

  @override
  String get welcomeRegister => 'Créer un compte';

  @override
  String get dashboardTitle => 'Tableau de bord';

  @override
  String get dashboardMap => 'Carte';

  @override
  String get dashboardVehicle => 'Véhicule';

  @override
  String get dashboardProfile => 'Profil';

  @override
  String get mapTitle => 'Stations de recharge';

  @override
  String get mapSearch => 'Rechercher des stations...';

  @override
  String get mapFilter => 'Filtrer';

  @override
  String get mapAvailable => 'Disponible';

  @override
  String get mapPartial => 'Partiel';

  @override
  String get mapFull => 'Complet';

  @override
  String get mapMaintenance => 'Maintenance';

  @override
  String get mapStationStatus => 'État des stations';

  @override
  String get mapBookStation => 'Réserver';

  @override
  String get mapDirections => 'Itinéraire';

  @override
  String get mapConnectors => 'Connecteurs';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available sur $total disponibles';
  }

  @override
  String get reservationTitle => 'Réserver un point de recharge';

  @override
  String get reservationDate => 'Date de réservation';

  @override
  String get reservationTime => 'Heure de début';

  @override
  String get reservationDuration => 'Durée';

  @override
  String get reservationNotes => 'Notes supplémentaires (Facultatif)';

  @override
  String get reservationConfirm => 'Confirmer la réservation';

  @override
  String get reservationCancel => 'Annuler';

  @override
  String get reservationSuccess => 'Réservation créée avec succès';

  @override
  String get reservationStationInfo => 'Informations sur la station';

  @override
  String get chargingActive => 'Recharge active';

  @override
  String get chargingStop => 'Arrêter la recharge';

  @override
  String get chargingEnergy => 'Énergie fournie';

  @override
  String get chargingDuration => 'Durée';

  @override
  String get chargingCost => 'Coût estimé';

  @override
  String get chargingStatus => 'État de la recharge';

  @override
  String get historyTitle => 'Historique de recharge';

  @override
  String get historyEmpty => 'Aucune session de recharge précédente';

  @override
  String get historySession => 'Session de recharge';

  @override
  String get historyEnergy => 'Énergie';

  @override
  String get historyCost => 'Coût';

  @override
  String get historyDuration => 'Durée';

  @override
  String get historyDate => 'Date';

  @override
  String get paymentTitle => 'Paiement';

  @override
  String get paymentMethods => 'Méthodes de paiement';

  @override
  String get paymentAddCard => 'Ajouter une carte';

  @override
  String get paymentNoMethods => 'Aucune méthode de paiement enregistrée';

  @override
  String get paymentStripe => 'Carte de crédit/débit';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Portefeuille Voltway';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentPay => 'Payer';

  @override
  String get vehicleTitle => 'Mon véhicule';

  @override
  String get vehicleAdd => 'Ajouter un véhicule';

  @override
  String get vehicleBattery => 'Niveau de batterie';

  @override
  String get vehicleRange => 'Autonomie restante';

  @override
  String get vehicleBrand => 'Marque';

  @override
  String get vehicleModel => 'Modèle';

  @override
  String get vehicleYear => 'Année';

  @override
  String get vehiclePlate => 'Immatriculation';

  @override
  String get vehicleCapacity => 'Capacité de la batterie (kWh)';

  @override
  String get vehicleSave => 'Enregistrer';

  @override
  String get vehicleNoVehicle => 'Aucun véhicule enregistré';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileName => 'Nom';

  @override
  String get profileEmail => 'E-mail';

  @override
  String get profilePhone => 'Téléphone';

  @override
  String get profileSave => 'Enregistrer les modifications';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeDark => 'Mode sombre';

  @override
  String get settingsThemeLight => 'Mode clair';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsChargingNotifications => 'Alertes de recharge';

  @override
  String get settingsSignOut => 'Se déconnecter';

  @override
  String get settingsSignOutConfirm =>
      'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get settingsSignOutCancel => 'Annuler';

  @override
  String get settingsSignOutConfirmButton => 'Se déconnecter';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsSupport => 'Assistance';

  @override
  String get settingsHelp => 'Aide et assistance';

  @override
  String get settingsFaq => 'Questions fréquentes';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsVersion => 'Version';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get forgotPasswordSubtitle =>
      'Entrez votre e-mail et nous vous enverrons des instructions pour réinitialiser votre mot de passe.';

  @override
  String get forgotPasswordButton => 'Envoyer le lien';

  @override
  String get forgotPasswordEmail => 'Adresse e-mail';

  @override
  String get forgotPasswordForgot => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordSuccess => 'E-mail envoyé avec succès';

  @override
  String get forgotPasswordVerification => 'Code de vérification';

  @override
  String get errorGeneral => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get errorNetwork => 'Erreur de connexion. Vérifiez votre internet.';

  @override
  String get errorInvalidEmail => 'L\'adresse e-mail n\'est pas valide';

  @override
  String get errorRequiredField => 'Ce champ est obligatoire';

  @override
  String get errorPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get errorPasswordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get errorInvalidCredentials => 'E-mail ou mot de passe incorrect';

  @override
  String get loading => 'Chargement...';

  @override
  String get retry => 'Réessayer';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get close => 'Fermer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Suivant';

  @override
  String get back => 'Retour';

  @override
  String get search => 'Rechercher';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get add => 'Ajouter';
}
