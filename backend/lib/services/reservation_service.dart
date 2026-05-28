import '../core/database/database_connection.dart';
import '../models/reservation.dart';
import '../models/station.dart';

class ReservationService {
  final DatabaseConnection _db;

  ReservationService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Update an existing reservation
  Future<Reservation> updateReservation(
    String reservationId, {
    DateTime? startTime,
    DateTime? endTime,
    String? notes,
    String? status,
  }) async {
    final updates = <String, dynamic>{};

    if (startTime != null) updates['start_time'] = startTime;
    if (endTime != null) updates['end_time'] = endTime;
    if (notes != null) updates['notes'] = notes;
    if (status != null) updates['status'] = status;
    updates['updated_at'] = DateTime.now();

    // Construir query dinámicamente
    final setClauses = updates.keys.map((k) => '$k = @$k').join(', ');

    await _db.query('''
      UPDATE reservations SET $setClauses WHERE id = @id
    ''', substitutionValues: {
      'id': reservationId,
      ...updates,
    });

    final reservation = await getReservationById(reservationId);
    if (reservation == null) {
      throw Exception('Reservation not found');
    }
    return reservation;
  }

  /// Confirm a reservation
  Future<Reservation> confirmReservation(String reservationId) async {
    return await updateReservation(reservationId, status: 'confirmed');
  }

  /// Start charging from a reservation
  Future<Reservation> startChargingFromReservation(String reservationId) async {
    return await updateReservation(reservationId, status: 'active');
  }

  /// Extend a reservation
  Future<Reservation> extendReservation(
    String reservationId,
    String userId,
    DateTime newEndTime,
  ) async {
    final reservation = await getReservationById(reservationId);
    if (reservation == null) {
      throw Exception('Reservation not found');
    }

    if (reservation.userId != userId) {
      throw Exception('Not authorized to modify this reservation');
    }

    // Verificar que el nuevo horario no tenga conflictos
    final conflicts = await _db.query('''
      SELECT id FROM reservations
      WHERE charger_connector_id = @connector_id
      AND id != @reservation_id
      AND status IN ('confirmed', 'active')
      AND (
        (start_time <= @new_start AND end_time > @new_start) OR
        (start_time < @new_end AND end_time >= @new_end)
      )
    ''', substitutionValues: {
      'connector_id': reservation.connectorId,
      'reservation_id': reservationId,
      'new_start': reservation.startTime,
      'new_end': newEndTime,
    });

    if (conflicts.isNotEmpty) {
      throw Exception('New time slot is not available');
    }

    return await updateReservation(
      reservationId,
      endTime: newEndTime,
      notes: 'Extended from ${reservation.endTime} to $newEndTime',
    );
  }

  /// Get active reservations for a user
  Future<List<Reservation>> getActiveReservations(String userId) async {
    final result = await _db.query('''
      SELECT * FROM reservations 
      WHERE user_id = @user_id AND status IN ('pending', 'confirmed', 'active')
      ORDER BY start_time ASC
    ''', substitutionValues: {'user_id': userId});

    return result.map((row) => _mapRowToReservation(row)).toList();
  }

  /// Get reservation history for a user
  Future<List<Reservation>> getReservationHistory(
    String userId, {
    int limit = 50,
    String? status,
  }) async {
    var query = 'SELECT * FROM reservations WHERE user_id = @user_id';
    final params = <String, dynamic>{'user_id': userId, 'limit': limit};

    if (status != null) {
      query += ' AND status = @status';
      params['status'] = status;
    }

    query += ' ORDER BY start_time DESC LIMIT @limit';

    final result = await _db.query(query, substitutionValues: params);

    return result.map((row) => _mapRowToReservation(row)).toList();
  }

  /// Get reservations by date range
  Future<List<Reservation>> getReservationsByDate({
    DateTime? startDate,
    DateTime? endDate,
    String? status,
  }) async {
    var query = 'SELECT * FROM reservations WHERE 1=1';
    final params = <String, dynamic>{};

    if (startDate != null) {
      query += ' AND start_time >= @start_date';
      params['start_date'] = startDate;
    }

    if (endDate != null) {
      query += ' AND start_time <= @end_date';
      params['end_date'] = endDate;
    }

    if (status != null) {
      query += ' AND status = @status';
      params['status'] = status;
    }

    query += ' ORDER BY start_time ASC';

    final result = await _db.query(query, substitutionValues: params);

    return result.map((row) => _mapRowToReservation(row)).toList();
  }

