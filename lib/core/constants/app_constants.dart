/// Clase que contiene todas las constantes de la aplicación.
///
/// Esta clase sigue el principio SRP al centralizar todas las constantes
/// en un único lugar, facilitando su mantenimiento y reutilización.
class AppConstants {
  // Configuración de seguridad
  static const int sessionTimeoutMinutes = 15; // RnF3.2: Expiración de sesión
  static const int passwordMinLength = 8;
  static const int maxLoginAttempts = 3;
  static const int lockoutDurationMinutes = 30;

  // Roles de usuario
  static const String ROLE_USER = 'user';
  static const String ROLE_ADMIN = 'admin';
  static const String ROLE_DRIVER = 'driver';

  // Estados de usuario
  static const String STATUS_ACTIVE = 'active';
  static const String STATUS_INACTIVE = 'inactive';
  static const String STATUS_LOCKED = 'locked';
  static const String STATUS_SUSPENDED = 'suspended';

  // Tipos de eventos de auditoría
  static const String EVENT_LOGIN = 'LOGIN';
  static const String EVENT_LOGOUT = 'LOGOUT';
  static const String EVENT_PAYMENT = 'PAYMENT';
  static const String EVENT_ACCOUNT_DELETION = 'ACCOUNT_DELETION';
  static const String EVENT_PASSWORD_RESET = 'PASSWORD_RESET';
  static const String EVENT_PROFILE_UPDATE = 'PROFILE_UPDATE';

  // Mensajes de error
  static const String ERROR_INVALID_EMAIL = 'Correo electrónico inválido';
  static const String ERROR_INVALID_PASSWORD =
      'La contraseña debe tener al menos 8 caracteres, una letra, un número y un carácter especial';
  static const String ERROR_ACCOUNT_LOCKED =
      'Cuenta bloqueada por múltiples intentos fallidos';
  static const String ERROR_SESSION_EXPIRED =
      'Su sesión ha expirado. Por favor, inicie sesión nuevamente';
}
