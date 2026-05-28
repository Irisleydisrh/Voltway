import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';

class PerformanceService {
  static final PerformanceService _instance = PerformanceService._internal();
  factory PerformanceService() => _instance;
  PerformanceService._internal();

  // Claves para SharedPreferences
  static const String _keyTargetFPS = 'target_fps';
  static const String _keySessionTimeoutMinutes = 'session_timeout_minutes';

  // Variables configurables (pueden cargarse y guardarse)
  int targetFPS = 60;
  int maxConcurrentUsers = 3000;
  int sessionTimeoutMinutes = 15;
  static const int responseTimeThreshold = 2000; // 2 segundos en ms
  static const int visualFeedbackThreshold = 100; // 100ms

  // Métricas de rendimiento
  final ValueNotifier<double> _currentFPS = ValueNotifier(0.0);
  final ValueNotifier<int> _activeUsers = ValueNotifier(0);
  final ValueNotifier<DateTime> _lastUserActivity = ValueNotifier(DateTime.now());

  // Getters para exponer métricas
  ValueNotifier<double> get currentFPS => _currentFPS;
  ValueNotifier<int> get activeUsers => _activeUsers;
  ValueNotifier<DateTime> get lastUserActivity => _lastUserActivity;

  // Inicialización del servicio
  void initialize() {
    _loadPerformanceSettings();
    _startActivityMonitoring();
    WidgetsBinding.instance.addTimingsCallback(_updateFPS);
  }

  // Actualiza FPS basado en FrameTiming
  void _updateFPS(List<FrameTiming> timings) {
    if (timings.isEmpty) return;
    final frameTime = timings.last.totalSpan.inMilliseconds;
    final fps = 1000 / frameTime;
    _currentFPS.value = fps;
  }

  // Monitoreo de actividad para timeout de sesión
  void _startActivityMonitoring() {
    _lastUserActivity.addListener(() {
      final now = DateTime.now();
      final difference = now.difference(_lastUserActivity.value);
      if (difference.inMinutes >= sessionTimeoutMinutes) {
        _handleSessionTimeout();
      }
    });
  }

  // Lógica a ejecutar cuando la sesión expira
  void _handleSessionTimeout() {
    // Aquí puedes cerrar sesión, mostrar alerta, etc.
    debugPrint('Sesión expirada por inactividad.');
  }

  // Actualiza el timestamp de última actividad del usuario
  void updateUserActivity() {
    _lastUserActivity.value = DateTime.now();
  }

  // Actualiza la cantidad de usuarios concurrentes activos
  void updateConcurrentUsers(int count) {
    _activeUsers.value = count;
  }

  // Verifica si el rendimiento está dentro de los parámetros aceptables
  bool isPerformanceAcceptable() {
    return _currentFPS.value >= targetFPS &&
        _activeUsers.value <= maxConcurrentUsers;
  }

  // Carga configuración guardada en SharedPreferences
  Future<void> _loadPerformanceSettings() async {
    final prefs = await SharedPreferences.getInstance();
    targetFPS = prefs.getInt(_keyTargetFPS) ?? targetFPS;
    sessionTimeoutMinutes = prefs.getInt(_keySessionTimeoutMinutes) ?? sessionTimeoutMinutes;
  }

  // Guarda configuración actual en SharedPreferences
  Future<void> savePerformanceSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTargetFPS, targetFPS);
    await prefs.setInt(_keySessionTimeoutMinutes, sessionTimeoutMinutes);
  }

  // Limpieza de recursos
  void dispose() {
    _currentFPS.dispose();
    _activeUsers.dispose();
    _lastUserActivity.dispose();
  }
}
