import '../core/database/database_connection.dart';
import '../models/station.dart';

class StationService {
  final DatabaseConnection _db;

  StationService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Search stations with query and filters
  Future<List<Station>> searchStations({
    String? query,
    double? latitude,
    double? longitude,
    String? connectorType,
    double? minPower,
    double? maxDistance,
    double? userLat,
    double? userLng,
  }) async {
    var sql = 'SELECT * FROM stations WHERE is_active = true';
    final params = <String, dynamic>{};

    if (query != null && query.isNotEmpty) {
      sql += ' AND (name ILIKE @query OR address ILIKE @query)';
      params['query'] = '%$query%';
    }

    if (connectorType != null) {
      sql += ' AND connector_type = @connector_type';
      params['connector_type'] = connectorType;
    }

    if (minPower != null) {
      sql += ' AND max_power >= @min_power';
      params['min_power'] = minPower;
    }

    sql += ' ORDER BY created_at DESC LIMIT 50';

    final result = await _db.query(sql, substitutionValues: params);
    return result.map((row) => _mapRowToStation(row)).toList();
  }

  /// Get nearby stations
  Future<List<Station>> getNearbyStations(
    double latitude,
    double longitude, {
    double radiusKm = 10.0,
    int limit = 20,
  }) async {
    final result = await _db.query('''
      SELECT * FROM stations 
      WHERE is_active = true 
      AND status = 'available'
      ORDER BY 
        (POWER(latitude - @lat, 2) + POWER(longitude - @lng, 2))
      LIMIT @limit
    ''', substitutionValues: {
      'lat': latitude,
      'lng': longitude,
      'radius': radiusKm,
      'limit': limit,
    });

    return result.map((row) => _mapRowToStation(row)).toList();
  }

  /// Update a station
  Future<Station> updateStation({
    required String id,
    String? name,
    String? description,
    String? address,
    String? status,
    Map<String, dynamic>? pricing,
    List<String>? amenities,
    List<String>? images,
  }) async {
    final updates = <String, dynamic>{'updated_at': DateTime.now()};

    if (name != null) updates['name'] = name;
    if (description != null) updates['description'] = description;
    if (address != null) updates['address'] = address;
    if (status != null) updates['status'] = status;
    if (pricing != null) updates['pricing'] = pricing;
    if (amenities != null) updates['amenities'] = amenities;

    final setClauses = updates.keys.map((k) => '$k = @$k').join(', ');

    await _db.query('''
      UPDATE stations SET $setClauses WHERE id = @id
    ''', substitutionValues: {'id': id, ...updates});

    final station = await getStationById(id);
    if (station == null) {
      throw Exception('Station not found');
    }
    return station;
  }

  /// Get chargers for a station
  Future<List<Charger>> getStationChargers(String stationId) async {
    final result = await _db.query('''
      SELECT c.id, c.station_id, c.charger_number, c.max_power_kw, c.status,
             c.model, c.manufacturer, c.installation_date, c.last_maintenance,
             c.created_at, c.updated_at
      FROM chargers c
      WHERE c.station_id = @station_id
      ORDER BY c.charger_number
    ''', substitutionValues: {'station_id': stationId});

    return result
        .map((row) => Charger(
              id: row[0].toString(),
              stationId: row[1].toString(),
              status:
                  ChargerStatus.fromString(row[4]?.toString() ?? 'available'),
              connectors: [], // Required field - populated separately if needed
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ))
        .toList();
  }

