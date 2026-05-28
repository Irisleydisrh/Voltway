import 'package:voltway/core/constants/app_constants.dart';

/// Clase utilitaria para validación de entradas del usuario.
/// 
/// Proporciona métodos estáticos para validar diferentes tipos de datos
/// antes de enviarlos al servidor.
class InputValidators {
  /// Valida el formato de un email.
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  /// Valida que la contraseña cumpla con los requisitos mínimos:
  /// - Al menos 8 caracteres
  /// - Al menos una letra
  /// - Al menos un número
  /// - Al menos un carácter especial
  static bool isValidPassword(String password) {
    return password.length >= AppConstants.passwordMinLength &&
           RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$').hasMatch(password);
  }

  /// Valida que el nombre tenga al menos 2 caracteres y no más de 50
  static bool isValidName(String name) {
    return name.length >= 2 && name.length <= 50;
  }

  /// Valida que el número de teléfono tenga el formato correcto
  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[\d\s-]{10,}$').hasMatch(phone);
  }

  /// Valida que el código postal tenga el formato correcto
  static bool isValidPostalCode(String postalCode) {
    return RegExp(r'^\d{5}(?:[-\s]\d{4})?$').hasMatch(postalCode);
  }

  /// Valida que el texto no contenga caracteres especiales peligrosos
  static bool isValidText(String text) {
    const invalidChars = '<>{}[]"\';';
    return !text.split('').any((char) => invalidChars.contains(char));
  }

  /// Valida que el nombre de usuario cumpla con el formato requerido
  static bool isValidUsername(String username) {
    return RegExp(r'^[a-zA-Z0-9_-]{3,16}$').hasMatch(username);
  }

  /// Valida una URL
  static bool isValidUrl(String url) {
    return RegExp(r'^https?:\/\/([\w-]+\.)+[\w-]+(\/[\w-./?%&=]*)?$').hasMatch(url);
  }

  /// Verifica si una cadena contiene inyección SQL básica
  static bool hasSqlInjection(String input) {
    return RegExp(r'(\b(SELECT|INSERT|UPDATE|DELETE|DROP|UNION)\b)|(--)|(;)').hasMatch(input.toUpperCase());
  }

  /// Verifica la fortaleza de una contraseña y retorna un puntaje
  static int passwordStrength(String password) {
    int score = 0;
    
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    
    return score;
  }
} 
