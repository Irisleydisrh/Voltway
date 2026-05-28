import 'package:voltway/domain/failures/auth_failure.dart';

/// Clase utilitaria para manejar errores de autenticación.
class AuthErrorHandler {
  /// Convierte un error en un [AuthFailure] apropiado.
  static AuthFailure handleAuthError(dynamic e) {
    final message = e.toString().toLowerCase();
    
    if (message.contains('invalid login credentials') || message.contains('password')) {
      return const AuthFailure.invalidCredentials();
    } else if (message.contains('email not confirmed')) {
      return const AuthFailure.userDataNotFound();
    } else if (message.contains('weak password')) {
      return const AuthFailure.weakPassword();
    } else if (message.contains('user already exists') || message.contains('email already in use')) {
      return const AuthFailure.emailAlreadyInUse();
    } else if (message.contains('rate limit')) {
      return const AuthFailure.tooManyRequests();
    } else if (message.contains('invalid email')) {
      return const AuthFailure.invalidEmail();
    } else if (message.contains('not allowed')) {
      return const AuthFailure.operationNotAllowed();
    } else if (message.contains('network') || message.contains('connection')) {
      return const AuthFailure.networkError();
    }
    
    return AuthFailure.serverError(e.toString());
  }
}