  /// Check if time slot is available for a connector
  Future<bool> checkAvailability({
    required String connectorId,
    required DateTime startTime,
    required DateTime endTime,
    String? excludeReservationId,
  }) async {
    var query = '''
      SELECT COUNT(*) FROM reservations
      WHERE charger_connector_id = @connector_id
      AND status IN ('pending', 'confirmed', 'active')
      AND (
        (start_time <= @start_time AND end_time > @start_time) OR
        (start_time < @end_time AND end_time >= @end_time) OR
        (start_time >= @start_time AND end_time <= @end_time)
      )
    ''';

    final params = <String, dynamic>{
      'connector_id': connectorId,
      'start_time': startTime,
      'end_time': endTime,
    };

    if (excludeReservationId != null) {
      query += ' AND id != @exclude_id';
      params['exclude_id'] = excludeReservationId;
    }

    final result = await _db.query(query, substitutionValues: params);

    return (result.first[0] as int?) == 0;
  }

  /// Complete a reservation
  Future<Reservation> completeReservation(String reservationId) async {
    return await updateReservation(reservationId, status: 'completed');
  }

  /// Delete a reservation
  Future<void> deleteReservation(String reservationId) async {
    await _db.query(
      'DELETE FROM reservations WHERE id = @id',
      substitutionValues: {'id': reservationId},
    );
  }

