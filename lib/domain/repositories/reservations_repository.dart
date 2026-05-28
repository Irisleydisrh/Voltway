import 'package:voltway/domain/entities/reservation_model.dart';

abstract class ReservationsRepository {
  Future<bool> checkStationAvailability(String stationId);
  Future<bool> checkTimeSlotAvailability(String stationId, DateTime dateTime);
  Future<ReservationModel> createReservation(String stationId, DateTime dateTime);
  Future<List<ReservationModel>> getUserReservations();
  Future<bool> cancelReservation(String reservationId);
  Future<void> updateReservation(ReservationModel reservation);
} 
