import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/entities/location.dart';

abstract class StationRepository {
  Future<Either<String, List<Station>>> getNearbyStations(
      Location location, double radiusInKm);
  Future<Either<String, Station>> getStationById(String stationId);
  Future<Either<String, List<Station>>> searchStations(String query);
  Future<Either<String, List<Station>>> getStationsByFilters({
    List<String>? chargingTypes,
    double? minPower,
    double? maxPower,
    double? minPrice,
    double? maxPrice,
    bool? isAvailable,
    double? minRating,
  });
  Future<Either<String, Station>> createStation(Station station);
  Future<Either<String, Station>> updateStation(Station station);
  Future<Either<String, void>> deleteStation(String stationId);
  Future<Either<String, void>> updateStationAvailability(
      String stationId, bool isAvailable);
  Future<Either<String, void>> updateChargingPointStatus(
      String stationId, String chargingPointId, String status);
  Stream<List<Station>> watchNearbyStations(
      Location location, double radiusInKm);
  Stream<Station?> watchStation(String stationId);
  Future<List<Station>> findNearbyStations({
    required double latitude,
    required double longitude,
    required double radiusKm,
  });
  Future<Either<String, List<Station>>> getAllStations();
}
