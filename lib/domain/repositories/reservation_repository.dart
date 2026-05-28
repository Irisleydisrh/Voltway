import 'package:dartz/dartz.dart';
import 'package:voltway/domain/failures/reservation_failures.dart';

abstract class ReservationRepository {
  Future<Either<ReservationFailure, void>> createReservation(
      Map<String, dynamic> reservationData);
  Future<bool> checkAvailability({
    required String stationId,
    required DateTime startTime,
    required int durationMinutes,
  });
  Future<Either<ReservationFailure, List<Map<String, dynamic>>>>
      getUserReservations(String userId);
}
