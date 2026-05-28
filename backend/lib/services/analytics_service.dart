import '../core/database/database_connection.dart';
import '../models/analytics.dart';

class AnalyticsService {
  final DatabaseConnection _db;

  AnalyticsService(this._db);

  // ============================================
  // MÉTODOS FALTANTES QUE REQUIEREN LAS RUTAS
  // ============================================

  /// Get system stats - estadísticas generales del sistema
  Future<Map<String, dynamic>> getSystemStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT u.id) as total_users,
        COUNT(DISTINCT CASE WHEN u.is_active = true THEN u.id END) as active_users,
        COUNT(DISTINCT s.id) as total_stations,
        COUNT(DISTINCT CASE WHEN s.status = 'available' THEN s.id END) as available_stations,
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_delivered), 0) as total_energy,
        COALESCE(SUM(cs.cost), 0) as total_revenue,
        COUNT(DISTINCT r.id) as total_reservations
      FROM users u
      LEFT JOIN stations s ON true
      LEFT JOIN charging_sessions cs ON cs.start_time >= @start AND cs.start_time <= @end
      LEFT JOIN reservations r ON r.created_at >= @start AND r.created_at <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalUsers': 0,
        'activeUsers': 0,
        'totalStations': 0,
        'availableStations': 0,
        'totalSessions': 0,
        'totalEnergy': 0.0,
        'totalRevenue': 0.0,
        'totalReservations': 0,
      };
    }

    final row = result.first;
    return {
      'totalUsers': row[0] as int? ?? 0,
      'activeUsers': row[1] as int? ?? 0,
      'totalStations': row[2] as int? ?? 0,
      'availableStations': row[3] as int? ?? 0,
      'totalSessions': row[4] as int? ?? 0,
      'totalEnergy': (row[5] as num?)?.toDouble() ?? 0.0,
      'totalRevenue': (row[6] as num?)?.toDouble() ?? 0.0,
      'totalReservations': row[7] as int? ?? 0,
    };
  }

  /// Get user stats - estadísticas de usuarios
  Future<Map<String, dynamic>> getUserStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT u.id) as total_users,
        COUNT(DISTINCT CASE WHEN u.created_at >= @start THEN u.id END) as new_users,
        COUNT(DISTINCT cs.user_id) as users_with_sessions,
        COALESCE(AVG(cs.cost), 0) as avg_spending
      FROM users u
      LEFT JOIN charging_sessions cs ON cs.user_id = u.id AND cs.start_time >= @start AND cs.start_time <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalUsers': 0,
        'newUsers': 0,
        'usersWithSessions': 0,
        'avgSpending': 0.0,
      };
    }

    final row = result.first;
    return {
      'totalUsers': row[0] as int? ?? 0,
      'newUsers': row[1] as int? ?? 0,
      'usersWithSessions': row[2] as int? ?? 0,
      'avgSpending': (row[3] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get station stats - estadísticas de estaciones
  Future<Map<String, dynamic>> getStationStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT s.id) as total_stations,
        COUNT(DISTINCT CASE WHEN s.status = 'available' THEN s.id END) as available,
        COUNT(DISTINCT CASE WHEN s.status = 'full' THEN s.id END) as full,
        COUNT(DISTINCT CASE WHEN s.status = 'maintenance' THEN s.id END) as maintenance,
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(AVG(s.available_spots * 1.0 / NULLIF(s.total_spots, 0)), 0) as avg_availability
      FROM stations s
      LEFT JOIN charging_sessions cs ON cs.station_id = s.id AND cs.start_time >= @start AND cs.start_time <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalStations': 0,
        'available': 0,
        'full': 0,
        'maintenance': 0,
        'totalSessions': 0,
        'avgAvailability': 0.0,
      };
    }

    final row = result.first;
    return {
      'totalStations': row[0] as int? ?? 0,
      'available': row[1] as int? ?? 0,
      'full': row[2] as int? ?? 0,
      'maintenance': row[3] as int? ?? 0,
      'totalSessions': row[4] as int? ?? 0,
      'avgAvailability': (row[5] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get session stats - estadísticas de sesiones
  Future<Map<String, dynamic>> getSessionStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(*) as total_sessions,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed,
        COUNT(CASE WHEN status = 'active' THEN 1 END) as active,
        COUNT(CASE WHEN status = 'interrupted' THEN 1 END) as interrupted,
        COUNT(CASE WHEN status = 'failed' THEN 1 END) as failed,
        COALESCE(SUM(energy_delivered), 0) as total_energy,
        COALESCE(AVG(duration), 0) as avg_duration
      FROM charging_sessions
      WHERE start_time >= @start AND start_time <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalSessions': 0,
        'completed': 0,
        'active': 0,
        'interrupted': 0,
        'failed': 0,
        'totalEnergy': 0.0,
        'avgDuration': 0.0,
      };
    }

    final row = result.first;
    return {
      'totalSessions': row[0] as int? ?? 0,
      'completed': row[1] as int? ?? 0,
      'active': row[2] as int? ?? 0,
      'interrupted': row[3] as int? ?? 0,
      'failed': row[4] as int? ?? 0,
      'totalEnergy': (row[5] as num?)?.toDouble() ?? 0.0,
      'avgDuration': (row[6] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get payment stats - estadísticas de pagos
  Future<Map<String, dynamic>> getPaymentStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(*) as total_payments,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'failed' THEN 1 END) as failed,
        COALESCE(SUM(amount), 0) as total_amount,
        COALESCE(AVG(amount), 0) as avg_amount
      FROM payments
      WHERE created_at >= @start AND created_at <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalPayments': 0,
        'completed': 0,
        'pending': 0,
        'failed': 0,
        'totalAmount': 0.0,
        'avgAmount': 0.0,
      };
    }

    final row = result.first;
    return {
      'totalPayments': row[0] as int? ?? 0,
      'completed': row[1] as int? ?? 0,
      'pending': row[2] as int? ?? 0,
      'failed': row[3] as int? ?? 0,
      'totalAmount': (row[4] as num?)?.toDouble() ?? 0.0,
      'avgAmount': (row[5] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get revenue stats - estadísticas de ingresos
  Future<Map<String, dynamic>> getRevenueStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COALESCE(SUM(cost), 0) as total_revenue,
        COALESCE(SUM(energy_delivered), 0) as total_energy,
        COUNT(*) as total_sessions,
        COALESCE(AVG(cost), 0) as avg_per_session
      FROM charging_sessions
      WHERE status = 'completed' AND start_time >= @start AND start_time <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'totalRevenue': 0.0,
        'totalEnergy': 0.0,
        'totalSessions': 0,
        'avgPerSession': 0.0,
      };
    }

    final row = result.first;
    return {
      'totalRevenue': (row[0] as num?)?.toDouble() ?? 0.0,
      'totalEnergy': (row[1] as num?)?.toDouble() ?? 0.0,
      'totalSessions': row[2] as int? ?? 0,
      'avgPerSession': (row[3] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Get dashboard data - datos para el dashboard
  Future<Map<String, dynamic>> getDashboardData([String period = '30d']) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfMonth = DateTime(now.year, now.month, 1);

    final dailyStats = await _db.query('''
      SELECT
        COUNT(*) as sessions,
        COALESCE(SUM(energy_delivered), 0) as energy,
        COALESCE(SUM(cost), 0) as revenue
      FROM charging_sessions
      WHERE start_time >= @dayStart AND status = 'completed'
    ''', substitutionValues: {'dayStart': startOfDay});

    final monthlyStats = await _db.query('''
      SELECT
        COUNT(*) as sessions,
        COALESCE(SUM(energy_delivered), 0) as energy,
        COALESCE(SUM(cost), 0) as revenue
      FROM charging_sessions
      WHERE start_time >= @monthStart AND status = 'completed'
    ''', substitutionValues: {'monthStart': startOfMonth});

    final stationCount =
        await _db.query('SELECT COUNT(*) FROM stations WHERE is_active = true');
    final userCount =
        await _db.query('SELECT COUNT(*) FROM users WHERE is_active = true');

    return {
      'daily': {
        'sessions':
            dailyStats.isNotEmpty ? dailyStats.first[0] as int? ?? 0 : 0,
        'energy': dailyStats.isNotEmpty
            ? (dailyStats.first[1] as num?)?.toDouble() ?? 0.0
            : 0.0,
        'revenue': dailyStats.isNotEmpty
            ? (dailyStats.first[2] as num?)?.toDouble() ?? 0.0
            : 0.0,
      },
      'monthly': {
        'sessions':
            monthlyStats.isNotEmpty ? monthlyStats.first[0] as int? ?? 0 : 0,
        'energy': monthlyStats.isNotEmpty
            ? (monthlyStats.first[1] as num?)?.toDouble() ?? 0.0
            : 0.0,
        'revenue': monthlyStats.isNotEmpty
            ? (monthlyStats.first[2] as num?)?.toDouble() ?? 0.0
            : 0.0,
      },
      'totalStations':
          stationCount.isNotEmpty ? stationCount.first[0] as int? ?? 0 : 0,
      'totalUsers': userCount.isNotEmpty ? userCount.first[0] as int? ?? 0 : 0,
    };
  }

  /// Get available reports - lista de reportes disponibles
  Future<List<Map<String, dynamic>>> getAvailableReports() async {
    return [
      {
        'id': 'revenue',
        'name': 'Revenue Report',
        'description': 'Revenue by period'
      },
      {
        'id': 'sessions',
        'name': 'Sessions Report',
        'description': 'Charging sessions analysis'
      },
      {
        'id': 'stations',
        'name': 'Stations Report',
        'description': 'Station performance'
      },
      {
        'id': 'users',
        'name': 'Users Report',
        'description': 'User activity report'
      },
    ];
  }

  /// Generate report - generar un reporte específico
  Future<Map<String, dynamic>> generateReport(
    String reportId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    switch (reportId) {
      case 'revenue':
        return await getRevenueStats(startDate: start, endDate: end);
      case 'sessions':
        return await getSessionStats(startDate: start, endDate: end);
      case 'stations':
        return await getStationStats(startDate: start, endDate: end);
      case 'users':
        return await getUserStats(startDate: start, endDate: end);
      default:
        return {'error': 'Unknown report type'};
    }
  }

  /// Get usage trends - tendencias de uso
  Future<List<Map<String, dynamic>>> getUsageTrends({
    String metric = 'sessions',
    String period = '30d',
    String interval = 'day',
  }) async {
    int days;
    switch (period) {
      case '7d':
        days = 7;
        break;
      case '24h':
        days = 1;
        break;
      case 'today':
        days = 1;
        break;
      case '30d':
      default:
        days = 30;
    }
    final trends = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      final result = await _db.query('''
        SELECT
          COUNT(*) as sessions,
          COALESCE(SUM(energy_delivered), 0) as energy,
          COALESCE(SUM(cost), 0) as revenue
        FROM charging_sessions
        WHERE start_time >= @start AND start_time < @end AND status = 'completed'
      ''', substitutionValues: {'start': dayStart, 'end': dayEnd});

      trends.add({
        'date': dayStart.toIso8601String().split('T')[0],
        'sessions': result.isNotEmpty ? result.first[0] as int? ?? 0 : 0,
        'energy': result.isNotEmpty
            ? (result.first[1] as num?)?.toDouble() ?? 0.0
            : 0.0,
        'revenue': result.isNotEmpty
            ? (result.first[2] as num?)?.toDouble() ?? 0.0
            : 0.0,
      });
    }

    return trends;
  }

  /// Get peak usage hours - horas de mayor uso
  Future<Map<String, int>> getPeakUsageHours({int days = 30}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final result = await _db.query('''
      SELECT
        EXTRACT(hour FROM start_time) as hour,
        COUNT(*) as sessions
      FROM charging_sessions
      WHERE start_time >= @start_date
      GROUP BY EXTRACT(hour FROM start_time)
      ORDER BY hour
    ''', substitutionValues: {'start_date': startDate});

    final hours = <String, int>{};
    for (int i = 0; i < 24; i++) {
      hours[i.toString()] = 0;
    }

    for (final row in result) {
      final hour = (row[0] as num).toInt();
      final count = row[1] as int;
      hours[hour.toString()] = count;
    }

    return hours;
  }

  // ============================================
  // MÉTODOS EXISTENTES (YA IMPLEMENTADOS)
  // ============================================

  /// Get station analytics
  Future<StationAnalytics> getStationAnalytics(
    String stationId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final now = startDate ?? DateTime.now();
    final date = endDate ?? now;
    final startDateParsed = DateTime(now.year, now.month, now.day);
    final endDateParsed =
        DateTime(date.year, date.month, date.day).add(const Duration(days: 1));

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_consumed), 0) as total_energy,
        COALESCE(SUM(cs.cost), 0) as total_revenue,
        COUNT(DISTINCT cs.user_id) as total_users,
        COALESCE(AVG(EXTRACT(EPOCH FROM (cs.end_time - cs.start_time))/60), 0) as avg_duration,
        COALESCE(AVG(cs.energy_consumed), 0) as avg_energy_per_session,
        COUNT(DISTINCT r.id) as total_reservations,
        COUNT(DISTINCT CASE WHEN r.status = 'cancelled' THEN r.id END) as cancelled_reservations,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 0 THEN cs.id END) as hour_0,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 1 THEN cs.id END) as hour_1,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 2 THEN cs.id END) as hour_2,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 3 THEN cs.id END) as hour_3,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 4 THEN cs.id END) as hour_4,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 5 THEN cs.id END) as hour_5,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 6 THEN cs.id END) as hour_6,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 7 THEN cs.id END) as hour_7,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 8 THEN cs.id END) as hour_8,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 9 THEN cs.id END) as hour_9,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 10 THEN cs.id END) as hour_10,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 11 THEN cs.id END) as hour_11,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 12 THEN cs.id END) as hour_12,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 13 THEN cs.id END) as hour_13,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 14 THEN cs.id END) as hour_14,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 15 THEN cs.id END) as hour_15,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 16 THEN cs.id END) as hour_16,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 17 THEN cs.id END) as hour_17,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 18 THEN cs.id END) as hour_18,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 19 THEN cs.id END) as hour_19,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 20 THEN cs.id END) as hour_20,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 21 THEN cs.id END) as hour_21,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 22 THEN cs.id END) as hour_22,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 23 THEN cs.id END) as hour_23
      FROM charging_sessions cs
      LEFT JOIN reservations r ON cs.reservation_id = r.id
      WHERE cs.station_id = @station_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
    ''', substitutionValues: {
      'station_id': stationId,
      'start_date': startDate,
      'end_date': endDate,
    });

    if (result.isEmpty) {
      return StationAnalytics(
        stationId: stationId,
        date: date,
        totalSessions: 0,
        totalEnergy: 0.0,
        totalRevenue: 0.0,
        totalUsers: 0,
        averageSessionDuration: 0.0,
        averageEnergyPerSession: 0.0,
        connectorUsage: {},
        revenueByConnector: {},
        peakHour: 0,
        uptimePercentage: 100.0,
        totalReservations: 0,
        cancelledReservations: 0,
        cancellationRate: 0.0,
      );
    }

    final row = result.first;
    final hourlyUsage = <int>[];
    for (int i = 0; i < 24; i++) {
      hourlyUsage.add(row[9 + i] as int);
    }

    final peakHour =
        hourlyUsage.indexOf(hourlyUsage.reduce((a, b) => a > b ? a : b));

    // Get connector usage breakdown
    final connectorUsage =
        await _getConnectorUsage(stationId, startDateParsed, endDateParsed);
    final revenueByConnector =
        await _getRevenueByConnector(stationId, startDateParsed, endDateParsed);

    final totalReservations = row[7] as int;
    final cancelledReservations = row[8] as int;
    final cancellationRate =
        totalReservations > 0 ? cancelledReservations / totalReservations : 0.0;

    return StationAnalytics(
      stationId: stationId,
      date: now,
      totalSessions: row[0] as int,
      totalEnergy: (row[1] as num).toDouble(),
      totalRevenue: (row[2] as num).toDouble(),
      totalUsers: row[3] as int,
      averageSessionDuration: (row[4] as num).toDouble(),
      averageEnergyPerSession: (row[5] as num).toDouble(),
      connectorUsage: connectorUsage,
      revenueByConnector: revenueByConnector,
      peakHour: peakHour,
      uptimePercentage: 100.0, // TODO: Calculate actual uptime
      totalReservations: totalReservations,
      cancelledReservations: cancelledReservations,
      cancellationRate: cancellationRate,
    );
  }

  /// Get analytics for specific user
  Future<UserAnalytics> getUserAnalytics(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final now = startDate ?? DateTime.now();
    final date = endDate ?? now;
    final startDateParsed = DateTime(now.year, now.month, now.day);
    final endDateParsed =
        DateTime(date.year, date.month, date.day).add(const Duration(days: 1));

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_consumed), 0) as total_energy,
        COALESCE(SUM(cs.cost), 0) as total_spent,
        COALESCE(AVG(cs.cost), 0) as avg_cost_per_session,
        COALESCE(AVG(cs.energy_consumed), 0) as avg_energy_per_session,
        COUNT(DISTINCT r.id) as total_reservations,
        COUNT(DISTINCT CASE WHEN r.status = 'cancelled' THEN r.id END) as cancelled_reservations,
        COUNT(DISTINCT CASE WHEN cs.station_id = (SELECT station_id FROM charging_sessions WHERE user_id = @user_id ORDER BY start_time DESC LIMIT 1) THEN cs.id END) as favorite_station_sessions,
        ROUND(AVG(EXTRACT(EPOCH FROM (cs.end_time - cs.start_time))/60)) as avg_rating
      FROM charging_sessions cs
      LEFT JOIN reservations r ON cs.reservation_id = r.id
      WHERE cs.user_id = @user_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
    ''', substitutionValues: {
      'user_id': userId,
      'start_date': startDateParsed,
      'end_date': endDateParsed,
    });

    final stationVisits =
        await _getUserStationVisits(userId, startDateParsed, endDateParsed);
    final spendingByStation =
        await _getUserSpendingByStation(userId, startDateParsed, endDateParsed);
    final favoriteConnectorType = await _getUserFavoriteConnectorType(
        userId, startDateParsed, endDateParsed);

    if (result.isEmpty) {
      return UserAnalytics(
        userId: userId,
        date: now,
        totalSessions: 0,
        totalEnergy: 0.0,
        totalSpent: 0.0,
        averageSessionCost: 0.0,
        averageEnergyPerSession: 0.0,
        totalReservations: 0,
        cancelledReservations: 0,
        cancellationRate: 0.0,
        stationVisits: stationVisits,
        spendingByStation: spendingByStation,
        favoriteConnectorType: favoriteConnectorType,
        averageRating: 0.0,
        totalReviews: 0,
      );
    }

    final row = result.first;
    final totalReservations = row[5] as int;
    final cancelledReservations = row[6] as int;
    final cancellationRate =
        totalReservations > 0 ? cancelledReservations / totalReservations : 0.0;

    return UserAnalytics(
      userId: userId,
      date: date,
      totalSessions: row[0] as int,
      totalEnergy: (row[1] as num).toDouble(),
      totalSpent: (row[2] as num).toDouble(),
      averageSessionCost: (row[3] as num).toDouble(),
      averageEnergyPerSession: (row[4] as num).toDouble(),
      totalReservations: totalReservations,
      cancelledReservations: cancelledReservations,
      cancellationRate: cancellationRate,
      stationVisits: stationVisits,
      spendingByStation: spendingByStation,
      favoriteConnectorType: favoriteConnectorType,
      averageRating: (row[9] as num?)?.toDouble() ?? 0.0,
      totalReviews: 0, // TODO: Implement reviews
    );
  }

  /// Get system analytics
  Future<SystemAnalytics> getSystemAnalytics(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = startDate.add(Duration(days: 1));

    final result = await _db.query('''
      SELECT
        COUNT(DISTINCT u.id) as total_users,
        COUNT(DISTINCT CASE WHEN u.last_login >= @start_date THEN u.id END) as active_users,
        COUNT(DISTINCT s.id) as total_stations,
        COUNT(DISTINCT CASE WHEN s.status = 'active' THEN s.id END) as active_stations,
        COUNT(DISTINCT cs.id) as total_sessions,
        COALESCE(SUM(cs.energy_consumed), 0) as total_energy,
        COALESCE(SUM(cs.cost), 0) as total_revenue,
        COUNT(DISTINCT r.id) as total_reservations,
        COALESCE(AVG(EXTRACT(EPOCH FROM (cs.end_time - cs.start_time))/60), 0) as avg_session_duration,
        COALESCE(AVG(cs.cost), 0) as avg_transaction_value,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 0 THEN cs.id END) as hour_0,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 1 THEN cs.id END) as hour_1,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 2 THEN cs.id END) as hour_2,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 3 THEN cs.id END) as hour_3,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 4 THEN cs.id END) as hour_4,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 5 THEN cs.id END) as hour_5,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 6 THEN cs.id END) as hour_6,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 7 THEN cs.id END) as hour_7,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 8 THEN cs.id END) as hour_8,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 9 THEN cs.id END) as hour_9,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 10 THEN cs.id END) as hour_10,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 11 THEN cs.id END) as hour_11,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 12 THEN cs.id END) as hour_12,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 13 THEN cs.id END) as hour_13,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 14 THEN cs.id END) as hour_14,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 15 THEN cs.id END) as hour_15,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 16 THEN cs.id END) as hour_16,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 17 THEN cs.id END) as hour_17,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 18 THEN cs.id END) as hour_18,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 19 THEN cs.id END) as hour_19,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 20 THEN cs.id END) as hour_20,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 21 THEN cs.id END) as hour_21,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 22 THEN cs.id END) as hour_22,
        COUNT(DISTINCT CASE WHEN EXTRACT(hour FROM cs.start_time) = 23 THEN cs.id END) as hour_23,
        COUNT(DISTINCT st.id) as total_support_tickets,
        COUNT(DISTINCT CASE WHEN st.status = 'resolved' THEN st.id END) as resolved_support_tickets
      FROM users u
      CROSS JOIN (SELECT 1) dummy
      LEFT JOIN stations s ON true
      LEFT JOIN charging_sessions cs ON cs.start_time >= @start_date AND cs.start_time < @end_date AND cs.status = 'completed'
      LEFT JOIN reservations r ON r.created_at >= @start_date AND r.created_at < @end_date
      LEFT JOIN support_tickets st ON st.created_at >= @start_date AND st.created_at < @end_date
    ''', substitutionValues: {
      'start_date': startDate,
      'end_date': endDate,
    });

    final revenueByPaymentMethod =
        await _getRevenueByPaymentMethod(startDate, endDate);
    final usersByRegion = await _getUsersByRegion();

    if (result.isEmpty) {
      return SystemAnalytics(
        date: date,
        totalUsers: 0,
        activeUsers: 0,
        totalStations: 0,
        activeStations: 0,
        totalSessions: 0,
        totalEnergy: 0.0,
        totalRevenue: 0.0,
        totalReservations: 0,
        averageSessionDuration: 0.0,
        averageRevenuePerUser: 0.0,
        sessionsByHour: {},
        revenueByPaymentMethod: revenueByPaymentMethod,
        usersByRegion: usersByRegion,
        systemUptime: 100.0,
        totalSupportTickets: 0,
        resolvedSupportTickets: 0,
      );
    }

    final row = result.first;
    final hourlySessions = <String, int>{};
    for (int i = 0; i < 24; i++) {
      hourlySessions[i.toString()] = row[11 + i] as int;
    }

    final totalUsers = row[0] as int;
    final totalRevenue = (row[6] as num).toDouble();
    final averageRevenuePerUser =
        totalUsers > 0 ? totalRevenue / totalUsers : 0.0;

    return SystemAnalytics(
      date: date,
      totalUsers: totalUsers,
      activeUsers: row[1] as int,
      totalStations: row[2] as int,
      activeStations: row[3] as int,
      totalSessions: row[4] as int,
      totalEnergy: (row[5] as num).toDouble(),
      totalRevenue: totalRevenue,
      totalReservations: row[7] as int,
      averageSessionDuration: (row[8] as num).toDouble(),
      averageRevenuePerUser: averageRevenuePerUser,
      sessionsByHour: hourlySessions,
      revenueByPaymentMethod: revenueByPaymentMethod,
      usersByRegion: usersByRegion,
      systemUptime: 100.0, // TODO: Calculate actual uptime
      totalSupportTickets: row[35] as int,
      resolvedSupportTickets: row[36] as int,
    );
  }

  /// Get revenue analytics
  Future<RevenueAnalytics> getRevenueAnalytics(AnalyticsQuery query) async {
    final result = await _db.query('''
      SELECT
        SUM(CASE WHEN cs.status = 'completed' THEN cs.cost ELSE 0 END) as session_revenue,
        SUM(CASE WHEN r.status = 'confirmed' THEN r.estimated_cost ELSE 0 END) as reservation_revenue,
        SUM(CASE WHEN p.status = 'completed' THEN p.amount ELSE 0 END) as total_revenue,
        COUNT(DISTINCT p.id) as total_transactions,
        SUM(CASE WHEN p.status = 'refunded' THEN p.amount ELSE 0 END) as refund_amount,
        COUNT(CASE WHEN p.status = 'refunded' THEN 1 END) as refund_count
      FROM charging_sessions cs
      FULL OUTER JOIN reservations r ON true
      FULL OUTER JOIN payments p ON true
      WHERE (cs.start_time >= @start_date AND cs.start_time < @end_date)
         OR (r.created_at >= @start_date AND r.created_at < @end_date)
         OR (p.created_at >= @start_date AND p.created_at < @end_date)
    ''', substitutionValues: {
      'start_date': query.startDate,
      'end_date': query.endDate,
    });

    final revenueByStation =
        await _getRevenueByStation(query.startDate, query.endDate);
    final revenueByPaymentMethod =
        await _getRevenueByPaymentMethod(query.startDate, query.endDate);
    final revenueByUserType =
        await _getRevenueByUserType(query.startDate, query.endDate);

    if (result.isEmpty) {
      return RevenueAnalytics(
        period: query.startDate,
        periodType: query.period.value,
        totalRevenue: 0.0,
        sessionRevenue: 0.0,
        reservationRevenue: 0.0,
        subscriptionRevenue: 0.0,
        revenueByStation: revenueByStation,
        revenueByPaymentMethod: revenueByPaymentMethod,
        revenueByUserType: revenueByUserType,
        averageTransactionValue: 0.0,
        totalTransactions: 0,
        refundAmount: 0.0,
        refundCount: 0,
      );
    }

    final row = result.first;
    final totalRevenue = (row[2] as num?)?.toDouble() ?? 0.0;
    final totalTransactions = row[3] as int;
    final averageTransactionValue =
        totalTransactions > 0 ? totalRevenue / totalTransactions : 0.0;

    return RevenueAnalytics(
      period: query.startDate,
      periodType: query.period.value,
      totalRevenue: totalRevenue,
      sessionRevenue: (row[0] as num?)?.toDouble() ?? 0.0,
      reservationRevenue: (row[1] as num?)?.toDouble() ?? 0.0,
      subscriptionRevenue: 0.0, // TODO: Implement subscriptions
      revenueByStation: revenueByStation,
      revenueByPaymentMethod: revenueByPaymentMethod,
      revenueByUserType: revenueByUserType,
      averageTransactionValue: averageTransactionValue,
      totalTransactions: totalTransactions,
      refundAmount: (row[4] as num?)?.toDouble() ?? 0.0,
      refundCount: row[5] as int,
    );
  }

  Future<Map<String, int>> _getConnectorUsage(
      String stationId, DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT c.type, COUNT(cs.id) as usage_count
      FROM charging_sessions cs
      JOIN connectors c ON cs.connector_id = c.id
      WHERE cs.station_id = @station_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY c.type
    ''', substitutionValues: {
      'station_id': stationId,
      'start_date': startDate,
      'end_date': endDate,
    });

    final usage = <String, int>{};
    for (final row in result) {
      usage[row[0] as String] = row[1] as int;
    }

    return usage;
  }

  Future<Map<String, double>> _getRevenueByConnector(
      String stationId, DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT c.type, COALESCE(SUM(cs.cost), 0) as revenue
      FROM charging_sessions cs
      JOIN connectors c ON cs.connector_id = c.id
      WHERE cs.station_id = @station_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY c.type
    ''', substitutionValues: {
      'station_id': stationId,
      'start_date': startDate,
      'end_date': endDate,
    });

    final revenue = <String, double>{};
    for (final row in result) {
      revenue[row[0] as String] = (row[1] as num).toDouble();
    }

    return revenue;
  }

  Future<Map<String, int>> _getUserStationVisits(
      String userId, DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT s.name, COUNT(cs.id) as visit_count
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      WHERE cs.user_id = @user_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY s.id, s.name
    ''', substitutionValues: {
      'user_id': userId,
      'start_date': startDate,
      'end_date': endDate,
    });

    final visits = <String, int>{};
    for (final row in result) {
      visits[row[0] as String] = row[1] as int;
    }

    return visits;
  }

  Future<Map<String, double>> _getUserSpendingByStation(
      String userId, DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT s.name, COALESCE(SUM(cs.cost), 0) as spending
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      WHERE cs.user_id = @user_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY s.id, s.name
    ''', substitutionValues: {
      'user_id': userId,
      'start_date': startDate,
      'end_date': endDate,
    });

    final spending = <String, double>{};
    for (final row in result) {
      spending[row[0] as String] = (row[1] as num).toDouble();
    }

    return spending;
  }

  Future<int> _getUserFavoriteConnectorType(
      String userId, DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT c.power_kw, COUNT(cs.id) as usage_count
      FROM charging_sessions cs
      JOIN connectors c ON cs.connector_id = c.id
      WHERE cs.user_id = @user_id
      AND cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY c.power_kw
      ORDER BY usage_count DESC
      LIMIT 1
    ''', substitutionValues: {
      'user_id': userId,
      'start_date': startDate,
      'end_date': endDate,
    });

    if (result.isEmpty) {
      return 22; // Default to 22kW
    }

    return (result.first[0] as num).toInt();
  }

  Future<Map<String, double>> _getRevenueByPaymentMethod(
      DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT p.payment_provider, COALESCE(SUM(p.amount), 0) as revenue
      FROM payments p
      WHERE p.created_at >= @start_date
      AND p.created_at < @end_date
      AND p.status = 'completed'
      GROUP BY p.payment_provider
    ''', substitutionValues: {
      'start_date': startDate,
      'end_date': endDate,
    });

    final revenue = <String, double>{};
    for (final row in result) {
      revenue[row[0] as String? ?? 'unknown'] = (row[1] as num).toDouble();
    }

    return revenue;
  }

  Future<Map<String, int>> _getUsersByRegion() async {
    final result = await _db.query('''
      SELECT
        CASE
          WHEN latitude >= 23.0 AND latitude <= 23.2 THEN 'Havana'
          WHEN latitude >= 20.0 AND latitude <= 23.0 THEN 'Western'
          WHEN latitude >= 19.8 AND latitude <= 22.5 THEN 'Central'
          ELSE 'Eastern'
        END as region,
        COUNT(*) as user_count
      FROM users
      WHERE latitude IS NOT NULL
      GROUP BY region
    ''');

    final usersByRegion = <String, int>{};
    for (final row in result) {
      usersByRegion[row[0] as String] = row[1] as int;
    }

    return usersByRegion;
  }

  Future<Map<String, double>> _getRevenueByStation(
      DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT s.name, COALESCE(SUM(cs.cost), 0) as revenue
      FROM charging_sessions cs
      JOIN stations s ON cs.station_id = s.id
      WHERE cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY s.id, s.name
    ''', substitutionValues: {
      'start_date': startDate,
      'end_date': endDate,
    });

    final revenue = <String, double>{};
    for (final row in result) {
      revenue[row[0] as String] = (row[1] as num).toDouble();
    }

    return revenue;
  }

  Future<Map<String, double>> _getRevenueByUserType(
      DateTime startDate, DateTime endDate) async {
    final result = await _db.query('''
      SELECT u.role, COALESCE(SUM(cs.cost), 0) as revenue
      FROM charging_sessions cs
      JOIN users u ON cs.user_id = u.id
      WHERE cs.start_time >= @start_date
      AND cs.start_time < @end_date
      AND cs.status = 'completed'
      GROUP BY u.role
    ''', substitutionValues: {
      'start_date': startDate,
      'end_date': endDate,
    });

    final revenue = <String, double>{};
    for (final row in result) {
      revenue[row[0] as String] = (row[1] as num).toDouble();
    }

    return revenue;
  }
}
