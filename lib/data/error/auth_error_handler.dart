import 'package:voltway/domain/failures/auth_failure.dart';

class AuthErrorHandler {
  static AuthFailure handleAuthError(dynamic error) {
    final String message = error.toString().toLowerCase();
    
    if (message.contains('invalid login credentials') || message.contains('password')) {
      return const AuthFailure.invalidCredentials();
    } else if (message.contains('user not found')) {
      return const AuthFailure.userDataNotFound();
    } else if (message.contains('email already in use') || message.contains('user already exists')) {
      return const AuthFailure.emailAlreadyInUse();
    } else if (message.contains('invalid email')) {
      return const AuthFailure.invalidEmail();
    } else if (message.contains('weak password')) {
      return const AuthFailure.weakPassword();
    } else if (message.contains('not permitted') || message.contains('not allowed')) {
      return const AuthFailure.operationNotAllowed();
    } else if (message.contains('network') || message.contains('connection')) {
      return const AuthFailure.networkError();
    }
    
    return AuthFailure.serverError(error.toString());
  }
}
