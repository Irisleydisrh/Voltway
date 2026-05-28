import 'package:postgres/postgres.dart';

class DatabaseConnection {
  Connection? _connection;

  Future<void> initialize({
    String host = 'localhost',
    int port = 5432,
    String database = 'voltway_db',
    String username = 'voltway_app',
    String password = 'admin123',
    bool useSSL = false,
  }) async {
    _connection = await Connection.open(
      Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: ConnectionSettings(
        sslMode: useSSL ? SslMode.require : SslMode.disable,
      ),
    );
  }

  Future<Connection> get connection async {
    if (_connection == null) {
      throw StateError('Database not initialized. Call initialize() first.');
    }
    return _connection!;
  }

  Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }

  Future<Result> execute(
    String query, {
    Map<String, dynamic>? substitutionValues,
  }) async {
    final conn = await connection;
    return conn.execute(
      Sql.named(query),
      parameters: substitutionValues,
    );
  }

  Future<T> transaction<T>(
    Future<T> Function(Session session) operation,
  ) async {
    final conn = await connection;
    return conn.runTx((session) async => operation(session));
  }

  // Compatibility helpers to minimize changes in services
  Future<List<List<dynamic>>> query(
    String query, {
    Map<String, dynamic>? substitutionValues,
  }) async {
    final conn = await connection;
    final result = await conn.execute(
      Sql.named(query),
      parameters: substitutionValues,
    );
    return result.map((row) => row.toList()).toList();
  }
}

extension SessionCompatibility on Session {
  Future<List<List<dynamic>>> query(
    String query, {
    Map<String, dynamic>? substitutionValues,
  }) async {
    final result = await execute(
      Sql.named(query),
      parameters: substitutionValues,
    );
    return result.map((row) => row.toList()).toList();
  }
}
