import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/failures/station_failures.dart';

abstract class StationsRepository {
  Future<bool> checkStationOperational(String stationId);
  Future<Either<StationFailure, StationReservationModel>> reserveStation(String stationId);
  Future<Either<StationFailure, List<Station>>> getAvailableStations();
  Future<Either<StationFailure, Station>> getStationById(String stationId);
} 
