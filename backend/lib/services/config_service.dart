import '../core/database/database_connection.dart';

class ConfigService {
  final DatabaseConnection _db;

  ConfigService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Get all configuration - similar a getAllConfigValues pero возвращает mapa
  Future<Map<String, dynamic>> getAllConfig() async {
    final result = await _db
        .query('SELECT key, value, category, description FROM system_config');
    final config = <String, dynamic>{};

    for (final row in result) {
      config[row[0] as String] = {
        'value': row[1],
        'category': row[2],
        'description': row[3],
      };
    }

    return config;
  }

  /// Get single config value by key
  Future<Map<String, dynamic>?> getConfig(String key) async {
    final result = await _db.query(
      'SELECT key, value, category, description, updated_at FROM system_config WHERE key = @key',
      substitutionValues: {'key': key},
    );

    if (result.isEmpty) return null;

    final row = result.first;
    return {
      'key': row[0],
      'value': row[1],
      'category': row[2],
      'description': row[3],
      'updatedAt': row[4]?.toString(),
    };
  }

  /// Set config - creates or updates a config value
  Future<void> setConfig(
    String key,
    String value, {
    String? description,
    String? category,
  }) async {
    await _db.query('''
      INSERT INTO system_config (key, value, description, category, updated_at)
      VALUES (@key, @value, @description, @category, @updated_at)
      ON CONFLICT (key) DO UPDATE SET
        value = EXCLUDED.value,
        description = COALESCE(EXCLUDED.description, system_config.description),
        category = COALESCE(EXCLUDED.category, system_config.category),
        updated_at = EXCLUDED.updated_at
    ''', substitutionValues: {
      'key': key,
      'value': value,
      'description': description,
      'category': category ?? 'general',
      'updated_at': DateTime.now(),
    });
  }

  /// Delete a config value
  Future<void> deleteConfig(String key) async {
    await _db.query(
      'DELETE FROM system_config WHERE key = @key',
      substitutionValues: {'key': key},
    );
  }

  /// Bulk set multiple config values
  Future<void> bulkSetConfig(Map<String, String> configs,
      {String? category}) async {
    for (final entry in configs.entries) {
      await setConfig(entry.key, entry.value, category: category ?? 'general');
    }
  }

  /// Get public config (non-sensitive values)
  Future<Map<String, String>> getPublicConfig() async {
    // Excluir configuraciones sensibles
    final sensitiveKeys = [
      'jwt_secret',
      'db_password',
      'stripe_secret_key',
      'paypal_client_secret'
    ];
    final placeholders =
        List.filled(sensitiveKeys.length, '@key\$i').join(', ');

    final result = await _db.query('''
      SELECT key, value FROM system_config 
      WHERE key NOT IN ($placeholders)
    ''', substitutionValues: {
      'key0': sensitiveKeys[0],
      'key1': sensitiveKeys[1],
      'key2': sensitiveKeys[2],
      'key3': sensitiveKeys[3],
    });

    final config = <String, String>{};
    for (final row in result) {
      config[row[0] as String] = row[1] as String;
    }

    return config;
  }

  /// Reset config to defaults
  Future<void> resetToDefaults() async {
    // Delete all existing config
    await _db.query('DELETE FROM system_config');

    // Re-initialize default values
    await initializeDefaultConfig();
  }

  /// Get config categories
  Future<List<String>> getConfigCategories() async {
    final result = await _db.query(
      'SELECT DISTINCT category FROM system_config WHERE category IS NOT NULL',
    );

    return result.map((row) => row[0] as String).toList();
  }

