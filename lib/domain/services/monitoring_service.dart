import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';

class MonitoringService {
  static final MonitoringService _instance = MonitoringService._internal();
  factory MonitoringService() => _instance;
  MonitoringService._internal();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Connectivity _connectivity = Connectivity();
  Timer? _performanceTimer;
  Timer? _memoryTimer;
  Timer? _networkTimer;

  // Métricas de rendimiento
  final ValueNotifier<double> _currentFPS = ValueNotifier(0.0);
  final ValueNotifier<int> _memoryUsage = ValueNotifier(0);
  final ValueNotifier<bool> _isNetworkAvailable = ValueNotifier(true);
  final ValueNotifier<int> _activeConnections = ValueNotifier(0);
  final ValueNotifier<double> _responseTime = ValueNotifier(0.0);

  // Límites y umbrales
  static const int maxMemoryUsageMB = 500;
  static const int maxConcurrentConnections = 30000;
  static const int maxResponseTimeMs = 2000;
  static const int performanceCheckIntervalMs = 1000;
  static const int memoryCheckIntervalMs = 5000;
  static const int networkCheckIntervalMs = 3000;

  // Inicialización
  void initialize() {
    _setupDeviceInfo();
    _setupConnectivity();
    _startPerformanceMonitoring();
    _startMemoryMonitoring();
    _startNetworkMonitoring();
  }

  // Configuración de información del dispositivo
  Future<void> _setupDeviceInfo() async {
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      _checkDeviceCompatibility(androidInfo.version.sdkInt);
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      _checkDeviceCompatibility(
          int.parse(iosInfo.systemVersion.split('.').first));
    }
  }

  // Verificación de compatibilidad del dispositivo
  void _checkDeviceCompatibility(int sdkVersion) {
    if (Platform.isAndroid && sdkVersion < 26) {
      throw Exception('Android 8.0 (API 26) o superior es requerido');
    } else if (Platform.isIOS && sdkVersion < 12) {
      throw Exception('iOS 12 o superior es requerido');
    }
  }

  // Configuración de conectividad
  Future<void> _setupConnectivity() async {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // Usa results.first o itera sobre la lista según necesites
      final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
      _isNetworkAvailable.value = result != ConnectivityResult.none;
    });
  }

  // Monitoreo de rendimiento
  void _startPerformanceMonitoring() {
    _performanceTimer = Timer.periodic(
      const Duration(milliseconds: performanceCheckIntervalMs),
      (timer) async {
        final startTime = DateTime.now();

        // Medir FPS
        final fps = await _measureFPS();
        _currentFPS.value = fps;

        // Medir tiempo de respuesta
        final responseTime =
            DateTime.now().difference(startTime).inMilliseconds;
        _responseTime.value = responseTime.toDouble();

        // Verificar límites
        _checkPerformanceLimits();
      },
    );
  }

  // Monitoreo de memoria
  void _startMemoryMonitoring() {
    _memoryTimer = Timer.periodic(
      const Duration(milliseconds: memoryCheckIntervalMs),
      (timer) async {
        final memoryInfo = await _getMemoryInfo();
        _memoryUsage.value = memoryInfo;

        if (memoryInfo > maxMemoryUsageMB) {
          _handleMemoryWarning();
        }
      },
    );
  }

  // Monitoreo de red
  void _startNetworkMonitoring() {
    _networkTimer = Timer.periodic(
      const Duration(milliseconds: networkCheckIntervalMs),
      (timer) async {
        final connectionCount = await _getActiveConnections();
        _activeConnections.value = connectionCount;

        if (connectionCount > maxConcurrentConnections) {
          _handleConnectionLimit();
        }
      },
    );
  }

  // Medición de FPS
  Future<double> _measureFPS() async {
    // Implementar medición de FPS
    return 60.0;
  }

  // Obtención de información de memoria
  Future<int> _getMemoryInfo() async {
    // Implementar obtención de información de memoria
    return 0;
  }

  // Obtención de conexiones activas
  Future<int> _getActiveConnections() async {
    // Implementar conteo de conexiones activas
    return 0;
  }

  // Verificación de límites de rendimiento
  void _checkPerformanceLimits() {
    if (_currentFPS.value < 60) {
      _handleLowPerformance();
    }

    if (_responseTime.value > maxResponseTimeMs) {
      _handleSlowResponse();
    }
  }

  // Manejo de advertencia de memoria
  void _handleMemoryWarning() {
    // Implementar limpieza de caché y recursos
  }

  // Manejo de límite de conexiones
  void _handleConnectionLimit() {
    // Implementar estrategia de rate limiting
  }

  // Manejo de bajo rendimiento
  void _handleLowPerformance() {
    // Implementar optimizaciones
  }

  // Manejo de respuesta lenta
  void _handleSlowResponse() {
    // Implementar optimizaciones de red
  }

  // Limpieza de recursos
  void dispose() {
    _performanceTimer?.cancel();
    _memoryTimer?.cancel();
    _networkTimer?.cancel();
    _currentFPS.dispose();
    _memoryUsage.dispose();
    _isNetworkAvailable.dispose();
    _activeConnections.dispose();
    _responseTime.dispose();
  }

  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await _deviceInfo.androidInfo;
        return {
          'platform': 'android',
          'version': androidInfo.version.release,
          'sdk': androidInfo.version.sdkInt,
          'brand': androidInfo.brand,
          'model': androidInfo.model,
        };
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return {
          'platform': 'ios',
          'version': iosInfo.systemVersion,
          'name': iosInfo.name,
          'model': iosInfo.model,
        };
      }
      return {'platform': 'unknown'};
    } on PlatformException {
      return {'platform': 'error'};
    }
  }

  Future<void> logError(Exception error, StackTrace stackTrace) async {
    final deviceInfo = await getDeviceInfo();
    
    // In a production environment, you would send this to a logging service
    // For now, we'll use debugPrint which is better than print for development
    if (kDebugMode) {
      debugPrint('Error occurred on device: $deviceInfo');
      debugPrint('Error: ${error.toString()}');
      debugPrint('StackTrace: ${stackTrace.toString()}');
    }
  }
}