  /// Add a charger to a station
  Future<Charger> addCharger({
    required String stationId,
    required String chargerNumber,
    required double maxPowerKw,
    String? model,
    String? manufacturer,
  }) async {
    final chargerId = 'charger_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO chargers (
        id, station_id, charger_number, max_power_kw, status,
        model, manufacturer, created_at, updated_at
      ) VALUES (
        @id, @station_id, @charger_number, @max_power, @status,
        @model, @manufacturer, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': chargerId,
      'station_id': stationId,
      'charger_number': chargerNumber,
      'max_power': maxPowerKw,
      'status': 'available',
      'model': model,
      'manufacturer': manufacturer,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    return Charger(
      id: chargerId,
      stationId: stationId,
      status: ChargerStatus.available,
      connectors: [], // Required field
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Update a charger
  Future<Charger> updateCharger(
    String chargerId, {
    String? chargerNumber,
    double? maxPowerKw,
    String? status,
    String? model,
    String? manufacturer,
  }) async {
    final updates = <String, dynamic>{'updated_at': DateTime.now()};

    if (chargerNumber != null) updates['charger_number'] = chargerNumber;
    if (maxPowerKw != null) updates['max_power_kw'] = maxPowerKw;
    if (status != null) updates['status'] = status;
    if (model != null) updates['model'] = model;
    if (manufacturer != null) updates['manufacturer'] = manufacturer;

    final setClauses = updates.keys.map((k) => '$k = @$k').join(', ');

    await _db.query('''
      UPDATE chargers SET $setClauses WHERE id = @id
    ''', substitutionValues: {'id': chargerId, ...updates});

    final result = await _db.query(
      'SELECT * FROM chargers WHERE id = @id',
      substitutionValues: {'id': chargerId},
    );

    if (result.isEmpty) {
      throw Exception('Charger not found');
    }

    final row = result.first;
    return Charger(
      id: row[0].toString(),
      stationId: row[1].toString(),
      status: ChargerStatus.fromString(row[4]?.toString() ?? 'available'),
      connectors: [], // Required field
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Remove a charger
  Future<void> removeCharger(String chargerId) async {
    await _db.query(
      'DELETE FROM chargers WHERE id = @id',
      substitutionValues: {'id': chargerId},
    );
  }

  /// Get station availability
  Future<Map<String, dynamic>> getStationAvailability(String stationId) async {
    final result = await _db.query('''
      SELECT 
        COUNT(*) as total_chargers,
        COUNT(CASE WHEN c.status = 'available' THEN 1 END) as available,
        COUNT(CASE WHEN c.status = 'occupied' THEN 1 END) as occupied,
        COUNT(CASE WHEN c.status = 'maintenance' THEN 1 END) as maintenance,
        COUNT(CASE WHEN c.status = 'offline' THEN 1 END) as offline
      FROM chargers c
      WHERE c.station_id = @station_id
    ''', substitutionValues: {'station_id': stationId});

    if (result.isEmpty) {
      return {
        'totalChargers': 0,
        'available': 0,
        'occupied': 0,
        'maintenance': 0,
        'offline': 0,
      };
    }

    final row = result.first;
    return {
      'totalChargers': row[0] as int? ?? 0,
      'available': row[1] as int? ?? 0,
      'occupied': row[2] as int? ?? 0,
      'maintenance': row[3] as int? ?? 0,
      'offline': row[4] as int? ?? 0,
    };
  }

  /// Get station reviews
  Future<List<Map<String, dynamic>>> getStationReviews(
    String stationId, {
    int limit = 20,
  }) async {
    final result = await _db.query('''
      SELECT r.id, r.rating, r.comment, r.is_verified, r.created_at,
             u.name as user_name, u.avatar_url as user_avatar
      FROM reviews r
      JOIN users u ON r.user_id = u.id
      WHERE r.station_id = @station_id
      ORDER BY r.created_at DESC
      LIMIT @limit
    ''', substitutionValues: {'station_id': stationId, 'limit': limit});

    return result
        .map((row) => {
              'id': row[0],
              'rating': row[1],
              'comment': row[2],
              'isVerified': row[3],
              'createdAt': row[4].toString(),
              'userName': row[5],
              'userAvatar': row[6],
            })
        .toList();
  }

  /// Add a review to a station
  Future<Map<String, dynamic>> addReview({
    required String stationId,
    required String userId,
    required int rating,
    String? comment,
  }) async {
    final reviewId = 'review_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO reviews (
        id, user_id, station_id, rating, comment, is_verified, created_at, updated_at
      ) VALUES (
        @id, @user_id, @station_id, @rating, @comment, @verified, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': reviewId,
      'user_id': userId,
      'station_id': stationId,
      'rating': rating,
      'comment': comment,
      'verified': false,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    // Calcular nuevo promedio
    final avgResult = await _db.query('''
      SELECT AVG(rating) FROM reviews WHERE station_id = @station_id
    ''', substitutionValues: {'station_id': stationId});

    return {
      'id': reviewId,
      'rating': rating,
      'comment': comment,
      'averageRating': avgResult.first[0] ?? 0.0,
    };
  }

  /// Get station statistics
  Future<Map<String, dynamic>> getStationStats(String stationId) async {
    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_delivered), 0) as total_energy,
        COALESCE(SUM(cs.cost), 0) as total_revenue,
        COALESCE(AVG(cs.duration), 0) as avg_duration,
        COUNT(DISTINCT r.id) as total_reservations,
        COUNT(DISTINCT CASE WHEN r.status = 'cancelled' THEN r.id END) as cancelled_reservations
      FROM stations s
      LEFT JOIN charging_sessions cs ON s.id = cs.station_id AND cs.status = 'completed'
      LEFT JOIN reservations r ON s.id = r.station_id
      WHERE s.id = @station_id
    ''', substitutionValues: {'station_id': stationId});

    if (result.isEmpty) {
      return {
        'totalSessions': 0,
        'totalEnergy': 0.0,
        'totalRevenue': 0.0,
        'avgDuration': 0.0,
        'totalReservations': 0,
        'cancelledReservations': 0,
      };
    }

    final row = result.first;
    return {
      'totalSessions': row[0] as int? ?? 0,
      'totalEnergy': (row[1] as num?)?.toDouble() ?? 0.0,
      'totalRevenue': (row[2] as num?)?.toDouble() ?? 0.0,
      'avgDuration': (row[3] as num?)?.toDouble() ?? 0.0,
      'totalReservations': row[4] as int? ?? 0,
      'cancelledReservations': row[5] as int? ?? 0,
    };
  }

  /// Add station to favorites
  Future<void> addToFavorites(String userId, String stationId) async {
    await _db.query('''
      INSERT INTO favorites (user_id, station_id, created_at)
      VALUES (@user_id, @station_id, @created_at)
      ON CONFLICT DO NOTHING
    ''', substitutionValues: {
      'user_id': userId,
      'station_id': stationId,
      'created_at': DateTime.now(),
    });
  }

  /// Remove station from favorites
  Future<void> removeFromFavorites(String userId, String stationId) async {
    await _db.query('''
      DELETE FROM favorites WHERE user_id = @user_id AND station_id = @station_id
    ''', substitutionValues: {
      'user_id': userId,
      'station_id': stationId,
    });
  }

  /// Get user favorite stations
  Future<List<Station>> getFavoriteStations(String userId) async {
    final result = await _db.query('''
      SELECT s.* FROM stations s
      JOIN favorites f ON s.id = f.station_id
      WHERE f.user_id = @user_id AND s.is_active = true
      ORDER BY f.created_at DESC
    ''', substitutionValues: {'user_id': userId});

    return result.map((row) => _mapRowToStation(row)).toList();
  }

  /// Check if station is favorite for user
  Future<bool> isFavorite(String userId, String stationId) async {
    final result = await _db.query('''
      SELECT COUNT(*) FROM favorites WHERE user_id = @user_id AND station_id = @station_id
    ''', substitutionValues: {'user_id': userId, 'station_id': stationId});

    return (result.first[0] as int?) == 1;
  }

  /// Map database row to Station object
  Station _mapRowToStation(List<dynamic> row) {
    return Station(
      id: row[0].toString(),
      name: row[1].toString(),
      description: row[2]?.toString() ?? '',
      address: row[3]?.toString() ?? '',
      latitude: (row[4] as num?)?.toDouble() ?? 0.0,
      longitude: (row[5] as num?)?.toDouble() ?? 0.0,
      status: StationStatus.fromString(row[6]?.toString() ?? 'active'),
      ownerId: '', // Not in row
      chargers: [], // Populated separately if needed
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Get all stations with optional filters
  Future<List<Station>> getStations({
    double? latitude,
    double? longitude,
    double? radiusKm,
    String? connectorType,
    bool? availableOnly,
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT s.id, s.name, s.description, s.address, s.latitude, s.longitude,
             s.status, s.owner_id, s.created_at, s.updated_at,
             array_agg(DISTINCT c.id) as charger_ids,
             array_agg(DISTINCT c.status) as charger_statuses,
             array_agg(DISTINCT conn.id) as connector_ids,
             array_agg(DISTINCT conn.type) as connector_types,
             array_agg(DISTINCT conn.power_kw) as connector_powers,
             array_agg(DISTINCT conn.status) as connector_statuses
      FROM stations s
      LEFT JOIN chargers c ON s.id = c.station_id
      LEFT JOIN connectors conn ON c.id = conn.charger_id
      WHERE 1=1
    ''';

    final substitutionValues = <String, dynamic>{};

    // Add location filter if provided
    if (latitude != null && longitude != null && radiusKm != null) {
      query += '''
        AND ST_DWithin(
          ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
          ST_SetSRID(ST_MakePoint(@longitude, @latitude), 4326)::geography,
          @radius_meters
        )
      ''';
      substitutionValues['latitude'] = latitude;
      substitutionValues['longitude'] = longitude;
      substitutionValues['radius_meters'] = radiusKm * 1000;
    }

    // Add connector type filter
    if (connectorType != null) {
      query += ' AND @connector_type = ANY(array_agg(DISTINCT conn.type))';
      substitutionValues['connector_type'] = connectorType;
    }

    // Add availability filter
    if (availableOnly == true) {
      query +=
          " AND s.status = 'active' AND 'available' = ANY(array_agg(DISTINCT conn.status))";
    }

    query += '''
      GROUP BY s.id, s.name, s.description, s.address, s.latitude, s.longitude,
               s.status, s.owner_id, s.created_at, s.updated_at
      ORDER BY s.created_at DESC
    ''';

    // Add pagination
    if (limit != null) {
      query += ' LIMIT @limit';
      substitutionValues['limit'] = limit;
    }

    if (offset != null) {
      query += ' OFFSET @offset';
      substitutionValues['offset'] = offset;
    }

    final result =
        await _db.query(query, substitutionValues: substitutionValues);
    final stations = <Station>[];

    for (final row in result) {
      final station = await _buildStationFromRow(row);
      stations.add(station);
    }

    return stations;
  }

  /// Get station by ID with full details
  Future<Station?> getStationById(String stationId) async {
    final result = await _db.query('''
      SELECT s.id, s.name, s.description, s.address, s.latitude, s.longitude,
             s.status, s.owner_id, s.created_at, s.updated_at,
             array_agg(DISTINCT c.id) as charger_ids,
             array_agg(DISTINCT c.status) as charger_statuses,
             array_agg(DISTINCT conn.id) as connector_ids,
             array_agg(DISTINCT conn.type) as connector_types,
             array_agg(DISTINCT conn.power_kw) as connector_powers,
             array_agg(DISTINCT conn.status) as connector_statuses
      FROM stations s
      LEFT JOIN chargers c ON s.id = c.station_id
      LEFT JOIN connectors conn ON c.id = conn.charger_id
      WHERE s.id = @station_id
      GROUP BY s.id, s.name, s.description, s.address, s.latitude, s.longitude,
               s.status, s.owner_id, s.created_at, s.updated_at
    ''', substitutionValues: {'station_id': stationId});

    if (result.isEmpty) {
      return null;
    }

    return _buildStationFromRow(result.first);
  }

  /// Create a new station
  Future<Station> createStation({
    required String name,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required String ownerId,
    List<Charger>? chargers,
  }) async {
    final stationId = 'station_${DateTime.now().millisecondsSinceEpoch}';

    await _db.transaction((ctx) async {
      // Insert station
      await ctx.query('''
        INSERT INTO stations (
          id, name, description, address, latitude, longitude,
          status, owner_id, created_at, updated_at
        ) VALUES (
          @id, @name, @description, @address, @latitude, @longitude,
          @status, @owner_id, @created_at, @updated_at
        )
      ''', substitutionValues: {
        'id': stationId,
        'name': name,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'status': StationStatus.active.value,
        'owner_id': ownerId,
        'created_at': DateTime.now(),
        'updated_at': DateTime.now(),
      });

      // Insert chargers if provided
      if (chargers != null) {
        for (final charger in chargers) {
          final chargerId =
              'charger_${DateTime.now().millisecondsSinceEpoch}_${chargers.indexOf(charger)}';
          await ctx.query('''
            INSERT INTO chargers (id, station_id, status, created_at, updated_at)
            VALUES (@id, @station_id, @status, @created_at, @updated_at)
          ''', substitutionValues: {
            'id': chargerId,
            'station_id': stationId,
            'status': charger.status.value,
            'created_at': DateTime.now(),
            'updated_at': DateTime.now(),
          });

          // Insert connectors for this charger
          for (final connector in charger.connectors) {
            final connectorId =
                'connector_${DateTime.now().millisecondsSinceEpoch}_${charger.connectors.indexOf(connector)}';
            await ctx.query('''
              INSERT INTO connectors (
                id, charger_id, type, power_kw, status, created_at, updated_at
              ) VALUES (
                @id, @charger_id, @type, @power_kw, @status, @created_at, @updated_at
              )
            ''', substitutionValues: {
              'id': connectorId,
              'charger_id': chargerId,
              'type': connector.type.value,
              'power_kw': connector.powerKw,
              'status': connector.status.value,
              'created_at': DateTime.now(),
              'updated_at': DateTime.now(),
            });
          }
        }
      }
    });

    final station = await getStationById(stationId);
    if (station == null) {
      throw Exception('Failed to create station');
    }

    return station;
  }

  /// Delete station
  Future<void> deleteStation(String stationId) async {
    await _db.transaction((ctx) async {
      // Delete connectors first
      await ctx.query('''
        DELETE FROM connectors WHERE charger_id IN (
          SELECT id FROM chargers WHERE station_id = @station_id
        )
      ''', substitutionValues: {'station_id': stationId});

      // Delete chargers
      await ctx.query(
        'DELETE FROM chargers WHERE station_id = @station_id',
        substitutionValues: {'station_id': stationId},
      );

      // Delete station
      await ctx.query(
        'DELETE FROM stations WHERE id = @station_id',
        substitutionValues: {'station_id': stationId},
      );
    });
  }

  /// Get available connectors for a station
  Future<List<Connector>> getAvailableConnectors(String stationId) async {
    final result = await _db.query('''
      SELECT c.id, c.charger_id, c.type, c.power_kw, c.status, c.created_at, c.updated_at
      FROM connectors c
      JOIN chargers ch ON c.charger_id = ch.id
      WHERE ch.station_id = @station_id AND c.status = 'available'
      ORDER BY c.power_kw DESC
    ''', substitutionValues: {'station_id': stationId});

    return result
        .map((row) => Connector(
              id: row[0] as String,
              chargerId: row[1] as String,
              type: ConnectorType.fromString(row[2] as String),
              powerKw: (row[3] as num).toDouble(),
              status: ConnectorStatus.fromString(row[4] as String),
              createdAt: row[5] as DateTime,
              updatedAt: row[6] as DateTime,
            ))
        .toList();
  }

  /// Update connector status
  Future<void> updateConnectorStatus(
      String connectorId, ConnectorStatus status) async {
    await _db.query(
      'UPDATE connectors SET status = @status, updated_at = @updated_at WHERE id = @id',
      substitutionValues: {
        'id': connectorId,
        'status': status.value,
        'updated_at': DateTime.now(),
      },
    );
  }

  /// Get stations owned by a user
  Future<List<Station>> getStationsByOwner(String ownerId) async {
    final result = await _db.query('''
      SELECT s.id, s.name, s.description, s.address, s.latitude, s.longitude,
             s.status, s.owner_id, s.created_at, s.updated_at,
             array_agg(DISTINCT c.id) as charger_ids,
             array_agg(DISTINCT c.status) as charger_statuses,
             array_agg(DISTINCT conn.id) as connector_ids,
             array_agg(DISTINCT conn.type) as connector_types,
             array_agg(DISTINCT conn.power_kw) as connector_powers,
             array_agg(DISTINCT conn.status) as connector_statuses
      FROM stations s
      LEFT JOIN chargers c ON s.id = c.station_id
      LEFT JOIN connectors conn ON c.id = conn.charger_id
      WHERE s.owner_id = @owner_id
      GROUP BY s.id, s.name, s.description, s.address, s.latitude, s.longitude,
               s.status, s.owner_id, s.created_at, s.updated_at
      ORDER BY s.created_at DESC
    ''', substitutionValues: {'owner_id': ownerId});

    final stations = <Station>[];
    for (final row in result) {
      final station = await _buildStationFromRow(row);
      stations.add(station);
    }

    return stations;
  }

  Future<Station> _buildStationFromRow(dynamic row) async {
    final chargerIds =
        (row[9] as List?)?.where((id) => id != null).cast<String>().toList() ??
            [];
    final chargerStatuses = (row[10] as List?)
            ?.where((status) => status != null)
            .cast<String>()
            .toList() ??
        [];
    final connectorIds =
        (row[11] as List?)?.where((id) => id != null).cast<String>().toList() ??
            [];
    final connectorTypes = (row[12] as List?)
            ?.where((type) => type != null)
            .cast<String>()
            .toList() ??
        [];
    final connectorPowers = (row[13] as List?)
            ?.where((power) => power != null)
            .cast<double>()
            .toList() ??
        [];
    final connectorStatuses = (row[14] as List?)
            ?.where((status) => status != null)
            .cast<String>()
            .toList() ??
        [];

    final chargers = <Charger>[];
    final chargerMap = <String, Charger>{};

    for (int i = 0; i < chargerIds.length; i++) {
      final chargerId = chargerIds[i];
      final chargerStatus = chargerStatuses[i];

      if (!chargerMap.containsKey(chargerId)) {
        chargerMap[chargerId] = Charger(
          id: chargerId,
          stationId: row[0] as String,
          status: ChargerStatus.fromString(chargerStatus),
          connectors: [],
          createdAt: DateTime.now(), // Would need to fetch actual dates
          updatedAt: DateTime.now(),
        );
      }
    }

    // Build connectors and assign to chargers
    for (int i = 0; i < connectorIds.length; i++) {
      final connectorId = connectorIds[i];
      final connectorType = connectorTypes[i];
      final connectorPower = connectorPowers[i];
      final connectorStatus = connectorStatuses[i];

      // Find which charger this connector belongs to
      final chargerResult = await _db.query(
        'SELECT charger_id FROM connectors WHERE id = @id',
        substitutionValues: {'id': connectorId},
      );

      if (chargerResult.isNotEmpty) {
        final chargerId = chargerResult.first[0] as String;
        final connector = Connector(
          id: connectorId,
          chargerId: chargerId,
          type: ConnectorType.fromString(connectorType),
          powerKw: connectorPower,
          status: ConnectorStatus.fromString(connectorStatus),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        if (chargerMap.containsKey(chargerId)) {
          chargerMap[chargerId]!.connectors.add(connector);
        }
      }
    }

    chargers.addAll(chargerMap.values);

    return Station(
      id: row[0] as String,
      name: row[1] as String,
      description: row[2] as String,
      address: row[3] as String,
      latitude: (row[4] as num).toDouble(),
      longitude: (row[5] as num).toDouble(),
      status: StationStatus.fromString(row[6] as String),
      ownerId: row[7] as String,
      chargers: chargers,
      createdAt: row[8] as DateTime,
      updatedAt: row[9] as DateTime,
    );
  }
}
