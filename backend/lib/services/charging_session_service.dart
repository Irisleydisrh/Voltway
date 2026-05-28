import '../core/database/database_connection.dart';
import '../models/charging_session.dart';
import '../models/station.dart';

/// Modelo simple de sesión de carga que coincide con la estructura de la BD
class SimpleChargingSession {
  final String id;
  final String userId;
  final String? reservationId;
  final String connectorId;
  final String? vehicleId;
  final String stationId;
  final DateTime startTime;
  final DateTime? endTime;
  final int? duration;
  final double? energyDelivered;
  final double? cost;
  final String status;

  SimpleChargingSession({
    required this.id,
    required this.userId,
    this.reservationId,
    required this.connectorId,
    this.vehicleId,
    required this.stationId,
    required this.startTime,
    this.endTime,
    this.duration,
    this.energyDelivered,
    this.cost,
    required this.status,
  });

  factory SimpleChargingSession.fromRow(List<dynamic> row) {
    return SimpleChargingSession(
      id: row[0].toString(),
      userId: row[1].toString(),
      reservationId: row[2]?.toString(),
      connectorId: row[3].toString(),
      vehicleId: row[4]?.toString(),
      stationId: row[5].toString(),
      startTime: row[7] as DateTime,
      endTime: row[8] as DateTime?,
      duration: row[9] as int?,
      energyDelivered: row[10] as double?,
      cost: row[11] as double?,
      status: row[12].toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'reservationId': reservationId,
        'connectorId': connectorId,
        'vehicleId': vehicleId,
        'stationId': stationId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'duration': duration,
        'energyDelivered': energyDelivered,
        'cost': cost,
        'status': status,
      };
}

class ChargingSessionService {
  final DatabaseConnection _db;

  ChargingSessionService(this._db);

  // ============================================
  // MÉTODOS FALTANTES
  // ============================================

