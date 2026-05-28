import 'dart:async';
import 'package:postgres/postgres.dart';

/// ConnectionPool — Pool de conexiones PostgreSQL optimizado
///
/// Características:
/// - Pre-calentamiento de conexiones
/// - Reutilización de conexiones
/// - Balanceo de carga automático
/// - Timeouts configurables
/// - Métricas de rendimiento
class ConnectionPool {
  final String host;
  final int port;
  final String database;
  final String username;
  final String password;
  final int maxConnections;
  final int minConnections;
  final Duration connectionTimeout;
  final Duration queryTimeout;

  final List<Connection> _available = [];
  final List<Connection> _inUse = [];
  bool _isInitialized = false;
  bool _isShuttingDown = false;

  ConnectionPool({
    required this.host,
    required this.port,
    required this.database,
    required this.username,
    required this.password,
    this.maxConnections = 20,
    this.minConnections = 5,
    this.connectionTimeout = const Duration(seconds: 10),
    this.queryTimeout = const Duration(seconds: 30),
  });

  /// Inicializa el pool con conexiones iniciales
  Future<void> initialize() async {
    if (_isInitialized) return;

    print('Inicializando connection pool...');

    // Pre-calentar el pool con conexiones mínimas
    for (int i = 0; i < minConnections; i++) {
      try {
        final conn = await _createConnection();
        _available.add(conn);
      } catch (e) {
        print('Warning: Error creating initial connection $i: $e');
      }
    }

    _isInitialized = true;
    print('Connection pool inicializado con ${_available.length} conexiones');
  }

  /// Crea una nueva conexión
  Future<Connection> _createConnection() async {
    return Connection.open(
      Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: const ConnectionSettings(
        sslMode: SslMode.disable,
      ),
    );
  }

  /// Obtiene una conexión del pool
  Future<Connection> getConnection() async {
    if (_isShuttingDown) {
      throw StateError('Connection pool is shutting down');
    }

    // Intentar obtener una conexión disponible
    if (_available.isNotEmpty) {
      final conn = _available.removeLast();

      // Verificar que la conexión sigue viva
      try {
        // Ejecutar una consulta simple para verificar
        await conn.execute('SELECT 1');
        _inUse.add(conn);
        return conn;
      } catch (e) {
        // La conexión murió, crear una nueva
        print('Connection died, creating new one');
        try {
          final newConn = await _createConnection();
          _inUse.add(newConn);
          return newConn;
        } catch (e) {
          // Si no podemos crear, intentar con las disponibles
          return _getConnectionWithRetry();
        }
      }
    }

    // Verificar si podemos crear más conexiones
    if (_inUse.length < maxConnections) {
      try {
        final conn = await _createConnection();
        _inUse.add(conn);
        return conn;
      } catch (e) {
        return _getConnectionWithRetry();
      }
    }

    // Esperar y reintentar
    return _getConnectionWithRetry();
  }

  /// Obtiene conexión con reintentos
  Future<Connection> _getConnectionWithRetry({int maxRetries = 3}) async {
    for (int i = 0; i < maxRetries; i++) {
      await Future.delayed(Duration(milliseconds: 100 * (i + 1)));

      if (_available.isNotEmpty) {
        final conn = _available.removeLast();
        _inUse.add(conn);
        return conn;
      }

      if (_inUse.length < maxConnections) {
        try {
          final conn = await _createConnection();
          _inUse.add(conn);
          return conn;
        } catch (e) {
          continue;
        }
      }
    }

    //Último intento: forzar una conexión nueva aunque exceda el límite
    try {
      final conn = await _createConnection();
      _inUse.add(conn);
      return conn;
    } catch (e) {
      throw Exception('Failed to get connection after $maxRetries retries: $e');
    }
  }

  /// Devuelve una conexión al pool
  void returnConnection(Connection conn) {
    if (_isShuttingDown) {
      conn.close();
      return;
    }

    _inUse.remove(conn);

    // Si el pool no está lleno, devolver la conexión
    // Sino, cerrar la conexión para no mantener recursos innecesarios
    if (_available.length < maxConnections) {
      _available.add(conn);
    } else {
      conn.close();
    }
  }

  /// Ejecuta una operación con una conexión del pool
  Future<T> runInConnection<T>(
    Future<T> Function(Connection connection) operation,
  ) async {
    final conn = await getConnection();
    try {
      return await operation(conn);
    } finally {
      returnConnection(conn);
    }
  }

  /// Cierra todas las conexiones
  Future<void> closeAll() async {
    _isShuttingDown = true;

    // Cerrar todas las conexiones disponibles
    for (final conn in _available) {
      try {
        await conn.close();
      } catch (e) {
        print('Error closing available connection: $e');
      }
    }
    _available.clear();

    // Cerrar todas las conexiones en uso
    for (final conn in _inUse) {
      try {
        await conn.close();
      } catch (e) {
        print('Error closing in-use connection: $e');
      }
    }
    _inUse.clear();

    _isInitialized = false;
    print('Connection pool cerrado');
  }

  /// Obtiene métricas del pool
  Map<String, dynamic> get metrics => {
        'available': _available.length,
        'inUse': _inUse.length,
        'maxConnections': maxConnections,
        'minConnections': minConnections,
        'totalCapacity': maxConnections,
        'utilization': _inUse.length / maxConnections,
      };

  /// Verifica la salud del pool
  Future<bool> healthCheck() async {
    try {
      final conn = await getConnection();
      await conn.execute('SELECT 1');
      returnConnection(conn);
      return true;
    } catch (e) {
      print('Health check failed: $e');
      return false;
    }
  }

  /// Limpia conexiones zombie
  Future<void> cleanup() async {
    final toClose = <Connection>[];

    for (final conn in _available) {
      try {
        await conn.execute('SELECT 1');
      } catch (e) {
        toClose.add(conn);
      }
    }

    for (final conn in toClose) {
      _available.remove(conn);
      await conn.close();
    }

    if (toClose.isNotEmpty) {
      print('Cerradas $toClose conexiones zombie');
    }
  }
}
