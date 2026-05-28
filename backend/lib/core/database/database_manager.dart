import 'dart:async';
import 'package:postgres/postgres.dart';

/// DatabaseManager — Gestor centralizado de base de datos con auto-migración
///
/// Funcionalidades:
/// - Auto-creación de tablas si no existen
/// - Auto-reparación si se borran tablas manualmente
/// - Migraciones incrementales con versionado
/// - Verificación de integridad post-migración
/// - Rollback automático en caso de fallo
class DatabaseManager {
  final Connection _connection;
  static final int _schemaVersion = 3;

  DatabaseManager(this._connection);

  /// Inicializa la base de datos ejecutando todas las migraciones
  /// Este método se llama al iniciar la aplicación
  Future<void> initialize() async {
    await _ensureExtensions();
    await _ensureSchemaVersionTable();
    final currentVersion = await _getCurrentSchemaVersion();

    if (currentVersion < _schemaVersion) {
      await _runMigrations(currentVersion);
    }

    await _verifyIntegrity();
  }

  /// Asegura que las extensiones necesarias estén instaladas
  Future<void> _ensureExtensions() async {
    await _connection.execute('''
      CREATE EXTENSION IF NOT EXISTS "uuid-ossp"
    ''');

    try {
      await _connection.execute('''
        CREATE EXTENSION IF NOT EXISTS "postgis"
      ''');
    } catch (e) {
      // PostGIS puede no estar disponible en algunos entornos
      print('PostGIS no disponible: $e');
    }
  }

  /// Verifica y crea todas las tablas automáticamente
  /// Si una tabla fue borrada manualmente, se recrea
  Future<void> ensureTablesExist() async {
    final existingTables = await _getExistingTables();
    final requiredTables = _getRequiredTables();

    for (final table in requiredTables) {
      if (!existingTables.contains(table['name'])) {
        await _createTable(table);
        print('Tabla ${table['name']} creada automáticamente');
      }
    }

    // Ejecutar verificación de integridad
    await _verifyIntegrity();
  }

  /// Obtiene todas las tablas existentes en la base de datos
  Future<List<String>> _getExistingTables() async {
    final result = await _connection.execute('''
      SELECT tablename 
      FROM pg_tables 
      WHERE schemaname = 'public'
    ''');
    return result.map((row) => row[0] as String).toList();
  }

  /// Define todas las tablas requeridas por la aplicación
  List<Map<String, dynamic>> _getRequiredTables() {
    return [
      _usersTable,
      _rolesTable,
      _userRolesTable,
      _connectorTypesTable,
      _vehiclesTable,
      _operatorsTable,
      _stationsTable,
      _chargersTable,
      _chargerConnectorsTable,
      _reservationsTable,
      _chargingSessionsTable,
      _paymentMethodsTable,
      _paymentsTable,
      _favoritesTable,
      _reviewsTable,
      _notificationsTable,
      _stationStatsTable,
      _userSearchHistoryTable,
      _paymentLogsTable,
    ];
  }

