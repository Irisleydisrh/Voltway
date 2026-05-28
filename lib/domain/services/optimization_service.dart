import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;


class OptimizationService {
  static final OptimizationService _instance = OptimizationService._internal();
  factory OptimizationService() => _instance;
  OptimizationService._internal();


  final Map<String, Timer> _performanceTimers = {};
  final Map<String, int> _memoryUsage = {};

  // Configuración de optimización
  static const int _maxImageSize = 1024; // 1024x1024 pixels
  static const int _maxCacheSize = 100 * 1024 * 1024; // 100MB
  static const Duration _cacheExpiration = Duration(hours: 24);

  // Inicialización
  Future<void> initialize() async {
    await _setupPerformanceMonitoring();
    await _setupMemoryMonitoring();
    await _cleanupCache();
  }

  Future<void> _setupPerformanceMonitoring() async {
    // Rendimiento monitorizado externamente o sin Firebase
  }

  // Configurar monitoreo de memoria
  Future<void> _setupMemoryMonitoring() async {
    Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkMemoryUsage();
    });
  }

  // Limpiar caché
  Future<void> _cleanupCache() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${directory.path}/cache');

      if (await cacheDir.exists()) {
        final files = await cacheDir.list().toList();
        final now = DateTime.now();

        for (var file in files) {
          if (file is File) {
            final stat = await file.stat();
            final age = now.difference(stat.modified);

            if (age > _cacheExpiration) {
              await file.delete();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error limpiando caché: $e');
    }
  }

  // Optimizar imagen
  Future<File> optimizeImage(File imageFile) async {
    try {
      var bytes = await imageFile.readAsBytes();
      var image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('No se pudo decodificar la imagen');
      }

      // Redimensionar si es necesario
      if (image.width > _maxImageSize || image.height > _maxImageSize) {
        image = img.copyResize(
          image,
          width: _maxImageSize,
          height: _maxImageSize,
          interpolation: img.Interpolation.linear,
        );
      }

      // Comprimir
      final optimizedBytes = img.encodeJpg(image, quality: 85);

      // Guardar imagen optimizada
      final optimizedFile = File('${imageFile.path}_optimized.jpg');
      await optimizedFile.writeAsBytes(optimizedBytes);

      return optimizedFile;
    } catch (e) {
      debugPrint('Error optimizando imagen: $e');
      return imageFile;
    }
  }

  // Iniciar prueba de carga
  Future<void> startLoadTest({
    required int numberOfUsers,
    required Duration duration,
    required String endpoint,
  }) async {
    final stopwatch = Stopwatch()..start();
    final futures = <Future>[];
    final results = <Map<String, dynamic>>[];

    for (var i = 0; i < numberOfUsers; i++) {
      futures.add(_simulateUser(endpoint, i, results));
    }

    await Future.wait(futures);
    stopwatch.stop();

    _analyzeLoadTestResults(results, stopwatch.elapsed);
  }

  // Simular usuario
  Future<void> _simulateUser(
      String endpoint,
      int userId,
      List<Map<String, dynamic>> results,
      ) async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await http.get(Uri.parse(endpoint));
      stopwatch.stop();

      results.add({
        'userId': userId,
        'statusCode': response.statusCode,
        'responseTime': stopwatch.elapsedMilliseconds,
        'success': response.statusCode == 200,
      });
    } catch (e) {
      stopwatch.stop();
      results.add({
        'userId': userId,
        'error': e.toString(),
        'responseTime': stopwatch.elapsedMilliseconds,
        'success': false,
      });
    }
  }

  // Analizar resultados de prueba de carga
  void _analyzeLoadTestResults(
      List<Map<String, dynamic>> results,
      Duration totalDuration,
      ) {
    final successfulRequests = results.where((r) => r['success'] == true).length;
    final failedRequests = results.length - successfulRequests;

    final responseTimes = results
        .map((r) => r['responseTime'] as int)
        .toList()
      ..sort();

    final averageResponseTime =
        responseTimes.reduce((a, b) => a + b) / responseTimes.length;
    final p95ResponseTime = responseTimes[(responseTimes.length * 0.95).floor()];
    final p99ResponseTime = responseTimes[(responseTimes.length * 0.99).floor()];

    debugPrint('''
Resultados de prueba de carga:
- Total de solicitudes: ${results.length}
- Solicitudes exitosas: $successfulRequests
- Solicitudes fallidas: $failedRequests
- Tiempo promedio de respuesta: ${averageResponseTime}ms
- P95 de tiempo de respuesta: ${p95ResponseTime}ms
- P99 de tiempo de respuesta: ${p99ResponseTime}ms
- Duración total: ${totalDuration.inSeconds} segundos
''');
  }

  // Monitorear uso de memoria
  void _checkMemoryUsage() {
    final currentUsage = ProcessInfo.currentRss;
    _memoryUsage[DateTime.now().toString()] = currentUsage;

    // Mantener solo las últimas 24 horas de datos
    final dayAgo = DateTime.now().subtract(const Duration(hours: 24));
    _memoryUsage.removeWhere((key, _) => DateTime.parse(key).isBefore(dayAgo));

    // Alertar si el uso de memoria es alto
    if (currentUsage > _maxCacheSize) {
      _cleanupCache();
    }
  }

  // Iniciar medición de rendimiento
  void startPerformanceMeasurement(String operationName) {
    _performanceTimers[operationName] = Timer(const Duration(seconds: 30), () {
      debugPrint('Operación $operationName excedió el tiempo límite');
    });
  }

  // Detener medición de rendimiento
  void stopPerformanceMeasurement(String operationName) {
    _performanceTimers[operationName]?.cancel();
    _performanceTimers.remove(operationName);
  }

  // Limpiar recursos
  void dispose() {
    for (var timer in _performanceTimers.values) {
      timer.cancel();
    }
    _performanceTimers.clear();
    _memoryUsage.clear();
  }
}
