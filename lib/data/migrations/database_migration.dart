import 'package:postgres/postgres.dart';
import 'package:voltway/core/config/database_config.dart';

/// DatabaseMigration — Gestor de migraciones para Flutter
///
/// Sincroniza el esquema de base de datos cuando la app se inicia
/// Crea automáticamente las tablas si no existen
/// Permite auto-reparación si se borran tablas manualmente
class DatabaseMigration {
  static final DatabaseMigration _instance = DatabaseMigration._internal();
  factory DatabaseMigration() => _instance;
  DatabaseMigration._internal();

  Connection? _connection;
  bool _isInitialized = false;

  /// Inicializa la conexión y ejecuta migraciones
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _connection = await Connection.open(
        Endpoint(
          host: DatabaseConfig.host,
          port: DatabaseConfig.port,
          database: DatabaseConfig.database,
          username: DatabaseConfig.username,
          password: DatabaseConfig.password,
        ),
        settings: const ConnectionSettings(
          sslMode: SslMode.disable,
        ),
      );

      await _ensureTablesExist();
      _isInitialized = true;
      print('Base de datos migrada correctamente');
    } catch (e) {
      print('Error al inicializar base de datos: $e');
      rethrow;
    }
  }

  /// Verifica y crea tablas automáticamente
  Future<void> _ensureTablesExist() async {
    final existingTables = await _getExistingTables();
    final requiredTables = _getRequiredTableDefinitions();

    int created = 0;
    for (final table in requiredTables) {
      if (!existingTables.contains(table['name'])) {
        await _createTable(table);
        created++;
        print('Tabla ${table['name']} creada automáticamente');
      }
    }

    // Insertar datos iniciales si no existen
    await _seedInitialData();

    if (created > 0) {
      print('$created tablas creadas');
    } else {
      print('Todas las tablas ya existen');
    }
  }

  Future<List<String>> _getExistingTables() async {
    final result = await _connection!.execute('''
      SELECT tablename 
      FROM pg_tables 
      WHERE schemaname = 'public'
    ''');
    return result.map((row) => row[0] as String).toList();
  }

  List<Map<String, String>> _getRequiredTableDefinitions() {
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
      _schemaVersionTable,
    ];
  }

  Map<String, String> get _usersTable => {
        'name': 'users',
        'definition': '''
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

  Map<String, String> get _rolesTable => {
        'name': 'roles',
        'definition': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(50) UNIQUE NOT NULL,
      description TEXT,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': 'CREATE INDEX IF NOT EXISTS idx_roles_name ON roles(name);'
      };

  Map<String, String> get _userRolesTable => {
        'name': 'user_roles',
        'definition': '''
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      role_id INTEGER REFERENCES roles(id) ON DELETE CASCADE,
      assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, role_id)
    ''',
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON user_roles(user_id);'
      };

  Map<String, String> get _connectorTypesTable => {
        'name': 'connector_types',
        'definition': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(50) UNIQUE NOT NULL,
      power_type VARCHAR(50),
      max_power_kw DECIMAL(6,2),
      description TEXT,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_connector_types_name ON connector_types(name);'
      };

  Map<String, String> get _vehiclesTable => {
        'name': 'vehicles',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON vehicles(user_id);
      CREATE INDEX IF NOT EXISTS idx_vehicles_connector_type ON vehicles(connector_type_id);
    '''
      };

  Map<String, String> get _operatorsTable => {
        'name': 'operators',
        'definition': '''
      id SERIAL PRIMARY KEY,
      name VARCHAR(255) UNIQUE NOT NULL,
      website TEXT,
      contact_email VARCHAR(255),
      contact_phone VARCHAR(50),
      is_active BOOLEAN DEFAULT TRUE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_operators_name ON operators(name);'
      };

  Map<String, String> get _stationsTable => {
        'name': 'stations',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_stations_location ON stations USING GIST (location);
      CREATE INDEX IF NOT EXISTS idx_stations_status ON stations(status);
      CREATE INDEX IF NOT EXISTS idx_stations_operator ON stations(operator_id);
    '''
      };

  Map<String, String> get _chargersTable => {
        'name': 'chargers',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_chargers_station_id ON chargers(station_id);
      CREATE INDEX IF NOT EXISTS idx_chargers_status ON chargers(status);
    '''
      };

  Map<String, String> get _chargerConnectorsTable => {
        'name': 'charger_connectors',
        'definition': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      charger_id UUID NOT NULL REFERENCES chargers(id) ON DELETE CASCADE,
      connector_type_id INTEGER NOT NULL REFERENCES connector_types(id),
      max_power_kw DECIMAL(6,2),
      status VARCHAR(50) NOT NULL DEFAULT 'available',
      cable_attached BOOLEAN DEFAULT FALSE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_charger_id ON charger_connectors(charger_id);
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_type ON charger_connectors(connector_type_id);
      CREATE INDEX IF NOT EXISTS idx_charger_connectors_status ON charger_connectors(status);
    '''
      };

  Map<String, String> get _reservationsTable => {
        'name': 'reservations',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_reservations_user_id ON reservations(user_id);
      CREATE INDEX IF NOT EXISTS idx_reservations_station_id ON reservations(station_id);
      CREATE INDEX IF NOT EXISTS idx_reservations_status ON reservations(status);
      CREATE INDEX IF NOT EXISTS idx_reservations_start_time ON reservations(start_time);
    '''
      };

  Map<String, String> get _chargingSessionsTable => {
        'name': 'charging_sessions',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_user_id ON charging_sessions(user_id);
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_station_id ON charging_sessions(station_id);
      CREATE INDEX IF NOT EXISTS idx_charging_sessions_status ON charging_sessions(status);
    '''
      };

  Map<String, String> get _paymentMethodsTable => {
        'name': 'payment_methods',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_payment_methods_user_id ON payment_methods(user_id);
      CREATE INDEX IF NOT EXISTS idx_payment_methods_provider ON payment_methods(provider);
    '''
      };

  Map<String, String> get _paymentsTable => {
        'name': 'payments',
        'definition': '''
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
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes': '''
      CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id);
      CREATE INDEX IF NOT EXISTS idx_payments_session_id ON payments(session_id);
      CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);
    '''
      };

  Map<String, String> get _favoritesTable => {
        'name': 'favorites',
        'definition': '''
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      station_id UUID REFERENCES stations(id) ON DELETE CASCADE,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, station_id)
    ''',
        'indexes': ''
      };

  Map<String, String> get _reviewsTable => {
        'name': 'reviews',
        'definition': '''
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
    '''
      };

  Map<String, String> get _notificationsTable => {
        'name': 'notifications',
        'definition': '''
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
    '''
      };

  Map<String, String> get _stationStatsTable => {
        'name': 'station_stats',
        'definition': '''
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
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_station_stats_date ON station_stats(date);'
      };

  Map<String, String> get _userSearchHistoryTable => {
        'name': 'user_search_history',
        'definition': '''
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      user_id UUID REFERENCES users(id) ON DELETE CASCADE,
      search_location GEOGRAPHY(POINT, 4326),
      search_radius INTEGER,
      searched_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    ''',
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_user_search_history_user_id ON user_search_history(user_id);'
      };

  Map<String, String> get _paymentLogsTable => {
        'name': 'payment_logs',
        'definition': '''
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
        'indexes':
            'CREATE INDEX IF NOT EXISTS idx_payment_logs_created_at ON payment_logs(created_at);'
      };

  Map<String, String> get _schemaVersionTable => {
        'name': 'schema_version',
        'definition': '''
      version INTEGER PRIMARY KEY,
      applied_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      description TEXT
    ''',
        'indexes': ''
      };

  Future<void> _createTable(Map<String, String> table) async {
    await _connection!.execute(
      'CREATE TABLE IF NOT EXISTS ${table['name']} (${table['definition']})',
    );

    if (table['indexes'] != null && table['indexes']!.isNotEmpty) {
      final indexes = table['indexes']!.split(';');
      for (final index in indexes) {
        if (index.trim().isNotEmpty) {
          try {
            await _connection!.execute(index.trim());
          } catch (e) {
            print('Warning: Error creating index: $e');
          }
        }
      }
    }
  }

  Future<void> _seedInitialData() async {
    // Insertar roles por defecto
    await _connection!.execute('''
      INSERT INTO roles (name, description) VALUES
        ('user', 'Regular user'),
        ('operator', 'Station operator'),
        ('admin', 'System administrator')
      ON CONFLICT (name) DO NOTHING
    ''');

    // Insertar tipos de conectores
    await _connection!.execute('''
      INSERT INTO connector_types (name, power_type, max_power_kw, description) VALUES
        ('Type 2', 'AC', 22.0, 'IEC 62196 Type 2 (Mennekes)'),
        ('CCS', 'DC', 150.0, 'Combined Charging System'),
        ('CHAdeMO', 'DC', 100.0, 'CHAdeMO protocol'),
        ('Tesla SC', 'DC', 150.0, 'Tesla Supercharger'),
        ('Tesla DC', 'DC', 250.0, 'Tesla Destination Charger')
      ON CONFLICT (name) DO NOTHING
    ''');

    // Insertar operadores
    await _connection!.execute('''
      INSERT INTO operators (name, website) VALUES
        ('Tesla', 'https://www.tesla.com'),
        ('Ionity', 'https://www.ionity.eu'),
        ('EVgo', 'https://www.evgo.com'),
        ('ChargePoint', 'https://www.chargepoint.com')
      ON CONFLICT (name) DO NOTHING
    ''');

    print('Datos iniciales insertados');
  }

  /// Fuerza la re-inicialización (útil si las tablas fueron borradas)
  Future<void> forceReinitialize() async {
    _isInitialized = false;
    await _connection?.close();
    _connection = null;
    await initialize();
  }

  Future<void> close() async {
    await _connection?.close();
    _connection = null;
    _isInitialized = false;
  }

  /// Verifica la conexión a la base de datos
  Future<bool> testConnection() async {
    try {
      final result = await _connection!.execute('SELECT 1');
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