  /// Validate config value
  Future<Map<String, dynamic>> validateConfig(String key, String value) async {
    // Basic validation based on key patterns
    if (key.contains('port') || key.contains('_port')) {
      final port = int.tryParse(value);
      if (port == null || port < 1 || port > 65535) {
        return {'valid': false, 'error': 'Invalid port number'};
      }
    }

    if (key.contains('enabled') || key.contains('_enabled')) {
      if (value != 'true' && value != 'false') {
        return {'valid': false, 'error': 'Boolean value expected (true/false)'};
      }
    }

    if (key.contains('timeout') ||
        key.contains('duration') ||
        key.contains('interval')) {
      final number = int.tryParse(value);
      if (number == null || number < 0) {
        return {'valid': false, 'error': 'Positive number expected'};
      }
    }

    return {'valid': true, 'error': null};
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Get configuration value by key
  Future<String?> getConfigValue(String key) async {
    final result = await _db.query(
      'SELECT value FROM system_config WHERE key = @key',
      substitutionValues: {'key': key},
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first[0] as String;
  }

  /// Set configuration value
  Future<void> setConfigValue(
    String key,
    String value, {
    String? description,
    String? category,
  }) async {
    await _db.query('''
      INSERT INTO system_config (key, value, description, category, updated_at)
      VALUES (@key, @value, @description, @category, @updated_at)
      ON CONFLICT (key) DO UPDATE SET
        value = EXCLUDED.value,
        description = EXCLUDED.description,
        category = EXCLUDED.category,
        updated_at = EXCLUDED.updated_at
    ''', substitutionValues: {
      'key': key,
      'value': value,
      'description': description,
      'category': category,
      'updated_at': DateTime.now(),
    });
  }

  /// Get all configuration values
  Future<Map<String, String>> getAllConfigValues() async {
    final result = await _db.query('SELECT key, value FROM system_config');
    final config = <String, String>{};

    for (final row in result) {
      config[row[0] as String] = row[1] as String;
    }

    return config;
  }

  /// Get configuration by category
  Future<Map<String, String>> getConfigByCategory(String category) async {
    final result = await _db.query(
      'SELECT key, value FROM system_config WHERE category = @category',
      substitutionValues: {'category': category},
    );

    final config = <String, String>{};
    for (final row in result) {
      config[row[0] as String] = row[1] as String;
    }

    return config;
  }

  /// Delete configuration value
  Future<void> deleteConfigValue(String key) async {
    await _db.query(
      'DELETE FROM system_config WHERE key = @key',
      substitutionValues: {'key': key},
    );
  }

  // Removed getAppConfig, getDatabaseConfig, getAuthConfig, getPaymentConfig, getEmailConfig
  // These were convenience methods with non-existent types

  /// Get feature flags
  Future<Map<String, dynamic>> getFeatureFlags() async {
    final config = await getAllConfigValues();
    return {
      'maintenance_mode': config['maintenance_mode']?.toLowerCase() == 'true',
      'registration_enabled':
          config['registration_enabled']?.toLowerCase() != 'false',
      'payment_enabled': config['payment_enabled']?.toLowerCase() != 'false',
    };
  }

  // Removed non-existent config methods: getPaymentConfig, getEmailConfig, getNotificationConfig,
  // getChargingConfig, getAnalyticsConfig, getSecurityConfig, getAppConfig, getDatabaseConfig,
  // getAuthConfig, getConfigHistory
  // These were convenience methods using non-existent types

  /// Initialize default configuration values
  Future<void> initializeDefaultConfig() async {
    final defaultConfigs = {
      // App config
      'app_name': 'Voltway',
      'app_version': '1.0.0',
      'environment': 'development',
      'debug_mode': 'false',
      'max_users': '10000',
      'max_stations': '1000',
      'default_currency': 'CUP',
      'supported_currencies': 'CUP,USD,EUR',
      'timezone': 'America/Havana',
      'language': 'es',
      'supported_languages': 'es,en,fr,it,ko,pt,zh',

      // Database config
      'db_host': 'localhost',
      'db_port': '5432',
      'db_name': 'voltway',
      'db_username': 'voltway_user',
      'db_max_connections': '20',
      'db_connection_timeout': '30',
      'db_query_timeout': '30',

      // Auth config
      'jwt_expiration_hours': '24',
      'refresh_token_expiration_days': '30',
      'bcrypt_rounds': '12',
      'max_login_attempts': '5',
      'lockout_duration_minutes': '15',
      'password_min_length': '8',
      'require_special_chars': 'true',
      'require_numbers': 'true',
      'require_uppercase': 'true',

      // Payment config
      'stripe_enabled': 'false',
      'paypal_enabled': 'false',
      'local_payment_enabled': 'true',
      'local_payment_provider': 'transfermovil',
      'payment_currency': 'CUP',
      'tax_rate': '0.0',
      'platform_fee': '0.05',

      // Email config
      'smtp_host': 'smtp.gmail.com',
      'smtp_port': '587',
      'from_email': 'noreply@voltway.com',
      'from_name': 'Voltway',
      'smtp_use_tls': 'true',
      'smtp_use_ssl': 'false',
      'enable_email_notifications': 'true',

      // Notification config
      'push_notifications_enabled': 'true',
      'sms_notifications_enabled': 'false',
      'email_notifications_enabled': 'true',
      'notification_max_retries': '3',
      'notification_retry_delay': '60',

      // Charging config
      'max_session_duration_hours': '24',
      'idle_timeout_minutes': '30',
      'heartbeat_interval_seconds': '60',
      'max_power_per_connector': '22.0',
      'energy_unit': 'kWh',
      'time_unit': 'hour',
      'default_pricing_model': 'time_based',
      'free_parking_minutes': '0',
      'grace_period_minutes': '5',

      // Analytics config
      'analytics_enabled': 'true',
      'analytics_retention_days': '365',
      'analytics_batch_size': '1000',
      'analytics_flush_interval': '15',
      'analytics_real_time': 'true',
      'analytics_user_tracking': 'true',
      'analytics_station_tracking': 'true',

      // Security config
      'cors_enabled': 'true',
      'allowed_origins': '*',
      'rate_limit_enabled': 'true',
      'rate_limit_requests': '100',
      'rate_limit_window': '15',
      'enable_audit_log': 'true',
      'log_retention_days': '90',
    };

    for (final entry in defaultConfigs.entries) {
      await setConfigValue(entry.key, entry.value, category: 'default');
    }
  }

  // Removed updateAppConfig, updateDatabaseConfig, updateAuthConfig, getConfigHistory
  // These methods use non-existent types (AppConfig, DatabaseConfig, AuthConfig, ConfigHistory)

  /// Record configuration change in history
  Future<void> recordConfigChange({
    required String key,
    String? oldValue,
    required String newValue,
    required String changedBy,
    String? changeReason,
  }) async {
    await _db.query('''
      INSERT INTO config_history (key, old_value, new_value, changed_by, changed_at, change_reason)
      VALUES (@key, @old_value, @new_value, @changed_by, @changed_at, @change_reason)
    ''', substitutionValues: {
      'key': key,
      'old_value': oldValue,
      'new_value': newValue,
      'changed_by': changedBy,
      'changed_at': DateTime.now(),
      'change_reason': changeReason,
    });
  }
}
