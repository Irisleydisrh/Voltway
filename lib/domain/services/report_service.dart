import 'package:voltway/data/datasources/postgres_datasource.dart';
import 'package:voltway/injection_container.dart';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';

class ReportService {
  static final ReportService _instance = ReportService._internal();
  factory ReportService() => _instance;
  ReportService._internal();

  final PostgresDatasource _datasource = getIt<PostgresDatasource>();

  // Tipos de reportes
  static const String _stationStatusReport = 'station_status';
  static const String _usageReport = 'usage';
  static const String _ratingReport = 'ratings';

  // Generar reporte de estado de estaciones
  Future<Map<String, dynamic>> generateStationStatusReport({
    required DateTime startDate,
    required DateTime endDate,
    String? stationId,
  }) async {
    try {
      String sql = '''
        SELECT
          id,
          name,
          ST_Y(location::geometry) as latitude,
          ST_X(location::geometry) as longitude,
          total_spots,
          available_spots,
          status,
          address,
          operator_id,
          created_at,
          updated_at
        FROM stations
        WHERE is_active = true
      ''';
      Map<String, dynamic> substitutionValues = {};

      if (stationId != null) {
        sql += ' AND id = @stationId';
        substitutionValues['stationId'] = stationId;
      }

      final results =
          await _datasource.query(sql, substitutionValues: substitutionValues);

      final Map<String, dynamic> report = {
        'total_stations': results.length,
        'active_stations': 0,
        'inactive_stations': 0,
        'maintenance_stations': 0,
        'stations_details': <Map<String, dynamic>>[],
      };

      for (var row in results) {
        final data = row.toColumnMap();
        final status = data['status'] as String?;

        switch (status) {
          case 'active':
            report['active_stations'] = (report['active_stations'] ?? 0) + 1;
            break;
          case 'inactive':
            report['inactive_stations'] =
                (report['inactive_stations'] ?? 0) + 1;
            break;
          case 'maintenance':
            report['maintenance_stations'] =
                (report['maintenance_stations'] ?? 0) + 1;
            break;
          default:
            break;
        }

        report['stations_details']?.add({
          'id': data['id'],
          'name': data['name'],
          'status': status ?? 'unknown',
          'last_update': data['last_update'],
          'location': data['location'],
        });
      }

      return report;
    } catch (e) {
      throw Exception('Error generando reporte de estado: $e');
    }
  }

  // Generar reporte de uso
  Future<Map<String, dynamic>> generateUsageReport({
    required DateTime startDate,
    required DateTime endDate,
    String? stationId,
  }) async {
    try {
      String sql = 'SELECT * FROM charging_sessions '
          'WHERE start_time >= @startDate AND start_time <= @endDate';
      Map<String, dynamic> substitutionValues = {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };

      if (stationId != null) {
        sql += ' AND station_id = @stationId';
        substitutionValues['stationId'] = stationId;
      }

      final results =
          await _datasource.query(sql, substitutionValues: substitutionValues);

      final Map<String, dynamic> report = {
        'total_sessions': results.length,
        'total_energy': 0.0,
        'total_duration': 0,
        'average_duration': 0,
        'sessions_by_hour': <String, int>{},
        'sessions_details': <Map<String, dynamic>>[],
      };

      for (var row in results) {
        final data = row.toColumnMap();
        final duration = data['duration'] as int?;
        final energy = (data['energy'] as num?)?.toDouble();

        report['total_energy'] =
            (report['total_energy'] ?? 0.0) + (energy ?? 0.0);
        report['total_duration'] =
            (report['total_duration'] ?? 0) + (duration ?? 0);

        final timestamp = data['start_time'] as DateTime?;
        if (timestamp != null) {
          final hour = DateFormat('HH:00').format(timestamp);
          report['sessions_by_hour'][hour] =
              (report['sessions_by_hour'][hour] ?? 0) + 1;
        }

        report['sessions_details']?.add({
          'id': data['id'],
          'stationId': data['station_id'],
          'userId': data['user_id'],
          'startTime': timestamp?.toIso8601String(),
          'duration': duration ?? 0,
          'energy': energy ?? 0.0,
        });
      }

      if (results.isNotEmpty && ((report['total_duration'] as num?) ?? 0) > 0) {
        report['average_duration'] =
            (report['total_duration'] as num? ?? 0) ~/ results.length;
      }

      return report;
    } catch (e) {
      throw Exception('Error generando reporte de uso: $e');
    }
  }

