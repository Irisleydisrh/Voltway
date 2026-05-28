import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/vehicle.dart';
import 'package:voltway/domain/entities/charging_history.dart';

abstract class VehicleRepository {
  Future<Either<String, List<Vehicle>>> getUserVehicles(String userId);
  Future<Either<String, Vehicle>> getVehicleById(String vehicleId);
  Future<Either<String, Vehicle>> createVehicle(Vehicle vehicle);
  Future<Either<String, Vehicle>> updateVehicle(Vehicle vehicle);
  Future<Either<String, void>> deleteVehicle(String vehicleId);
  Future<Either<String, List<ChargingHistory>>> getVehicleChargingHistory(String vehicleId);
  Future<Either<String, void>> addChargingHistory(String vehicleId, ChargingHistory chargingHistory);
  Future<bool> isPlateUnique(String plateNumber);
  Stream<List<Vehicle>> watchUserVehicles(String userId);
  Stream<Vehicle?> watchVehicle(String vehicleId);
}