  /// Map database row to Reservation object
  Reservation _mapRowToReservation(List<dynamic> row) {
    return Reservation(
      id: row[0].toString(),
      userId: row[1].toString(),
      stationId: row[2].toString(),
      connectorId: row[3].toString(),
      startTime: row[4] as DateTime? ?? DateTime.now(),
      endTime:
          row[5] as DateTime? ?? DateTime.now().add(const Duration(hours: 1)),
      status: ReservationStatus.fromString(row[6]?.toString() ?? 'pending'),
      estimatedCost: row[7] as double?,
      notes: row[8]?.toString(),
      createdAt: row[9] as DateTime? ?? DateTime.now(),
      updatedAt: row[10] as DateTime? ?? DateTime.now(),
      // Additional required fields - set to defaults
      connectorPower: 22.0,
      connectorType: ConnectorType.type2,
      stationAddress: '',
      stationName: '',
    );
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Create a new reservation
  Future<Reservation> createReservation({
    required String userId,
    required String stationId,
    required String connectorId,
    required DateTime startTime,
    required DateTime endTime,
    double? estimatedCost,
    String? notes,
  }) async {
    // Check if connector is available for the time slot
    final conflicts = await _db.query('''
      SELECT id FROM reservations
      WHERE connector_id = @connector_id
      AND status IN ('confirmed', 'active')
      AND (
        (start_time <= @start_time AND end_time > @start_time) OR
        (start_time < @end_time AND end_time >= @end_time) OR
        (start_time >= @start_time AND end_time <= @end_time)
      )
    ''', substitutionValues: {
      'connector_id': connectorId,
      'start_time': startTime,
      'end_time': endTime,
    });

    if (conflicts.isNotEmpty) {
      throw Exception('Connector is not available for the selected time slot');
    }

    // Check if connector belongs to station
    final connectorCheck = await _db.query('''
      SELECT c.id FROM connectors c
      JOIN chargers ch ON c.charger_id = ch.id
      WHERE c.id = @connector_id AND ch.station_id = @station_id
    ''', substitutionValues: {
      'connector_id': connectorId,
      'station_id': stationId,
    });

    if (connectorCheck.isEmpty) {
      throw Exception('Connector does not belong to the specified station');
    }

    final reservationId =
        'reservation_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO reservations (
        id, user_id, station_id, connector_id, start_time, end_time,
        status, estimated_cost, notes, created_at, updated_at
      ) VALUES (
        @id, @user_id, @station_id, @connector_id, @start_time, @end_time,
        @status, @estimated_cost, @notes, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': reservationId,
      'user_id': userId,
      'station_id': stationId,
      'connector_id': connectorId,
      'start_time': startTime,
      'end_time': endTime,
      'status': ReservationStatus.confirmed.value,
      'estimated_cost': estimatedCost,
      'notes': notes,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    final reservation = await getReservationById(reservationId);
    if (reservation == null) {
      throw Exception('Failed to create reservation');
    }

    return reservation;
  }

  /// Get reservation by ID
  Future<Reservation?> getReservationById(String reservationId) async {
    final result = await _db.query('''
      SELECT r.id, r.user_id, r.station_id, r.connector_id, r.start_time, r.end_time,
             r.status, r.actual_start_time, r.actual_end_time, r.estimated_cost,
             r.actual_cost, r.cancellation_reason, r.notes, r.created_at, r.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power
      FROM reservations r
      JOIN stations s ON r.station_id = s.id
      JOIN connectors c ON r.connector_id = c.id
      WHERE r.id = @id
    ''', substitutionValues: {'id': reservationId});

    if (result.isEmpty) {
      return null;
    }

    final row = result.first;
    return Reservation(
      id: row[0] as String,
      userId: row[1] as String,
      stationId: row[2] as String,
      connectorId: row[3] as String,
      startTime: row[4] as DateTime,
      endTime: row[5] as DateTime,
      status: ReservationStatus.fromString(row[6] as String),
      actualStartTime: row[7] as DateTime?,
      actualEndTime: row[8] as DateTime?,
      estimatedCost: (row[9] as num?)?.toDouble(),
      actualCost: (row[10] as num?)?.toDouble(),
      cancellationReason: row[11] as String?,
      notes: row[12] as String?,
      stationName: row[14] as String,
      stationAddress: row[15] as String,
      connectorType: ConnectorType.fromString(row[16] as String),
      connectorPower: (row[17] as num).toDouble(),
      createdAt: row[13] as DateTime,
      updatedAt: row[18] as DateTime,
    );
  }

  /// Get reservations for a user
  Future<List<Reservation>> getUserReservations(
    String userId, {
    ReservationStatus? status,
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT r.id, r.user_id, r.station_id, r.connector_id, r.start_time, r.end_time,
             r.status, r.actual_start_time, r.actual_end_time, r.estimated_cost,
             r.actual_cost, r.cancellation_reason, r.notes, r.created_at, r.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power
      FROM reservations r
      JOIN stations s ON r.station_id = s.id
      JOIN connectors c ON r.connector_id = c.id
      WHERE r.user_id = @user_id
    ''';

    final substitutionValues = <String, dynamic>{'user_id': userId};

    if (status != null) {
      query += ' AND r.status = @status';
      substitutionValues['status'] = status.value;
    }

    query += ' ORDER BY r.start_time DESC';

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
    final reservations = <Reservation>[];

    for (final row in result) {
      final reservation = Reservation(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String,
        connectorId: row[3] as String,
        startTime: row[4] as DateTime,
        endTime: row[5] as DateTime,
        status: ReservationStatus.fromString(row[6] as String),
        actualStartTime: row[7] as DateTime?,
        actualEndTime: row[8] as DateTime?,
        estimatedCost: (row[9] as num?)?.toDouble(),
        actualCost: (row[10] as num?)?.toDouble(),
        cancellationReason: row[11] as String?,
        notes: row[12] as String?,
        stationName: row[14] as String,
        stationAddress: row[15] as String,
        connectorType: ConnectorType.fromString(row[16] as String),
        connectorPower: (row[17] as num).toDouble(),
        createdAt: row[13] as DateTime,
        updatedAt: row[18] as DateTime,
      );
      reservations.add(reservation);
    }

    return reservations;
  }

  /// Get reservations for a station
  Future<List<Reservation>> getStationReservations(
    String stationId, {
    DateTime? startDate,
    DateTime? endDate,
    ReservationStatus? status,
  }) async {
    var query = '''
      SELECT r.id, r.user_id, r.station_id, r.connector_id, r.start_time, r.end_time,
             r.status, r.actual_start_time, r.actual_end_time, r.estimated_cost,
             r.actual_cost, r.cancellation_reason, r.notes, r.created_at, r.updated_at,
             s.name as station_name, s.address as station_address,
             c.type as connector_type, c.power_kw as connector_power,
             u.first_name, u.last_name, u.email
      FROM reservations r
      JOIN stations s ON r.station_id = s.id
      JOIN connectors c ON r.connector_id = c.id
      JOIN users u ON r.user_id = u.id
      WHERE r.station_id = @station_id
    ''';

    final substitutionValues = <String, dynamic>{'station_id': stationId};

    if (startDate != null) {
      query += ' AND r.start_time >= @start_date';
      substitutionValues['start_date'] = startDate;
    }

    if (endDate != null) {
      query += ' AND r.end_time <= @end_date';
      substitutionValues['end_date'] = endDate;
    }

    if (status != null) {
      query += ' AND r.status = @status';
      substitutionValues['status'] = status.value;
    }

    query += ' ORDER BY r.start_time ASC';

    final result =
        await _db.query(query, substitutionValues: substitutionValues);
    final reservations = <Reservation>[];

    for (final row in result) {
      final reservation = Reservation(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String,
        connectorId: row[3] as String,
        startTime: row[4] as DateTime,
        endTime: row[5] as DateTime,
        status: ReservationStatus.fromString(row[6] as String),
        actualStartTime: row[7] as DateTime?,
        actualEndTime: row[8] as DateTime?,
        estimatedCost: (row[9] as num?)?.toDouble(),
        actualCost: (row[10] as num?)?.toDouble(),
        cancellationReason: row[11] as String?,
        notes: row[12] as String?,
        stationName: row[14] as String,
        stationAddress: row[15] as String,
        connectorType: ConnectorType.fromString(row[16] as String),
        connectorPower: (row[17] as num).toDouble(),
        userName: '${row[19]} ${row[20]}',
        userEmail: row[21] as String,
        createdAt: row[13] as DateTime,
        updatedAt: row[18] as DateTime,
      );
      reservations.add(reservation);
    }

    return reservations;
  }

  /// Cancel reservation
  Future<void> cancelReservation(
    String reservationId,
    String userId, {
    String? reason,
  }) async {
    // Check if reservation exists and belongs to user
    final reservation = await getReservationById(reservationId);
    if (reservation == null) {
      throw Exception('Reservation not found');
    }

    if (reservation.userId != userId) {
      throw Exception('Unauthorized to cancel this reservation');
    }

    if (reservation.status != ReservationStatus.confirmed) {
      throw Exception('Can only cancel confirmed reservations');
    }

    // Check if cancellation is within allowed time (e.g., 1 hour before)
    final now = DateTime.now();
    final hoursUntilStart = reservation.startTime.difference(now).inHours;

    if (hoursUntilStart < 1) {
      throw Exception(
          'Cannot cancel reservation less than 1 hour before start time');
    }

    await _db.query('''
      UPDATE reservations SET
        status = @status,
        cancellation_reason = @reason,
        updated_at = @updated_at
      WHERE id = @id
    ''', substitutionValues: {
      'id': reservationId,
      'status': ReservationStatus.cancelled.value,
      'reason': reason,
      'updated_at': DateTime.now(),
    });
  }

  /// Start charging session from reservation
  Future<String> startChargingSession(
      String reservationId, String userId) async {
    // Check if reservation exists and belongs to user
    final reservation = await getReservationById(reservationId);
    if (reservation == null) {
      throw Exception('Reservation not found');
    }

    if (reservation.userId != userId) {
      throw Exception('Unauthorized to start this session');
    }

    if (reservation.status != ReservationStatus.confirmed) {
      throw Exception('Reservation must be confirmed to start charging');
    }

    // Check if start time is within allowed window
    final now = DateTime.now();
    final minutesUntilStart = reservation.startTime.difference(now).inMinutes;
    final minutesAfterStart = now.difference(reservation.startTime).inMinutes;

    if (minutesUntilStart > 15) {
      throw Exception(
          'Cannot start charging more than 15 minutes before reservation time');
    }

    if (minutesAfterStart > 60) {
      throw Exception('Reservation has expired');
    }

    final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';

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
        'station_id': reservation.stationId,
        'connector_id': reservation.connectorId,
        'reservation_id': reservationId,
        'start_time': now,
        'status': 'active',
        'created_at': now,
        'updated_at': now,
      });

      // Update reservation
      await ctx.query('''
        UPDATE reservations SET
          status = @status,
          actual_start_time = @actual_start_time,
          updated_at = @updated_at
        WHERE id = @id
      ''', substitutionValues: {
        'id': reservationId,
        'status': ReservationStatus.active.value,
        'actual_start_time': now,
        'updated_at': now,
      });

      // Update connector status
      await ctx.query(
        'UPDATE connectors SET status = @status, updated_at = @updated_at WHERE id = @connector_id',
        substitutionValues: {
          'connector_id': reservation.connectorId,
          'status': 'occupied',
          'updated_at': now,
        },
      );
    });

    return sessionId;
  }
}
