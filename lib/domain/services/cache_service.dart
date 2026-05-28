import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:crypto/crypto.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  static const String _cachePrefix = 'phase_cache_';
  static const int _maxCacheSize = 100 * 1024 * 1024; // 100MB
  static const Duration _defaultExpiration = Duration(hours: 24);
  
  final Map<String, DateTime> _cacheTimestamps = {};
  final Map<String, int> _cacheSizes = {};
  Timer? _cleanupTimer;

  // Inicialización
  void initialize() {
    _loadCacheMetadata();
    _startCleanupTimer();
  }

  // Cargar metadatos del caché
  Future<void> _loadCacheMetadata() async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = prefs.getString('cache_metadata');
    if (metadata != null) {
      final Map<String, dynamic> data = json.decode(metadata) as Map<String, dynamic>;
      _cacheTimestamps.addAll(
        (data['timestamps'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, DateTime.parse(value as String)),
        ),
      );
      _cacheSizes.addAll(
        (data['sizes'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, value as int),
        ),
      );
    }
  }

  // Guardar metadatos del caché
  Future<void> _saveCacheMetadata() async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = {
      'timestamps': _cacheTimestamps.map(
        (key, value) => MapEntry(key, value.toIso8601String()),
      ),
      'sizes': _cacheSizes,
    };
    await prefs.setString('cache_metadata', json.encode(metadata));
  }

  // Iniciar timer de limpieza
  void _startCleanupTimer() {
    _cleanupTimer = Timer.periodic(
      const Duration(minutes: 30),
      (timer) => _cleanupCache(),
    );
  }

  // Guardar en caché
  Future<void> setCache(String key, dynamic value, {Duration? expiration}) async {
    final cacheKey = _generateCacheKey(key);
    final cacheDir = await _getCacheDirectory();
    final file = File('${cacheDir.path}/$cacheKey');

    // Serializar y guardar datos
    final data = json.encode(value);
    await file.writeAsString(data);

    // Actualizar metadatos
    _cacheTimestamps[cacheKey] = DateTime.now();
    _cacheSizes[cacheKey] = data.length;
    await _saveCacheMetadata();

    // Verificar tamaño total del caché
    await _checkCacheSize();
  }

  // Obtener de caché
  Future<dynamic> getCache(String key) async {
    final cacheKey = _generateCacheKey(key);
    final cacheDir = await _getCacheDirectory();
    final file = File('${cacheDir.path}/$cacheKey');

    if (!await file.exists()) return null;

    // Verificar expiración
    if (_isExpired(cacheKey)) {
      await _removeCache(key);
      return null;
    }

    // Leer y deserializar datos
    final data = await file.readAsString();
    return json.decode(data);
  }

  // Eliminar de caché
  Future<void> removeCache(String key) async {
    await _removeCache(key);
  }

  // Eliminar caché expirado
  Future<void> _cleanupCache() async {
    // ignore: unused_local_variable
    final now = DateTime.now();
    final expiredKeys = _cacheTimestamps.entries
        .where((entry) => _isExpired(entry.key))
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      await _removeCache(key);
    }

    await _checkCacheSize();
  }

  // Verificar tamaño del caché
  Future<void> _checkCacheSize() async {
    final totalSize = _cacheSizes.values.fold<int>(0, (sum, size) => sum + size);
    if (totalSize > _maxCacheSize) {
      await _reduceCacheSize();
    }
  }

  // Reducir tamaño del caché
  Future<void> _reduceCacheSize() async {
    final sortedEntries = _cacheTimestamps.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    while (_cacheSizes.values.fold<int>(0, (sum, size) => sum + size) > _maxCacheSize) {
      if (sortedEntries.isEmpty) break;
      final oldestEntry = sortedEntries.removeAt(0);
      await _removeCache(oldestEntry.key);
    }
  }

  // Verificar expiración
  bool _isExpired(String key) {
    final timestamp = _cacheTimestamps[key];
    if (timestamp == null) return true;
    return DateTime.now().difference(timestamp) > _defaultExpiration;
  }

  // Eliminar caché
  Future<void> _removeCache(String key) async {
    final cacheKey = _generateCacheKey(key);
    final cacheDir = await _getCacheDirectory();
    final file = File('${cacheDir.path}/$cacheKey');

    if (await file.exists()) {
      await file.delete();
    }

    _cacheTimestamps.remove(cacheKey);
    _cacheSizes.remove(cacheKey);
    await _saveCacheMetadata();
  }

  // Generar clave de caché
  String _generateCacheKey(String key) {
    final bytes = utf8.encode(key);
    final hash = sha256.convert(bytes);
    return '$_cachePrefix${hash.toString()}';
  }

  // Obtener directorio de caché
  Future<Directory> _getCacheDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  // Limpiar recursos
  void dispose() {
    _cleanupTimer?.cancel();
  }
} 
