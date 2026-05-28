import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  final _storage = const FlutterSecureStorage();
  final _connectivity = Connectivity();

  final List<Map<String, dynamic>> _activityLog = [];

  static const int maxLoginAttempts = 3;
  static const int sessionTimeoutMinutes = 15;
  static const int minPasswordLength = 8;

  // Validar email con regex
  bool validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // Validar contraseña fuerte
  bool validatePassword(String password) {
    return password.length >= minPasswordLength &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  // Escape básico para prevenir XSS en inputs
  String escapeHtml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }

  // Hash SHA-256 (útil para hashing local, no reemplaza backend)
  String generateHash(String input) {
    final bytes = utf8.encode(input);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Inicia sesión guardando datos seguros localmente
  Future<void> startSession(String userId) async {
    final nowIso = DateTime.now().toIso8601String();
    final sessionData = {
      'userId': userId,
      'startTime': nowIso,
      'lastActivity': nowIso,
      'loginAttempts': 0,
    };
    await _storage.write(key: 'session', value: json.encode(sessionData));
    _logActivity('SESSION_START', userId);
  }

  // Termina sesión y limpia datos
  Future<void> endSession() async {
    final sessionData = await _storage.read(key: 'session');
    if (sessionData != null) {
      final data = json.decode(sessionData) as Map<String, dynamic>;
      _logActivity('SESSION_END', data['userId'] as String);
    }
    await _storage.delete(key: 'session');
  }

  // Verifica si la sesión sigue activa según timeout
  Future<bool> isSessionValid() async {
    final sessionData = await _storage.read(key: 'session');
    if (sessionData == null) return false;

    final data = json.decode(sessionData) as Map<String, dynamic>;
    final lastActivity = DateTime.parse(data['lastActivity'] as String);
    final now = DateTime.now();

    return now.difference(lastActivity).inMinutes < sessionTimeoutMinutes;
  }

  // Actualiza la última actividad de sesión
  Future<void> updateLastActivity() async {
    final sessionDataRaw = await _storage.read(key: 'session');
    if (sessionDataRaw == null) return;

    final data = json.decode(sessionDataRaw) as Map<String, dynamic>;
    data['lastActivity'] = DateTime.now().toIso8601String();
    await _storage.write(key: 'session', value: json.encode(data));
  }

  // Registro local de actividad
  void _logActivity(String action, String userId) {
    _activityLog.add({
      'timestamp': DateTime.now().toIso8601String(),
      'action': action,
      'userId': userId,
    });
  }

  List<Map<String, dynamic>> getActivityLog() {
    return List.unmodifiable(_activityLog);
  }

  // Validación básica de token JWT (no sustituye backend)
  bool isTokenValid(String token) {
    try {
      return !JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }

  // Limpieza de datos sensibles
  Future<void> clearSensitiveData() async {
    await _storage.deleteAll();
  }

  // Verificar conexión de red (para evitar operaciones sin conexión)
  Future<bool> hasNetworkConnection() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }

  // Control local de intentos de login (solo referencia)
  Future<bool> registerLoginAttempt(String userId) async {
    final sessionDataRaw = await _storage.read(key: 'session');
    if (sessionDataRaw == null) return false;

    final data = json.decode(sessionDataRaw) as Map<String, dynamic>;
    int attempts = (data['loginAttempts'] as num?)?.toInt() ?? 0;
    attempts++;

    if (attempts > maxLoginAttempts) {
      _logActivity('LOGIN_BLOCKED', userId);
      return false;
    } else {
      data['loginAttempts'] = attempts;
      await _storage.write(key: 'session', value: json.encode(data));
      _logActivity('LOGIN_ATTEMPT', userId);
      return true;
    }
  }

  Future<void> initialize() async {
    // Initialization is not needed for FlutterSecureStorage in this way
    await _setupSecurityPolicies();
    await _setupEncryption();
    await _setupAuthentication();
  }

  Future<void> _setupSecurityPolicies() async {
    // Implementar políticas de seguridad
    debugPrint('Setting up security policies...');
  }

  Future<void> _setupEncryption() async {
    // Configurar encriptación
    debugPrint('Setting up encryption...');
  }

  Future<void> _setupAuthentication() async {
    // Configurar autenticación
    debugPrint('Setting up authentication...');
  }

  void performSecurityCheck() {
    // TODO: Implement security checks
  }

  // Métodos para el manejo seguro de datos
  Future<void> saveSecureData(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> getSecureData(String key) async {
    return await _storage.read(key: key);
  }

  Future<void> deleteSecureData(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> clearAllSecureData() async {
    await _storage.deleteAll();
  }
}
