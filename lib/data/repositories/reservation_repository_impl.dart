import 'package:dartz/dartz.dart';
import 'package:voltway/domain/failures/reservation_failures.dart';
import '../datasources/postgres_datasource.dart';
import 'package:voltway/domain/repositories/reservation_repository.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  final PostgresDatasource _datasource;

  ReservationRepositoryImpl({required PostgresDatasource datasource})
      : _datasource = datasource;

  @override
  Future<Either<ReservationFailure, void>> createReservation(
      Map<String, dynamic> reservationData) async {
    try {
      await _datasource.query(
        'INSERT INTO reservations (user_id, station_id, start_time, duration, status) '
        'VALUES (@user_id, @station_id, @start_time, @duration, @status)',
        substitutionValues: {
          'user_id': reservationData['userId'] ?? reservationData['user_id'],
          'station_id':
              reservationData['stationId'] ?? reservationData['station_id'],
          'start_time':
              reservationData['startTime'] ?? reservationData['start_time'],
          'duration': reservationData['duration'],
          'status': reservationData['status'] ?? 'active',
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(ReservationFailure.serverError(e.toString()));
    }
  }

  @override
  Future<bool> checkAvailability({
    required String stationId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    try {
      final endTime = startTime.add(Duration(minutes: durationMinutes));

      final results = await _datasource.query(
        'SELECT * FROM reservations WHERE station_id = @stationId AND status = @status',
        substitutionValues: {'stationId': stationId, 'status': 'active'},
      );

      for (final row in results) {
        final data = row.toColumnMap();
        final resStart = DateTime.parse(data['start_time'].toString());
        final resDuration = data['duration'] as int;
        final resEnd = resStart.add(Duration(minutes: resDuration));

        if (startTime.isBefore(resEnd) && endTime.isAfter(resStart)) {
          return false;
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<Either<ReservationFailure, List<Map<String, dynamic>>>>
      getUserReservations(String userId) async {
    try {
      final results = await _datasource.query(
        'SELECT r.*, s.name as station_name FROM reservations r '
        'JOIN stations s ON r.station_id = s.id '
        'WHERE r.user_id = @userId ORDER BY r.start_time DESC',
        substitutionValues: {'userId': userId},
      );
      return Right(results.map((r) => r.toColumnMap()).toList());
    } catch (e) {
      return Left(ReservationFailure.serverError(e.toString()));
    }
  }
}
