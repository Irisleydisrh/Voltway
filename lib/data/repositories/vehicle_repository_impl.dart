import 'package:dartz/dartz.dart';
import '../datasources/postgres_datasource.dart';
import 'package:voltway/domain/entities/vehicle.dart';
import '../../domain/entities/charging_history.dart' as history;
import 'package:voltway/domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final PostgresDatasource _datasource;

  VehicleRepositoryImpl({
    required PostgresDatasource datasource,
  }) : _datasource = datasource;

  Map<String, dynamic> _mapRowToVehicleJson(Map<String, dynamic> data) {
    return {
      'id': data['id'].toString(),
      'userId': data['user_id'].toString(),
      'name': data['name'] ?? '',
      'brand': data['brand'] ?? '',
      'model': data['model'] ?? '',
      'year': data['year'],
      'plateNumber': data['plate_number'] ?? '',
      'batteryCapacity': (data['battery_capacity'] as num?)?.toDouble() ?? 0.0,
      'maxChargingPower': (data['max_charging_power'] as num?)?.toDouble() ?? 0.0,
      'connectorType': data['connector_type'] ?? '',
      'imageUrl': data['image_url'],
      'isDefault': data['is_default'] ?? false,
      'createdAt': data['created_at']?.toString(),
      'updatedAt': data['updated_at']?.toString(),
    };
  }

  Map<String, dynamic> _mapRowToHistoryJson(Map<String, dynamic> data) {
    return {
      'id': data['id'].toString(),
      'vehicleId': data['vehicle_id'].toString(),
      'stationId': data['station_id'].toString(),
      'userId': data['user_id'].toString(),
      'startTime': data['start_time']?.toString(),
      'endTime': data['end_time']?.toString(),
      'energyConsumed': (data['energy_kwh'] as num?)?.toDouble() ?? 0.0,
      'cost': (data['cost'] as num?)?.toDouble() ?? 0.0,
      'status': data['status'] ?? '',
    };
  }

  @override
  Future<Either<String, List<Vehicle>>> getUserVehicles(String userId) async {
    try {
      final results = await _datasource.query(
        'SELECT * FROM vehicles WHERE user_id = @userId',
        substitutionValues: {'userId': userId},
      );
      return Right(results.map((r) => Vehicle.fromJson(_mapRowToVehicleJson(r.toColumnMap()))).toList());
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Vehicle>> getVehicleById(String vehicleId) async {
    try {
      final results = await _datasource.query(
        'SELECT * FROM vehicles WHERE id = @id',
        substitutionValues: {'id': vehicleId},
      );
      if (results.isEmpty) return const Left('Vehicle not found');
      return Right(Vehicle.fromJson(_mapRowToVehicleJson(results.first.toColumnMap())));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Vehicle>> createVehicle(Vehicle vehicle) async {
    try {
      await _datasource.query(
        'INSERT INTO vehicles (user_id, name, brand, model, year, plate_number, battery_capacity, max_charging_power, connector_type, image_url, is_default) '
        'VALUES (@user_id, @name, @brand, @model, @year, @plate_number, @battery_capacity, @max_charging_power, @connector_type, @image_url, @is_default)',
        substitutionValues: {
          'user_id': vehicle.userId,
          'name': vehicle.name,
          'brand': vehicle.brand,
          'model': vehicle.model,
          'year': vehicle.year,
          'plate_number': vehicle.plateNumber,
          'battery_capacity': vehicle.batteryCapacity,
          'max_charging_power': vehicle.maxChargingPower,
          'connector_type': vehicle.connectorType,
          'image_url': vehicle.imageUrl,
          'is_default': vehicle.isDefault,
        },
      );
      return Right(vehicle);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Vehicle>> updateVehicle(Vehicle vehicle) async {
    try {
      await _datasource.query(
        'UPDATE vehicles SET name = @name, brand = @brand, model = @model, year = @year, plate_number = @plate_number, '
        'battery_capacity = @battery_capacity, max_charging_power = @max_charging_power, connector_type = @connector_type, '
        'image_url = @image_url, is_default = @is_default, updated_at = @updated_at WHERE id = @id',
        substitutionValues: {
          'name': vehicle.name,
          'brand': vehicle.brand,
          'model': vehicle.model,
          'year': vehicle.year,
          'plate_number': vehicle.plateNumber,
          'battery_capacity': vehicle.batteryCapacity,
          'max_charging_power': vehicle.maxChargingPower,
          'connector_type': vehicle.connectorType,
          'image_url': vehicle.imageUrl,
          'is_default': vehicle.isDefault,
          'updated_at': DateTime.now().toIso8601String(),
          'id': vehicle.id,
        },
      );
      return Right(vehicle);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> deleteVehicle(String vehicleId) async {
    try {
      await _datasource.query(
        'DELETE FROM vehicles WHERE id = @id',
        substitutionValues: {'id': vehicleId},
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<history.ChargingHistory>>> getVehicleChargingHistory(String vehicleId) async {
    try {
      final results = await _datasource.query(
        'SELECT * FROM charging_history WHERE vehicle_id = @vehicleId ORDER BY start_time DESC',
        substitutionValues: {'vehicleId': vehicleId},
      );
      return Right(results.map((r) => history.ChargingHistory.fromJson(_mapRowToHistoryJson(r.toColumnMap()))).toList());
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> addChargingHistory(String vehicleId, history.ChargingHistory chargingHistory) async {
    try {
      await _datasource.query(
        'INSERT INTO charging_history (vehicle_id, user_id, station_id, start_time, end_time, energy_kwh, cost, status) '
        'VALUES (@vehicle_id, @user_id, @station_id, @start_time, @end_time, @energy_kwh, @cost, @status)',
        substitutionValues: {
          'vehicle_id': vehicleId,
          'user_id': chargingHistory.userId,
          'station_id': chargingHistory.stationId,
          'start_time': chargingHistory.startTime,
          'end_time': chargingHistory.endTime,
          'energy_kwh': chargingHistory.energyConsumed,
          'cost': chargingHistory.cost,
          'status': chargingHistory.status,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Stream<List<Vehicle>> watchUserVehicles(String userId) {
    return Stream.empty();
  }

  @override
  Stream<Vehicle?> watchVehicle(String vehicleId) {
    return Stream.empty();
  }

  @override
  Future<bool> isPlateUnique(String plateNumber) async {
    try {
      final results = await _datasource.query(
        'SELECT id FROM vehicles WHERE plate_number = @plateNumber',
        substitutionValues: {'plateNumber': plateNumber},
      );
      return results.isEmpty;
    } catch (e) {
      return false;
    }
  }
}