  // Generar reporte de calificaciones
  Future<Map<String, dynamic>> generateRatingReport({
    required DateTime startDate,
    required DateTime endDate,
    String? stationId,
  }) async {
    try {
      String sql = 'SELECT * FROM ratings '
          'WHERE timestamp >= @startDate AND timestamp <= @endDate';
      Map<String, dynamic> substitutionValues = {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };

      if (stationId != null) {
        sql += ' AND station_id = @stationId';
        substitutionValues['stationId'] = stationId;
      }

      final results =
          await _datasource.query(sql, substitutionValues: substitutionValues);

      final Map<String, dynamic> report = {
        'total_ratings': results.length,
        'average_rating': 0.0,
        'rating_distribution': <int, int>{},
        'ratings_details': <Map<String, dynamic>>[],
      };

      double totalRating = 0;
      for (var row in results) {
        final data = row.toColumnMap();
        final score = data['score'] as int?;

        if (score != null) {
          totalRating += score;
          report['rating_distribution'][score] =
              (report['rating_distribution'][score] ?? 0) + 1;
        }

        report['ratings_details']?.add({
          'id': data['id'],
          'stationId': data['station_id'],
          'userId': data['user_id'],
          'score': score ?? 0,
          'comment': data['comment'],
          'timestamp': data['timestamp'],
        });
      }

      if (results.isNotEmpty && totalRating > 0) {
        report['average_rating'] = totalRating / results.length;
      }

      return report;
    } catch (e) {
      throw Exception('Error generando reporte de calificaciones: $e');
    }
  }

  // Exportar reporte a CSV
  Future<String> exportReportToCSV(
      Map<String, dynamic> report, String reportType) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          '${reportType}_report_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${directory.path}/$fileName');

      List<List<dynamic>> rows = [];

      // Agregar encabezados
      switch (reportType) {
        case _stationStatusReport:
          rows.add(
              ['ID', 'Nombre', 'Estado', 'Última Actualización', 'Ubicación']);
          for (var station in (report['stations_details'] as List)) {
            rows.add([
              station['id'],
              station['name'],
              station['status'],
              station['last_update'],
              station['location'],
            ]);
          }
          break;

        case _usageReport:
          rows.add(
              ['ID', 'Estación', 'Usuario', 'Inicio', 'Duración', 'Energía']);
          for (var session in (report['sessions_details'] as List)) {
            rows.add([
              session['id'],
              session['stationId'],
              session['userId'],
              session['startTime'],
              session['duration'],
              session['energy'],
            ]);
          }
          break;

        case _ratingReport:
          rows.add([
            'ID',
            'Estación',
            'Usuario',
            'Calificación',
            'Comentario',
            'Fecha'
          ]);
          for (var rating in (report['ratings_details'] as List)) {
            rows.add([
              rating['id'],
              rating['stationId'],
              rating['userId'],
              rating['score'],
              rating['comment'],
              rating['timestamp'],
            ]);
          }
          break;
      }

      final csv = const ListToCsvConverter().convert(rows);
      await file.writeAsString(csv);

      return file.path;
    } catch (e) {
      throw Exception('Error exportando reporte a CSV: $e');
    }
  }

  // Enviar reporte por correo
  Future<void> sendReportByEmail(String reportPath, String email) async {
    // Implementar envío de correo con el reporte adjunto
  }

  // Programar generación de reportes
  Future<void> scheduleReportGeneration({
    required String reportType,
    required DateTime startDate,
    required DateTime endDate,
    String? stationId,
    String? email,
  }) async {
    // Implementar programación de generación de reportes
  }
}