  /// Create a new charging session
  Future<SimpleChargingSession> createSession({
    required String userId,
    required String stationId,
    required String connectorId,
    String? reservationId,
    String? vehicleId,
    String status = 'active',
  }) async {
    final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();

    // Verificar disponibilidad del conector
    final connectorCheck = await _db.query('''
      SELECT status FROM charger_connectors WHERE id = @connector_id
    ''', substitutionValues: {'connector_id': connectorId});

    if (connectorCheck.isEmpty) {
      throw Exception('Connector not found');
    }

    final connectorStatus = connectorCheck.first[0] as String;
    if (connectorStatus != 'available') {
      throw Exception('Connector is not available');
    }

    // Crear sesión de carga
    await _db.query('''
      INSERT INTO charging_sessions (
        id, user_id, station_id, charger_connector_id, reservation_id, vehicle_id,
        start_time, status, created_at, updated_at
      ) VALUES (
        @id, @user_id, @station_id, @connector_id, @reservation_id, @vehicle_id,
        @start_time, @status, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': sessionId,
      'user_id': userId,
      'station_id': stationId,
      'connector_id': connectorId,
      'reservation_id': reservationId,
      'vehicle_id': vehicleId,
      'start_time': now,
      'status': status,
      'created_at': now,
      'updated_at': now,
    });

    // Actualizar estado del conector
    await _db.query(
      'UPDATE charger_connectors SET status = @status, updated_at = @updated_at WHERE id = @connector_id',
      substitutionValues: {
        'connector_id': connectorId,
        'status': 'occupied',
        'updated_at': now,
      },
    );

    return SimpleChargingSession(
      id: sessionId,
      userId: userId,
      connectorId: connectorId,
      stationId: stationId,
      startTime: now,
      status: status,
    );
  }

  /// Pause a charging session
  Future<SimpleChargingSession> pauseSession(String sessionId) async {
    final now = DateTime.now();

    await _db.query('''
      UPDATE charging_sessions 
      SET status = 'paused', updated_at = @updated_at 
      WHERE id = @id AND status = 'active'
    ''', substitutionValues: {'id': sessionId, 'updated_at': now});

    final result = await _db.query(
      'SELECT * FROM charging_sessions WHERE id = @id',
      substitutionValues: {'id': sessionId},
    );

    if (result.isEmpty) {
      throw Exception('Session not found');
    }

    return SimpleChargingSession.fromRow(result.first);
  }

  /// Resume a charging session
  Future<SimpleChargingSession> resumeSession(String sessionId) async {
    final now = DateTime.now();

    await _db.query('''
      UPDATE charging_sessions 
      SET status = 'active', updated_at = @updated_at 
      WHERE id = @id AND status = 'paused'
    ''', substitutionValues: {'id': sessionId, 'updated_at': now});

    final result = await _db.query(
      'SELECT * FROM charging_sessions WHERE id = @id',
      substitutionValues: {'id': sessionId},
    );

    if (result.isEmpty) {
      throw Exception('Session not found');
    }

    return SimpleChargingSession.fromRow(result.first);
  }

  /// Get session status
  Future<String> getSessionStatus(String sessionId) async {
    final result = await _db.query(
      'SELECT status FROM charging_sessions WHERE id = @id',
      substitutionValues: {'id': sessionId},
    );

    if (result.isEmpty) {
      throw Exception('Session not found');
    }

    return result.first[0] as String;
  }

  /// Get active sessions for a user
  Future<List<SimpleChargingSession>> getActiveSessionsForUser(
      String userId) async {
    final result = await _db.query('''
      SELECT * FROM charging_sessions 
      WHERE user_id = @user_id AND status IN ('active', 'paused')
      ORDER BY start_time DESC
    ''', substitutionValues: {'user_id': userId});

    return result.map((row) => SimpleChargingSession.fromRow(row)).toList();
  }

  /// Get sessions for a station
  Future<List<SimpleChargingSession>> getStationSessions(String stationId,
      {int limit = 50}) async {
    final result = await _db.query('''
      SELECT * FROM charging_sessions 
      WHERE station_id = @station_id
      ORDER BY start_time DESC
      LIMIT @limit
    ''', substitutionValues: {'station_id': stationId, 'limit': limit});

    return result.map((row) => SimpleChargingSession.fromRow(row)).toList();
  }

  /// Get session history
  Future<List<SimpleChargingSession>> getSessionHistory(String userId,
      {int limit = 50}) async {
    final result = await _db.query('''
      SELECT * FROM charging_sessions 
      WHERE user_id = @user_id AND status IN ('completed', 'interrupted', 'failed')
      ORDER BY start_time DESC
      LIMIT @limit
    ''', substitutionValues: {'user_id': userId, 'limit': limit});

    return result.map((row) => SimpleChargingSession.fromRow(row)).toList();
  }

  /// Emergency stop a session
  Future<SimpleChargingSession> emergencyStopSession(String sessionId,
      {String? reason}) async {
    final now = DateTime.now();

    await _db.query('''
      UPDATE charging_sessions 
      SET status = 'interrupted', end_time = @end_time, notes = @notes, updated_at = @updated_at 
      WHERE id = @id
    ''', substitutionValues: {
      'id': sessionId,
      'end_time': now,
      'notes': reason ?? 'Emergency stop',
      'updated_at': now,
    });

    final result = await _db.query(
      'SELECT * FROM charging_sessions WHERE id = @id',
      substitutionValues: {'id': sessionId},
    );

    if (result.isEmpty) {
      throw Exception('Session not found');
    }

    return SimpleChargingSession.fromRow(result.first);
  }

  /// Get consumption data for a session
  Future<Map<String, dynamic>> getConsumptionData(String sessionId) async {
    final result = await _db.query(
      'SELECT energy_delivered, duration, cost, max_power, average_power, efficiency, start_soc, end_soc, power_curve FROM charging_sessions WHERE id = @id',
      substitutionValues: {'id': sessionId},
    );

    if (result.isEmpty) {
      throw Exception('Session not found');
    }

    final row = result.first;
    return {
      'energyDelivered': row[0] ?? 0.0,
      'duration': row[1] ?? 0,
      'cost': row[2] ?? 0.0,
      'maxPower': row[3] ?? 0.0,
      'averagePower': row[4] ?? 0.0,
      'efficiency': row[5] ?? 0.0,
      'startSoc': row[6] ?? 0.0,
      'endSoc': row[7] ?? 0.0,
      'powerCurve': row[8] ?? {},
    };
  }

  /// Start a new charging session
  Future<ChargingSession> startSession({
    required String userId,
    required String stationId,
    required String connectorId,
    String? reservationId,
  }) async {
    final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();

    // Check if connector is available
    final connectorCheck = await _db.query('''
      SELECT status FROM connectors WHERE id = @connector_id
    ''', substitutionValues: {'connector_id': connectorId});

    if (connectorCheck.isEmpty) {
      throw Exception('Connector not found');
    }

    final connectorStatus = connectorCheck.first[0] as String;
    if (connectorStatus != 'available') {
      throw Exception('Connector is not available');
    }

    // Check if connector belongs to station
    final stationCheck = await _db.query('''
      SELECT c.id FROM connectors c
      JOIN chargers ch ON c.charger_id = ch.id
      WHERE c.id = @connector_id AND ch.station_id = @station_id
    ''', substitutionValues: {
      'connector_id': connectorId,
      'station_id': stationId,
    });

    if (stationCheck.isEmpty) {
      throw Exception('Connector does not belong to the specified station');
    }

    await _db.transaction((ctx) async {
      // Create charging session
      await ctx.query('''
        INSERT INTO charging_sessions (
          id, user_id, station_id, connector_id, reservation_id,
          start_time, status, created_at, updated_at
        ) VALUES (
          @id, @user_id, @station_id, @connector_id, @reservation_id,
          @start_time, @status, @created_at, @updated_at
        )
      ''', substitutionValues: {
        'id': sessionId,
        'user_id': userId,
        'station_id': stationId,
        'connector_id': connectorId,
        'reservation_id': reservationId,
        'start_time': now,
        'status': 'active',
        'created_at': now,
        'updated_at': now,
      });

      // Update connector status
      await ctx.query(
        'UPDATE connectors SET status = @status, updated_at = @updated_at WHERE id = @connector_id',
        substitutionValues: {
          'connector_id': connectorId,
          'status': 'occupied',
          'updated_at': now,
        },
      );

      // If this is from a reservation, update reservation status
      if (reservationId != null) {
        await ctx.query('''
          UPDATE reservations SET
            status = @status,
            actual_start_time = @actual_start_time,
            updated_at = @updated_at
          WHERE id = @reservation_id
        ''', substitutionValues: {
          'reservation_id': reservationId,
          'status': 'active',
          'actual_start_time': now,
          'updated_at': now,
        });
      }
    });

    final session = await getSessionById(sessionId);
    if (session == null) {
      throw Exception('Failed to create charging session');
    }

    return session;
  }

  /// Stop a charging session
  Future<ChargingSession> stopSession(String sessionId, String userId) async {
    final now = DateTime.now();

    // Get session details
    final session = await getSessionById(sessionId);
    if (session == null) {
      throw Exception('Session not found');
    }

    if (session.userId != userId) {
      throw Exception('Unauthorized to stop this session');
    }

    if (session.status != 'active') {
      throw Exception('Session is not active');
    }

    // Calculate duration and energy consumed (mock data for now)
    final duration = now.difference(session.startTime);
    final energyConsumed =
        _calculateEnergyConsumed(duration, session.connectorPower);

    // Calculate cost
    final cost = _calculateCost(energyConsumed, session.connectorPower);

    await _db.transaction((ctx) async {
      // Update session
      await ctx.query('''
        UPDATE charging_sessions SET
          end_time = @end_time,
          duration_minutes = @duration_minutes,
          energy_consumed = @energy_consumed,
          cost = @cost,
          status = @status,
          updated_at = @updated_at
        WHERE id = @id
      ''', substitutionValues: {
        'id': sessionId,
        'end_time': now,
        'duration_minutes': duration.inMinutes,
        'energy_consumed': energyConsumed,
        'cost': cost,
        'status': 'completed',
        'updated_at': now,
      });

      // Update connector status
      await ctx.query(
        'UPDATE connectors SET status = @status, updated_at = @updated_at WHERE id = @connector_id',
        substitutionValues: {
          'connector_id': session.connectorId,
          'status': 'available',
          'updated_at': now,
        },
      );

      // If this was from a reservation, update reservation
      if (session.reservationId != null) {
        await ctx.query('''
          UPDATE reservations SET
            status = @status,
            actual_end_time = @actual_end_time,
            actual_cost = @actual_cost,
            updated_at = @updated_at
          WHERE id = @reservation_id
        ''', substitutionValues: {
          'reservation_id': session.reservationId,
          'status': 'completed',
          'actual_end_time': now,
          'actual_cost': cost,
          'updated_at': now,
        });
      }
    });

    final updatedSession = await getSessionById(sessionId);
    if (updatedSession == null) {
      throw Exception('Failed to update session');
    }

    return updatedSession;
  }

  /// Get session by ID
  Future<ChargingSession?> getSessionById(String sessionId) async {
    final result = await _db.query('''
      SELECT cs.id, cs.user_id, cs.station_id, cs.connector_id, cs.reservation_id,
             cs.start_time, cs.end_time, cs.duration_minutes, cs.energy_consumed,
             cs.cost, cs.status, cs.created_at, cs.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power,
             u.first_name, u.last_name, u.email
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      JOIN connectors c ON cs.connector_id = c.id
      JOIN users u ON cs.user_id = u.id
      WHERE cs.id = @id
    ''', substitutionValues: {'id': sessionId});

    if (result.isEmpty) {
      return null;
    }

    final row = result.first;
    return ChargingSession(
      id: row[0] as String,
      userId: row[1] as String,
      stationId: row[2] as String,
      connectorId: row[3] as String,
      reservationId: row[4] as String?,
      startTime: row[5] as DateTime,
      endTime: row[6] as DateTime?,
      durationMinutes: row[7] as int?,
      energyConsumed: (row[8] as num?)?.toDouble(),
      cost: (row[9] as num?)?.toDouble(),
      status: row[10] as String,
      stationName: row[13] as String,
      stationAddress: row[14] as String,
      connectorType: ConnectorType.fromString(row[15] as String),
      connectorPower: (row[16] as num).toDouble(),
      userName: row[17] != null ? '${row[17]} ${row[18]}' : null,
      userEmail: row[19] as String?,
      createdAt: row[11] as DateTime,
      updatedAt: row[12] as DateTime,
    );
  }

  /// Get active sessions for a user
  Future<List<ChargingSession>> getActiveUserSessions(String userId) async {
    final result = await _db.query('''
      SELECT cs.id, cs.user_id, cs.station_id, cs.connector_id, cs.reservation_id,
             cs.start_time, cs.end_time, cs.duration_minutes, cs.energy_consumed,
             cs.cost, cs.status, cs.created_at, cs.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      JOIN connectors c ON cs.connector_id = c.id
      WHERE cs.user_id = @user_id AND cs.status = 'active'
      ORDER BY cs.start_time DESC
    ''', substitutionValues: {'user_id': userId});

    final sessions = <ChargingSession>[];

    for (final row in result) {
      final session = ChargingSession(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String,
        connectorId: row[3] as String,
        reservationId: row[4] as String?,
        startTime: row[5] as DateTime,
        endTime: row[6] as DateTime?,
        durationMinutes: row[7] as int?,
        energyConsumed: (row[8] as num?)?.toDouble(),
        cost: (row[9] as num?)?.toDouble(),
        status: row[10] as String,
        stationName: row[13] as String,
        stationAddress: row[14] as String,
        connectorType: ConnectorType.fromString(row[15] as String),
        connectorPower: (row[16] as num).toDouble(),
        createdAt: row[11] as DateTime,
        updatedAt: row[12] as DateTime,
      );
      sessions.add(session);
    }

    return sessions;
  }

  /// Get sessions for a user
  Future<List<ChargingSession>> getUserSessions(
    String userId, {
    String? status,
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT cs.id, cs.user_id, cs.station_id, cs.connector_id, cs.reservation_id,
             cs.start_time, cs.end_time, cs.duration_minutes, cs.energy_consumed,
             cs.cost, cs.status, cs.created_at, cs.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      JOIN connectors c ON cs.connector_id = c.id
      WHERE cs.user_id = @user_id
    ''';

    final substitutionValues = <String, dynamic>{'user_id': userId};

    if (status != null) {
      query += ' AND cs.status = @status';
      substitutionValues['status'] = status;
    }

    query += ' ORDER BY cs.start_time DESC';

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
    final sessions = <ChargingSession>[];

    for (final row in result) {
      final session = ChargingSession(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String,
        connectorId: row[3] as String,
        reservationId: row[4] as String?,
        startTime: row[5] as DateTime,
        endTime: row[6] as DateTime?,
        durationMinutes: row[7] as int?,
        energyConsumed: (row[8] as num?)?.toDouble(),
        cost: (row[9] as num?)?.toDouble(),
        status: row[10] as String,
        stationName: row[13] as String,
        stationAddress: row[14] as String,
        connectorType: ConnectorType.fromString(row[15] as String),
        connectorPower: (row[16] as num).toDouble(),
        createdAt: row[11] as DateTime,
        updatedAt: row[12] as DateTime,
      );
      sessions.add(session);
    }

    return sessions;
  }

  Future<List<ChargingSession>> getActiveStationSessions(
      String stationId) async {
    final result = await _db.query('''
      SELECT cs.id, cs.user_id, cs.station_id, cs.connector_id, cs.reservation_id,
             cs.start_time, cs.end_time, cs.duration_minutes, cs.energy_consumed,
             cs.cost, cs.status, cs.created_at, cs.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power,
             u.first_name, u.last_name, u.email
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      JOIN connectors c ON cs.connector_id = c.id
      JOIN users u ON cs.user_id = u.id
      WHERE cs.station_id = @station_id AND cs.status = 'active'
      ORDER BY cs.start_time ASC
    ''', substitutionValues: {'station_id': stationId});

    final sessions = <ChargingSession>[];

    for (final row in result) {
      final session = ChargingSession(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String,
        connectorId: row[3] as String,
        reservationId: row[4] as String?,
        startTime: row[5] as DateTime,
        endTime: row[6] as DateTime?,
        durationMinutes: row[7] as int?,
        energyConsumed: (row[8] as num?)?.toDouble(),
        cost: (row[9] as num?)?.toDouble(),
        status: row[10] as String,
        stationName: row[13] as String,
        stationAddress: row[14] as String,
        connectorType: ConnectorType.fromString(row[15] as String),
        connectorPower: (row[16] as num).toDouble(),
        userName: '${row[17]} ${row[18]}',
        userEmail: row[19] as String,
        createdAt: row[11] as DateTime,
        updatedAt: row[12] as DateTime,
      );
      sessions.add(session);
    }

    return sessions;
  }

  /// Update session with real-time data
  Future<void> updateSessionData(
    String sessionId, {
    double? energyConsumed,
    double? currentPower,
    Map<String, dynamic>? additionalData,
  }) async {
    final updateFields = <String>[];
    final substitutionValues = <String, dynamic>{
      'id': sessionId,
      'updated_at': DateTime.now(),
    };

    if (energyConsumed != null) {
      updateFields.add('energy_consumed = @energy_consumed');
      substitutionValues['energy_consumed'] = energyConsumed;
    }

    if (currentPower != null) {
      updateFields.add('current_power = @current_power');
      substitutionValues['current_power'] = currentPower;
    }

    if (additionalData != null) {
      updateFields.add('additional_data = @additional_data');
      substitutionValues['additional_data'] = additionalData;
    }

    if (updateFields.isNotEmpty) {
      updateFields.add('updated_at = @updated_at');

      await _db.query(
        'UPDATE charging_sessions SET ${updateFields.join(', ')} WHERE id = @id',
        substitutionValues: substitutionValues,
      );
    }
  }

  /// Force stop session (admin function)
  Future<void> forceStopSession(String sessionId, String reason) async {
    final now = DateTime.now();

    final session = await getSessionById(sessionId);
    if (session == null) {
      throw Exception('Session not found');
    }

    if (session.status != 'active') {
      throw Exception('Session is not active');
    }

    // Calculate final values
    final duration = now.difference(session.startTime);
    final energyConsumed =
        _calculateEnergyConsumed(duration, session.connectorPower);
    final cost = _calculateCost(energyConsumed, session.connectorPower);

    await _db.transaction((ctx) async {
      // Update session
      await ctx.query('''
        UPDATE charging_sessions SET
          end_time = @end_time,
          duration_minutes = @duration_minutes,
          energy_consumed = @energy_consumed,
          cost = @cost,
          status = @status,
          stop_reason = @stop_reason,
          updated_at = @updated_at
        WHERE id = @id
      ''', substitutionValues: {
        'id': sessionId,
        'end_time': now,
        'duration_minutes': duration.inMinutes,
        'energy_consumed': energyConsumed,
        'cost': cost,
        'status': 'stopped',
        'stop_reason': reason,
        'updated_at': now,
      });

      // Update connector status
      await ctx.query(
        'UPDATE connectors SET status = @status, updated_at = @updated_at WHERE id = @connector_id',
        substitutionValues: {
          'connector_id': session.connectorId,
          'status': 'available',
          'updated_at': now,
        },
      );

      // If this was from a reservation, update reservation
      if (session.reservationId != null) {
        await ctx.query('''
          UPDATE reservations SET
            status = @status,
            actual_end_time = @actual_end_time,
            actual_cost = @actual_cost,
            updated_at = @updated_at
          WHERE id = @reservation_id
        ''', substitutionValues: {
          'reservation_id': session.reservationId,
          'status': 'completed',
          'actual_end_time': now,
          'actual_cost': cost,
          'updated_at': now,
        });
      }
    });
  }

  /// Get session statistics
  Future<Map<String, dynamic>> getSessionStats(String userId) async {
    final result = await _db.query('''
      SELECT
        COUNT(*) as total_sessions,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_sessions,
        SUM(energy_consumed) as total_energy,
        SUM(cost) as total_cost,
        AVG(duration_minutes) as avg_duration,
        MAX(start_time) as last_session_date
      FROM charging_sessions
      WHERE user_id = @user_id AND status IN ('completed', 'stopped')
    ''', substitutionValues: {'user_id': userId});

    if (result.isEmpty) {
      return {
        'total_sessions': 0,
        'completed_sessions': 0,
        'total_energy': 0.0,
        'total_cost': 0.0,
        'avg_duration': 0.0,
        'last_session_date': null,
      };
    }

    final row = result.first;
    return {
      'total_sessions': row[0] as int,
      'completed_sessions': row[1] as int,
      'total_energy': (row[2] as num?)?.toDouble() ?? 0.0,
      'total_cost': (row[3] as num?)?.toDouble() ?? 0.0,
      'avg_duration': (row[4] as num?)?.toDouble() ?? 0.0,
      'last_session_date': row[5] as DateTime?,
    };
  }

  double _calculateEnergyConsumed(Duration duration, double powerKw) {
    // Simple calculation: power (kW) * time (hours)
    final hours = duration.inMinutes / 60.0;
    return powerKw * hours * 0.85; // 85% efficiency factor
  }

  double _calculateCost(double energyKwh, double powerKw) {
    // Base rate per kWh (could be configurable)
    const baseRatePerKwh = 0.25; // CUP per kWh

    // Peak hour multiplier (simplified)
    final now = DateTime.now();
    final isPeakHour = now.hour >= 17 && now.hour <= 21;
    final multiplier = isPeakHour ? 1.5 : 1.0;

    return energyKwh * baseRatePerKwh * multiplier;
  }
}
