import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/repositories/stations_repository.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/failures/station_failures.dart';

class StationReservationController {
  final StationsRepository stationsRepository;
  final AuthRepository authRepository;

  StationReservationController({
    required this.stationsRepository,
    required this.authRepository,
  });

  Future<Either<StationFailure, StationReservationModel>> reserveStation(String stationId) async {
    if (!(await authRepository.isUserLoggedIn())) {
      return const Left(StationFailure.unauthorized());
    }

    final isOperational = await stationsRepository.checkStationOperational(stationId);
    if (!isOperational) {
      return const Left(StationFailure.stationOffline());
    }

    try {
      final reservation = await stationsRepository.reserveStation(stationId);
      return reservation;
    } catch (e) {
      return const Left(StationFailure.serverError());
    }
  }
} 
