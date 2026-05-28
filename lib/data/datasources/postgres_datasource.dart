import 'package:postgres/postgres.dart';
import 'package:voltway/core/config/database_config.dart';

/// [PostgresDatasource] — Fuente de datos principal de la aplicación.
///
/// Abre y gestiona una conexión persistente a la base de datos PostgreSQL
/// usando las credenciales definidas en [DatabaseConfig].
///
/// **Patrón**: Singleton — una sola instancia gestiona la conexión durante
/// todo el ciclo de vida de la app.
///
/// Uso:
/// ```dart
/// final result = await datasource.query(
///   'SELECT * FROM users WHERE id = @id',
///   substitutionValues: {'id': userId},
/// );
/// ```
class PostgresDatasource {
  Connection? _connection;

  /// Devuelve la conexión activa, abriéndola si no existe todavía.
  Future<Connection> get connection async {
    if (_connection != null) {
      return _connection!;
    }

    _connection = await Connection.open(
      Endpoint(
        host: DatabaseConfig.host,
        port: DatabaseConfig.port,
        database: DatabaseConfig.database,
        username: DatabaseConfig.username,
        password: DatabaseConfig.password,
      ),
      settings: ConnectionSettings(
        sslMode: const bool.fromEnvironment('PRODUCTION', defaultValue: false)
            ? SslMode.require
            : SslMode.disable,
      ),
    );

    return _connection!;
  }

  /// Cierra la conexión a la base de datos y libera los recursos.
  Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }

  /// Ejecuta una consulta SQL con parámetros nombrados.
  ///
  /// [fmtString] — SQL con marcadores `@nombre`.
  /// [substitutionValues] — Mapa de valores a sustituir.
  ///
  /// Devuelve un [Result] con las filas resultantes.
  Future<Result> query(String fmtString,
      {Map<String, dynamic>? substitutionValues}) async {
    final conn = await connection;
    return await conn.execute(
      Sql.named(fmtString),
      parameters: substitutionValues,
    );
  }
}
