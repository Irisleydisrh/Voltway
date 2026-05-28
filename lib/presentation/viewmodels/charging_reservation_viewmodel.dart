import 'package:dartz/dartz.dart';
import 'package:voltway/domain/repositories/reservations_repository.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/failures/reservation_failures.dart';
import 'package:voltway/domain/entities/reservation_model.dart';

class ChargingReservationController {
  final ReservationsRepository reservationsRepository;
  final AuthRepository authRepository;

  ChargingReservationController({
    required this.reservationsRepository,
    required this.authRepository,
  });

  Future<Either<ReservationFailure, ReservationModel>> makeChargingReservation({
    required String stationId,
    required DateTime dateTime,
  }) async {
    if (await authRepository.isUserLoggedIn() == false) {
      return Left(const ReservationFailure.unauthorized());
    }

    final isAvailable = await reservationsRepository.checkStationAvailability(stationId);
    if (!isAvailable) {
      return Left(const ReservationFailure.stationNotAvailable());
    }

    try {
      final reservation = await reservationsRepository.createReservation(stationId, dateTime);
      return Right(reservation);
    } catch (e) {
      return Left(ReservationFailure.serverError('Error al crear la reserva: ${e.toString()}'));
    }
  }
} 
