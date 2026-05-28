// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => 'Idioma';

  @override
  String get languageSettings => 'Configuración de idioma';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get loginEmail => 'Correo electrónico';

  @override
  String get loginPassword => 'Contraseña';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get loginNoAccount => '¿No tienes cuenta? Regístrate';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerButton => 'Registrarse';

  @override
  String get registerName => 'Nombre completo';

  @override
  String get registerEmail => 'Correo electrónico';

  @override
  String get registerPassword => 'Contraseña';

  @override
  String get registerConfirmPassword => 'Confirmar contraseña';

  @override
  String get registerHaveAccount => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get welcomeTitle => 'Bienvenido a Voltway';

  @override
  String get welcomeSubtitle => 'Tu red de carga inteligente';

  @override
  String get welcomeLogin => 'Iniciar sesión';

  @override
  String get welcomeRegister => 'Crear cuenta';

  @override
  String get dashboardTitle => 'Panel Principal';

  @override
  String get dashboardMap => 'Mapa';

  @override
  String get dashboardVehicle => 'Vehículo';

  @override
  String get dashboardProfile => 'Perfil';

  @override
  String get mapTitle => 'Estaciones de Carga';

  @override
  String get mapSearch => 'Buscar estaciones...';

  @override
  String get mapFilter => 'Filtrar';

  @override
  String get mapAvailable => 'Disponible';

  @override
  String get mapPartial => 'Parcial';

  @override
  String get mapFull => 'Completa';

  @override
  String get mapMaintenance => 'Mantenimiento';

  @override
  String get mapStationStatus => 'Estado de Estaciones';

  @override
  String get mapBookStation => 'Reservar';

  @override
  String get mapDirections => 'Cómo llegar';

  @override
  String get mapConnectors => 'Conectores';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available de $total disponibles';
  }

  @override
  String get reservationTitle => 'Reservar Punto de Carga';

  @override
  String get reservationDate => 'Fecha de Reserva';

  @override
  String get reservationTime => 'Hora de Inicio';

  @override
  String get reservationDuration => 'Duración de la Reserva';

  @override
  String get reservationNotes => 'Notas Adicionales (Opcional)';

  @override
  String get reservationConfirm => 'Confirmar Reserva';

  @override
  String get reservationCancel => 'Cancelar';

  @override
  String get reservationSuccess => 'Reserva creada exitosamente';

  @override
  String get reservationStationInfo => 'Información de la Estación';

  @override
  String get chargingActive => 'Carga Activa';

  @override
  String get chargingStop => 'Detener Carga';

  @override
  String get chargingEnergy => 'Energía entregada';

  @override
  String get chargingDuration => 'Duración';

  @override
  String get chargingCost => 'Costo estimado';

  @override
  String get chargingStatus => 'Estado de carga';

  @override
  String get historyTitle => 'Historial de Cargas';

  @override
  String get historyEmpty => 'No tienes sesiones de carga anteriores';

  @override
  String get historySession => 'Sesión de carga';

  @override
  String get historyEnergy => 'Energía';

  @override
  String get historyCost => 'Costo';

  @override
  String get historyDuration => 'Duración';

  @override
  String get historyDate => 'Fecha';

  @override
  String get paymentTitle => 'Pago';

  @override
  String get paymentMethods => 'Métodos de Pago';

  @override
  String get paymentAddCard => 'Agregar tarjeta';

  @override
  String get paymentNoMethods => 'No tienes métodos de pago guardados';

  @override
  String get paymentStripe => 'Tarjeta de crédito/débito';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Billetera Voltway';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentPay => 'Pagar';

  @override
  String get vehicleTitle => 'Mi Vehículo';

  @override
  String get vehicleAdd => 'Agregar vehículo';

  @override
  String get vehicleBattery => 'Nivel de Batería';

  @override
  String get vehicleRange => 'Autonomía Restante';

  @override
  String get vehicleBrand => 'Marca';

  @override
  String get vehicleModel => 'Modelo';

  @override
  String get vehicleYear => 'Año';

  @override
  String get vehiclePlate => 'Matrícula';

  @override
  String get vehicleCapacity => 'Capacidad de batería (kWh)';

  @override
  String get vehicleSave => 'Guardar';

  @override
  String get vehicleNoVehicle => 'No tienes vehículos registrados';

  @override
  String get profileTitle => 'Mi Perfil';

  @override
  String get profileEdit => 'Editar perfil';

  @override
  String get profileName => 'Nombre';

  @override
  String get profileEmail => 'Correo';

  @override
  String get profilePhone => 'Teléfono';

  @override
  String get profileSave => 'Guardar cambios';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Modo oscuro';

  @override
  String get settingsThemeLight => 'Modo claro';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsChargingNotifications => 'Alertas de carga';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsSignOutConfirm =>
      '¿Estás seguro de que deseas cerrar sesión?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutConfirmButton => 'Cerrar Sesión';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsSupport => 'Soporte';

  @override
  String get settingsHelp => 'Ayuda y soporte';

  @override
  String get settingsFaq => 'Preguntas frecuentes';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsTerms => 'Términos de servicio';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get forgotPasswordTitle => 'Recuperar Contraseña';

  @override
  String get forgotPasswordSubtitle =>
      'Ingresa tu correo electrónico y te enviaremos instrucciones para restablecer tu contraseña.';

  @override
  String get forgotPasswordButton => 'Enviar enlace';

  @override
  String get forgotPasswordEmail => 'Correo electrónico';

  @override
  String get forgotPasswordForgot => '¿Olvidaste tu contraseña?';

  @override
  String get forgotPasswordSuccess => 'Correo enviado exitosamente';

  @override
  String get forgotPasswordVerification => 'Código de verificación';

  @override
  String get errorGeneral => 'Ha ocurrido un error. Intenta de nuevo.';

  @override
  String get errorNetwork => 'Error de conexión. Verifica tu internet.';

  @override
  String get errorInvalidEmail => 'El correo electrónico no es válido';

  @override
  String get errorRequiredField => 'Este campo es obligatorio';

  @override
  String get errorPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get errorPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos';

  @override
  String get loading => 'Cargando...';

  @override
  String get retry => 'Reintentar';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get close => 'Cerrar';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get ok => 'Aceptar';

  @override
  String get next => 'Siguiente';

  @override
  String get back => 'Regresar';

  @override
  String get search => 'Buscar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Agregar';
}