  /// Tabla de usuarios
  Map<String, dynamic> get _usersTable => {
        'name': 'users',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      email VARCHAR(255) UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      name VARCHAR(255),
      phone VARCHAR(50),
      avatar_url TEXT,
      is_active BOOLEAN DEFAULT TRUE,
      email_verified BOOLEAN DEFAULT FALSE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
      CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at);
      CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);
    '''
      };

  /// Tabla de roles
  Map<String, dynamic> get _rolesTable => {
        'name': 'roles',
        'columns': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(50) UNIQUE NOT NULL,
      description TEXT,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_roles_name ON roles(name);
    '''
      };

  /// Tabla de usuarios_roles
  Map<String, dynamic> get _userRolesTable => {
        'name': 'user_roles',
        'columns': '''
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      role_id INTEGER REFERENCES roles(id) ON DELETE CASCADE,
      assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, role_id)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON user_roles(user_id);
    '''
      };

  /// Tabla de tipos de conectores
  Map<String, dynamic> get _connectorTypesTable => {
        'name': 'connector_types',
        'columns': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(50) UNIQUE NOT NULL,
      power_type VARCHAR(50),
      max_power_kw DECIMAL(6,2),
      description TEXT,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_connector_types_name ON connector_types(name);
    '''
      };

  /// Tabla de vehículos
  Map<String, dynamic> get _vehiclesTable => {
        'name': 'vehicles',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      brand VARCHAR(100),
      model VARCHAR(100),
      year INTEGER,
      license_plate VARCHAR(20),
      battery_capacity DECIMAL(6,2),
      connector_type_id INTEGER REFERENCES connector_types(id),
      color VARCHAR(50),
      nickname VARCHAR(100),
      is_active BOOLEAN DEFAULT TRUE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT vehicles_valid_year CHECK (year >= 1900 AND year <= EXTRACT(YEAR FROM CURRENT_DATE) + 1),
      CONSTRAINT vehicles_valid_battery CHECK (battery_capacity > 0)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON vehicles(user_id);
      CREATE INDEX IF NOT EXISTS idx_vehicles_connector_type ON vehicles(connector_type_id);
    '''
      };

  /// Tabla de operadores
  Map<String, dynamic> get _operatorsTable => {
        'name': 'operators',
        'columns': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(255) UNIQUE NOT NULL,
      website TEXT,
      contact_email VARCHAR(255),
      contact_phone VARCHAR(50),
      is_active BOOLEAN DEFAULT TRUE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_operators_name ON operators(name);
    '''
      };

  /// Tabla de estaciones (PostGIS)
  Map<String, dynamic> get _stationsTable => {
        'name': 'stations',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      osm_id BIGINT UNIQUE,
      source VARCHAR(50) DEFAULT 'manual',
      name VARCHAR(255) NOT NULL,
      location GEOGRAPHY(POINT, 4326),
      address TEXT,
      operator_id INTEGER REFERENCES operators(id),
      total_spots INTEGER NOT NULL DEFAULT 0,
      available_spots INTEGER NOT NULL DEFAULT 0,
      estimated_wait_time INTEGER NOT NULL DEFAULT 0,
      status VARCHAR(50) NOT NULL DEFAULT 'available',
      description TEXT,
      operating_hours JSONB,
      pricing JSONB,
      amenities TEXT[],
      is_active BOOLEAN DEFAULT TRUE,
      last_updated TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT stations_valid_spots CHECK (available_spots >= 0 AND available_spots <= total_spots),
      CONSTRAINT stations_valid_status CHECK (status IN ('available', 'partially_occupied', 'full', 'maintenance', 'offline'))
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_stations_location ON stations USING GIST (location);
      CREATE INDEX IF NOT EXISTS idx_stations_status ON stations(status);
      CREATE INDEX IF NOT EXISTS idx_stations_operator ON stations(operator_id);
      CREATE INDEX IF NOT EXISTS idx_stations_osm_id ON stations(osm_id);
    '''
      };

  /// Tabla de cargadores
  Map<String, dynamic> get _chargersTable => {
        'name': 'chargers',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      charger_number VARCHAR(50),
      max_power_kw DECIMAL(6,2) NOT NULL,
      status VARCHAR(50) NOT NULL DEFAULT 'available',
      model VARCHAR(255),
      manufacturer VARCHAR(255),
      installation_date DATE,
      last_maintenance DATE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT chargers_valid_status CHECK (status IN ('available', 'occupied', 'maintenance', 'offline')),
      CONSTRAINT chargers_valid_power CHECK (max_power_kw > 0)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_chargers_station_id ON chargers(station_id);
      CREATE INDEX IF NOT EXISTS idx_chargers_status ON chargers(status);
    '''
      };

  /// Tabla de conectores de cargador
  Map<String, dynamic> get _chargerConnectorsTable => {
        'name': 'charger_connectors',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      charger_id UUID NOT NULL REFERENCES chargers(id) ON DELETE CASCADE,
      connector_type_id INTEGER NOT NULL REFERENCES connector_types(id),
      max_power_kw DECIMAL(6,2),
      status VARCHAR(50) NOT NULL DEFAULT 'available',
      cable_attached BOOLEAN DEFAULT FALSE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT connectors_valid_status CHECK (status IN ('available', 'occupied', 'maintenance'))
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_charger_id ON charger_connectors(charger_id);
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_type ON charger_connectors(connector_type_id);
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_status ON charger_connectors(status);
    '''
      };

  /// Tabla de reservas
  Map<String, dynamic> get _reservationsTable => {
        'name': 'reservations',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      charger_connector_id UUID NOT NULL REFERENCES charger_connectors(id) ON DELETE CASCADE,
      station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      station_name VARCHAR(255) NOT NULL,
      vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
      start_time TIMESTAMP WITH TIME ZONE NOT NULL,
      end_time TIMESTAMP WITH TIME ZONE NOT NULL,
      duration INTEGER NOT NULL,
      status VARCHAR(50) NOT NULL DEFAULT 'pending',
      notes TEXT,
      estimated_cost DECIMAL(10,2),
      actual_cost DECIMAL(10,2),
      energy_delivered DECIMAL(8,2),
      cancellation_reason TEXT,
      cancelled_at TIMESTAMP WITH TIME ZONE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT reservations_valid_duration CHECK (duration > 0),
      CONSTRAINT reservations_valid_times CHECK (end_time > start_time),
      CONSTRAINT reservations_valid_status CHECK (status IN ('pending', 'confirmed', 'active', 'completed', 'cancelled', 'no_show'))
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_reservations_user_id ON reservations(user_id);
      CREATE INDEX IF NOT EXISTS idx_reservations_station_id ON reservations(station_id);
      CREATE INDEX IF NOT EXISTS idx_reservations_status ON reservations(status);
      CREATE INDEX IF NOT EXISTS idx_reservations_start_time ON reservations(start_time);
    '''
      };

  /// Tabla de sesiones de carga
  Map<String, dynamic> get _chargingSessionsTable => {
        'name': 'charging_sessions',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      reservation_id UUID REFERENCES reservations(id) ON DELETE SET NULL,
      charger_connector_id UUID NOT NULL REFERENCES charger_connectors(id) ON DELETE CASCADE,
      vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
      station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      connector_type_id INTEGER REFERENCES connector_types(id),
      start_time TIMESTAMP WITH TIME ZONE NOT NULL,
      end_time TIMESTAMP WITH TIME ZONE,
      duration INTEGER,
      energy_delivered DECIMAL(8,2),
      cost DECIMAL(10,2),
      status VARCHAR(50) NOT NULL DEFAULT 'active',
      power_curve JSONB,
      max_power DECIMAL(6,2),
      average_power DECIMAL(6,2),
      efficiency DECIMAL(5,2),
      start_soc DECIMAL(5,2),
      end_soc DECIMAL(5,2),
      notes TEXT,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT sessions_valid_status CHECK (status IN ('active', 'completed', 'interrupted', 'failed')),
      CONSTRAINT sessions_valid_soc CHECK (start_soc >= 0 AND start_soc <= 100 AND end_soc >= 0 AND end_soc <= 100)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_user_id ON charging_sessions(user_id);
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_station_id ON charging_sessions(station_id);
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_status ON charging_sessions(status);
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_start_time ON charging_sessions(start_time);
    '''
      };

  /// Tabla de métodos de pago
  Map<String, dynamic> get _paymentMethodsTable => {
        'name': 'payment_methods',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      provider VARCHAR(50) NOT NULL,
      external_id VARCHAR(255),
      last4 VARCHAR(10),
      brand VARCHAR(50),
      expiry_month INTEGER,
      expiry_year INTEGER,
      is_default BOOLEAN DEFAULT FALSE,
      is_active BOOLEAN DEFAULT TRUE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT payment_methods_valid_provider CHECK (provider IN ('stripe', 'paypal', 'google_pay', 'apple_pay', 'enzona', 'transfermovil'))
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_payment_methods_user_id ON payment_methods(user_id);
      CREATE INDEX IF NOT EXISTS idx_payment_methods_provider ON payment_methods(provider);
    '''
      };

  /// Tabla de pagos
  Map<String, dynamic> get _paymentsTable => {
        'name': 'payments',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      session_id UUID REFERENCES charging_sessions(id) ON DELETE SET NULL,
      reservation_id UUID REFERENCES reservations(id) ON DELETE SET NULL,
      payment_method_id UUID REFERENCES payment_methods(id) ON DELETE SET NULL,
      amount DECIMAL(10,2) NOT NULL,
      currency VARCHAR(10) NOT NULL DEFAULT 'CUP',
      status VARCHAR(50) NOT NULL DEFAULT 'pending',
      payment_provider VARCHAR(50),
      external_payment_id VARCHAR(255),
      description TEXT,
      failure_reason TEXT,
      processed_at TIMESTAMP WITH TIME ZONE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT payments_valid_status CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'refunded'))
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id);
      CREATE INDEX IF NOT EXISTS idx_payments_session_id ON payments(session_id);
      CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);
      CREATE INDEX IF NOT EXISTS idx_payments_created_at ON payments(created_at);
    '''
      };

  /// Tabla de favoritos
  Map<String, dynamic> get _favoritesTable => {
        'name': 'favorites',
        'columns': '''
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      station_id UUID REFERENCES stations(id) ON DELETE CASCADE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, station_id)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON favorites(user_id);
      CREATE INDEX IF NOT EXISTS idx_favorites_station_id ON favorites(station_id);
    '''
      };

  /// Tabla de reseñas
  Map<String, dynamic> get _reviewsTable => {
        'name': 'reviews',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
      comment TEXT,
      is_verified BOOLEAN DEFAULT FALSE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_reviews_station_id ON reviews(station_id);
      CREATE INDEX IF NOT EXISTS idx_reviews_user_id ON reviews(user_id);
      CREATE INDEX IF NOT EXISTS idx_reviews_rating ON reviews(rating);
    '''
      };

  /// Tabla de notificaciones
  Map<String, dynamic> get _notificationsTable => {
        'name': 'notifications',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      title VARCHAR(255) NOT NULL,
      message TEXT NOT NULL,
      type VARCHAR(50) NOT NULL,
      is_read BOOLEAN NOT NULL DEFAULT FALSE,
      related_entity_type VARCHAR(50),
      related_entity_id UUID,
      data JSONB,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      read_at TIMESTAMP WITH TIME ZONE
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
      CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
      CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at);
    '''
      };

  /// Tabla de estadísticas de estaciones
  Map<String, dynamic> get _stationStatsTable => {
        'name': 'station_stats',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      date DATE NOT NULL,
      total_sessions INTEGER DEFAULT 0,
      total_energy DECIMAL(10,2) DEFAULT 0,
      total_revenue DECIMAL(10,2) DEFAULT 0,
      avg_session_duration DECIMAL(8,2),
      avg_wait_time DECIMAL(8,2),
      peak_hours JSONB,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (station_id, date)
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_station_stats_date ON station_stats(date);
    '''
      };

  /// Tabla de historial de búsqueda de usuarios
  Map<String, dynamic> get _userSearchHistoryTable => {
        'name': 'user_search_history',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      search_location GEOGRAPHY(POINT, 4326),
      search_radius INTEGER,
      searched_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_user_search_history_user_id ON user_search_history(user_id);
      CREATE INDEX IF NOT EXISTS idx_user_search_history_location ON user_search_history USING GIST (search_location);
    '''
      };

  /// Tabla de logs de pago
  Map<String, dynamic> get _paymentLogsTable => {
        'name': 'payment_logs',
        'columns': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      level VARCHAR(20) NOT NULL,
      message TEXT NOT NULL,
      payment_id UUID,
      user_id UUID REFERENCES users(id) ON DELETE SET NULL,
      status VARCHAR(50),
      error_message TEXT,
      metadata JSONB,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_payment_logs_level ON payment_logs(level);
      CREATE INDEX IF NOT EXISTS idx_payment_logs_created_at ON payment_logs(created_at);
      CREATE INDEX IF NOT EXISTS idx_payment_logs_payment_id ON payment_logs(payment_id);
    '''
      };

  /// Crea una tabla con sus índices
  Future<void> _createTable(Map<String, dynamic> table) async {
    await _connection.execute('''
      CREATE TABLE IF NOT EXISTS ${table['name']} (
        ${table['columns']}
      )
    ''');

    // Crear índices si existen
    if (table['indexes'] != null && (table['indexes'] as String).isNotEmpty) {
      final indexes = (table['indexes'] as String).split(';');
      for (final index in indexes) {
        if (index.trim().isNotEmpty) {
          try {
            await _connection.execute(index.trim());
          } catch (e) {
            print('Warning: Error creating index: $e');
          }
        }
      }
    }
  }

  /// Tabla de control de versión del esquema
  Future<void> _ensureSchemaVersionTable() async {
    await _connection.execute('''
      CREATE TABLE IF NOT EXISTS schema_version (
        version INTEGER PRIMARY KEY,
        applied_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
        description TEXT
      )
    ''');
  }

  /// Obtiene la versión actual del esquema
  Future<int> _getCurrentSchemaVersion() async {
    final result =
        await _connection.execute('SELECT MAX(version) FROM schema_version');
    if (result.isEmpty || result[0][0] == null) {
      return 0;
    }
    return result[0][0] as int;
  }

  /// Ejecuta las migraciones necesarias
  Future<void> _runMigrations(int fromVersion) async {
    for (int i = fromVersion + 1; i <= _schemaVersion; i++) {
      await _applyMigration(i);
    }
  }

  /// Aplica una migración específica
  Future<void> _applyMigration(int version) async {
    try {
      await _connection.execute('''
        INSERT INTO schema_version (version, description)
        VALUES ($version, 'Migration v$version applied')
      ''');

      // Ejecutar lógica de migración según versión
      switch (version) {
        case 1:
          await _migrationV1();
          break;
        case 2:
          await _migrationV2();
          break;
        case 3:
          await _migrationV3();
          break;
      }
    } catch (e) {
      // Rollback en caso de fallo
      await _connection
          .execute('DELETE FROM schema_version WHERE version = $version');
      rethrow;
    }
  }

  /// Migración V1: Datos iniciales
  Future<void> _migrationV1() async {
    // Insertar roles por defecto
    await _connection.execute('''
      INSERT INTO roles (name, description) VALUES
        ('user', 'Regular user'),
        ('operator', 'Station operator'),
        ('admin', 'System administrator')
      ON CONFLICT (name) DO NOTHING
    ''');

    // Insertar tipos de conectores
    await _connection.execute('''
      INSERT INTO connector_types (name, power_type, max_power_kw, description) VALUES
        ('Type 2', 'AC', 22.0, 'IEC 62196 Type 2 (Mennekes)'),
        ('CCS', 'DC', 150.0, 'Combined Charging System'),
        ('CHAdeMO', 'DC', 100.0, 'CHAdeMO protocol'),
        ('Tesla SC', 'DC', 150.0, 'Tesla Supercharger'),
        ('Tesla DC', 'DC', 250.0, 'Tesla Destination Charger')
      ON CONFLICT (name) DO NOTHING
    ''');

    // Insertar operadores
    await _connection.execute('''
      INSERT INTO operators (name, website) VALUES
        ('Tesla', 'https://www.tesla.com'),
        ('Ionity', 'https://www.ionity.eu'),
        ('EVgo', 'https://www.evgo.com'),
        ('ChargePoint', 'https://www.chargepoint.com')
      ON CONFLICT (name) DO NOTHING
    ''');

    // La función de updated_at se maneja a nivel de aplicación
    // No creamos triggers desde Dart para evitar conflictos con $$
    print('Migration V1 completada: roles, conectores y operadores insertados');
  }

  /// Migración V2: Índices geo-espaciales adicionales
  Future<void> _migrationV2() async {
    // Crear índice espacial compuesto para búsquedas rápidas
    try {
      await _connection.execute('''
        CREATE INDEX IF NOT EXISTS idx_stations_location_compound 
        ON stations USING GIST (location, status)
      ''');
    } catch (e) {
      print('Warning: Could not create compound spatial index: $e');
    }

    // Crear índices para consultas frecuentes
    await _connection.execute('''
      CREATE INDEX IF NOT EXISTS idx_reservations_user_status 
      ON reservations(user_id, status) 
      WHERE status IN ('pending', 'confirmed')
    ''');

    await _connection.execute('''
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_user_date 
      ON charging_sessions(user_id, start_time DESC)
    ''');
  }

  /// Migración V3: Vistas de rendimiento
  Future<void> _migrationV3() async {
    // Crear vista para disponibilidad de estaciones
    await _connection.execute('''
      CREATE OR REPLACE VIEW station_availability AS
      SELECT
        s.id, s.name, s.total_spots, s.available_spots, s.status,
        ROUND(
          CASE 
            WHEN s.total_spots > 0 THEN (s.available_spots::decimal / s.total_spots) * 100 
            ELSE 0 
          END, 2
        ) as availability_percentage,
        ST_AsGeoJSON(s.location) as location_geojson
      FROM stations s
      WHERE s.is_active = true
    ''');

    // Crear vista para historial de cargas de usuario
    await _connection.execute('''
      CREATE OR REPLACE VIEW user_charging_history AS
      SELECT
        cs.id, cs.user_id, u.name as user_name, cs.station_id,
        s.name as station_name, cs.start_time, cs.end_time,
        cs.duration, cs.energy_delivered, cs.cost, cs.status
      FROM charging_sessions cs
      JOIN users u ON cs.user_id = u.id
      JOIN stations s ON cs.station_id = s.id
      ORDER BY cs.start_time DESC
    ''');

    // Crear vista para rendimiento de estaciones
    await _connection.execute('''
      CREATE OR REPLACE VIEW station_performance AS
      SELECT
        s.id,
        s.name,
        COUNT(cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_delivered), 0) as total_energy_delivered,
        COALESCE(AVG(cs.duration), 0) as avg_session_duration,
        COALESCE(AVG(cs.cost), 0) as avg_session_cost,
        COUNT(r.id) as total_reservations
      FROM stations s
      LEFT JOIN charging_sessions cs ON s.id = cs.station_id AND cs.status = 'completed'
      LEFT JOIN r ON s.id = r.station_id
      WHERE s.is_active = true
      GROUP BY s.id, s.name
    ''');
  }

  /// Verifica la integridad de la base de datos
  Future<void> _verifyIntegrity() async {
    // Verificar que las tablas principales existen
    final tables = await _getExistingTables();
    final required =
        _getRequiredTables().map((t) => t['name'] as String).toList();

    for (final table in required) {
      if (!tables.contains(table)) {
        throw Exception('Table $table not found after migration');
      }
    }

    print('Integridad de base de datos verificada: ${tables.length} tablas');
  }

  /// Método público para forzar re-inicialización
  /// Útil cuando se detecta que las tablas fueron borradas manualmente
  Future<void> forceReinitialize() async {
    await _connection.execute('DROP TABLE IF EXISTS schema_version CASCADE');
    await initialize();
  }
}
