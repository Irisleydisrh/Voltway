// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => 'Language';

  @override
  String get languageSettings => 'Language settings';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginEmail => 'Email address';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String get loginNoAccount => 'Don\'t have an account? Register';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerButton => 'Register';

  @override
  String get registerName => 'Full name';

  @override
  String get registerEmail => 'Email address';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerConfirmPassword => 'Confirm password';

  @override
  String get registerHaveAccount => 'Already have an account? Sign in';

  @override
  String get welcomeTitle => 'Welcome to Voltway';

  @override
  String get welcomeSubtitle => 'Your smart charging network';

  @override
  String get welcomeLogin => 'Sign in';

  @override
  String get welcomeRegister => 'Create account';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardMap => 'Map';

  @override
  String get dashboardVehicle => 'Vehicle';

  @override
  String get dashboardProfile => 'Profile';

  @override
  String get mapTitle => 'Charging Stations';

  @override
  String get mapSearch => 'Search stations...';

  @override
  String get mapFilter => 'Filter';

  @override
  String get mapAvailable => 'Available';

  @override
  String get mapPartial => 'Partial';

  @override
  String get mapFull => 'Full';

  @override
  String get mapMaintenance => 'Maintenance';

  @override
  String get mapStationStatus => 'Station Status';

  @override
  String get mapBookStation => 'Reserve';

  @override
  String get mapDirections => 'Get directions';

  @override
  String get mapConnectors => 'Connectors';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available of $total available';
  }

  @override
  String get reservationTitle => 'Reserve Charging Point';

  @override
  String get reservationDate => 'Reservation Date';

  @override
  String get reservationTime => 'Start Time';

  @override
  String get reservationDuration => 'Duration';

  @override
  String get reservationNotes => 'Additional Notes (Optional)';

  @override
  String get reservationConfirm => 'Confirm Reservation';

  @override
  String get reservationCancel => 'Cancel';

  @override
  String get reservationSuccess => 'Reservation created successfully';

  @override
  String get reservationStationInfo => 'Station Information';

  @override
  String get chargingActive => 'Active Charging';

  @override
  String get chargingStop => 'Stop Charging';

  @override
  String get chargingEnergy => 'Energy delivered';

  @override
  String get chargingDuration => 'Duration';

  @override
  String get chargingCost => 'Estimated cost';

  @override
  String get chargingStatus => 'Charging status';

  @override
  String get historyTitle => 'Charging History';

  @override
  String get historyEmpty => 'You have no previous charging sessions';

  @override
  String get historySession => 'Charging session';

  @override
  String get historyEnergy => 'Energy';

  @override
  String get historyCost => 'Cost';

  @override
  String get historyDuration => 'Duration';

  @override
  String get historyDate => 'Date';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get paymentAddCard => 'Add card';

  @override
  String get paymentNoMethods => 'No payment methods saved';

  @override
  String get paymentStripe => 'Credit/Debit card';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Voltway Wallet';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentPay => 'Pay';

  @override
  String get vehicleTitle => 'My Vehicle';

  @override
  String get vehicleAdd => 'Add vehicle';

  @override
  String get vehicleBattery => 'Battery Level';

  @override
  String get vehicleRange => 'Remaining Range';

  @override
  String get vehicleBrand => 'Brand';

  @override
  String get vehicleModel => 'Model';

  @override
  String get vehicleYear => 'Year';

  @override
  String get vehiclePlate => 'License plate';

  @override
  String get vehicleCapacity => 'Battery capacity (kWh)';

  @override
  String get vehicleSave => 'Save';

  @override
  String get vehicleNoVehicle => 'You have no registered vehicles';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileSave => 'Save changes';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark mode';

  @override
  String get settingsThemeLight => 'Light mode';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsChargingNotifications => 'Charging alerts';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get settingsSignOutCancel => 'Cancel';

  @override
  String get settingsSignOutConfirmButton => 'Sign Out';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsHelp => 'Help & support';

  @override
  String get settingsFaq => 'Frequently asked questions';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsVersion => 'Version';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we will send you instructions to reset your password.';

  @override
  String get forgotPasswordButton => 'Send link';

  @override
  String get forgotPasswordEmail => 'Email address';

  @override
  String get forgotPasswordForgot => 'Forgot your password?';

  @override
  String get forgotPasswordSuccess => 'Email sent successfully';

  @override
  String get forgotPasswordVerification => 'Verification code';

  @override
  String get errorGeneral => 'An error occurred. Please try again.';

  @override
  String get errorNetwork => 'Connection error. Check your internet.';

  @override
  String get errorInvalidEmail => 'The email address is not valid';

  @override
  String get errorRequiredField => 'This field is required';

  @override
  String get errorPasswordMismatch => 'Passwords do not match';

  @override
  String get errorPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get search => 'Search';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';
}
