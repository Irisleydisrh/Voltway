import 'package:dartz/dartz.dart';
import '../datasources/postgres_datasource.dart';
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/entities/location.dart' as domain_location;
import 'package:voltway/domain/repositories/station_repository.dart';

class StationRepositoryImpl implements StationRepository {
  final PostgresDatasource _datasource;

  StationRepositoryImpl({
    required PostgresDatasource datasource,
  }) : _datasource = datasource;

  Map<String, dynamic> _mapRowToStationJson(
      Map<String, dynamic> data, List<dynamic> chargingPoints) {
    return {
      'id': data['id'].toString(),
      'name': data['name'] ?? '',
      'description': data['description'] ?? '',
      'location': {
        'latitude': (data['latitude'] as num?)?.toDouble() ?? 0.0,
        'longitude': (data['longitude'] as num?)?.toDouble() ?? 0.0,
        'address': data['address'] ?? '',
      },
      'address': data['address'] ?? '',
      'chargingPoints': chargingPoints
          .map((cp) => {
                'id': cp['id'].toString(),
                'type': cp['connector_type'] ?? cp['type'] ?? '',
                'power': (cp['max_power_kw'] as num?)?.toDouble() ??
                    (cp['power'] as num?)?.toDouble() ??
                    0.0,
                'isAvailable': cp['status'] == 'available',
                'isFastCharging': (cp['max_power_kw'] as num? ?? 0.0) > 22.0,
                'pricePerKwh':
                    0.25, // Default price, should come from station pricing
                'currentUserId': null,
                'occupiedUntil': null,
              })
          .toList(),
      'pricing': data['pricing'] ?? {},
      'isAvailable': data['status'] == 'available' ||
          data['status'] == 'partially_occupied',
      'rating': 4.5, // Default rating, should be calculated from reviews
      'totalRatings': 10, // Default count, should be calculated from reviews
      'lastUpdated':
          data['updated_at']?.toString() ?? DateTime.now().toIso8601String(),
    };
  }

  @override
  Future<Either<String, List<Station>>> getNearbyStations(
      domain_location.Location location, double radiusInKm) async {
    try {
      // Use PostGIS to find stations within radius
      final results = await _datasource.query('''
        SELECT
          id,
          name,
          description,
          ST_Y(location::geometry) as latitude,
          ST_X(location::geometry) as longitude,
          address,
          status,
          pricing,
          updated_at
        FROM stations
        WHERE ST_DWithin(
          location,
          ST_MakePoint(@longitude, @latitude)::geography,
          @radius
        )
        AND is_active = true
        ORDER BY ST_Distance(
          location,
          ST_MakePoint(@longitude, @latitude)::geography
        )
      ''', substitutionValues: {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'radius': radiusInKm * 1000, // Convert km to meters
      });

      final stationsList = <Station>[];

      for (final row in results) {
        final data = row.toColumnMap();
        // Get charger connectors for this station
        final cpResults = await _datasource.query('''
          SELECT
            cc.id,
            ct.name as connector_type,
            cc.max_power_kw,
            cc.status
          FROM charger_connectors cc
          JOIN chargers c ON cc.charger_id = c.id
          JOIN connector_types ct ON cc.connector_type_id = ct.id
          WHERE c.station_id = @station_id
        ''', substitutionValues: {'station_id': data['id']});

        final station = Station.fromJson(_mapRowToStationJson(
            data, cpResults.map((r) => r.toColumnMap()).toList()));
        stationsList.add(station);
      }
      return Right(stationsList);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Station>> getStationById(String stationId) async {
    try {
      final results = await _datasource.query('''
        SELECT
          id,
          name,
          description,
          ST_Y(location::geometry) as latitude,
          ST_X(location::geometry) as longitude,
          address,
          status,
          pricing,
          updated_at
        FROM stations
        WHERE id = @id AND is_active = true
      ''', substitutionValues: {'id': stationId});

      if (results.isEmpty) return const Left('Station not found');

      final data = results.first.toColumnMap();
      // Get charger connectors for this station
      final cpResults = await _datasource.query('''
        SELECT
          cc.id,
          ct.name as connector_type,
          cc.max_power_kw,
          cc.status
        FROM charger_connectors cc
        JOIN chargers c ON cc.charger_id = c.id
        JOIN connector_types ct ON cc.connector_type_id = ct.id
        WHERE c.station_id = @station_id
      ''', substitutionValues: {'station_id': data['id']});

      return Right(Station.fromJson(_mapRowToStationJson(
          data, cpResults.map((r) => r.toColumnMap()).toList())));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<Station>>> searchStations(String query) async {
    try {
      final results = await _datasource.query('''
        SELECT
          id,
          name,
          description,
          ST_Y(location::geometry) as latitude,
          ST_X(location::geometry) as longitude,
          address,
          status,
          pricing,
          updated_at
        FROM stations
        WHERE (name ILIKE @query OR address ILIKE @query)
        AND is_active = true
      ''', substitutionValues: {'query': '%$query%'});

      final stationsList = <Station>[];
      for (final row in results) {
        final data = row.toColumnMap();
        // Get charger connectors for this station
        final cpResults = await _datasource.query('''
          SELECT
            cc.id,
            ct.name as connector_type,
            cc.max_power_kw,
            cc.status
          FROM charger_connectors cc
          JOIN chargers c ON cc.charger_id = c.id
          JOIN connector_types ct ON cc.connector_type_id = ct.id
          WHERE c.station_id = @station_id
        ''', substitutionValues: {'station_id': data['id']});

        stationsList.add(Station.fromJson(_mapRowToStationJson(
            data, cpResults.map((r) => r.toColumnMap()).toList())));
      }
      return Right(stationsList);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<Station>>> getStationsByFilters({
    List<String>? chargingTypes,
    double? minPower,
    double? maxPower,
    double? minPrice,
    double? maxPrice,
    bool? isAvailable,
    double? minRating,
  }) async {
    try {
      final result = await searchStations('');
      return result.map((stations) {
        return stations.where((s) {
          if (isAvailable != null && s.isAvailable != isAvailable) return false;
          if (minRating != null && s.rating < minRating) return false;
          if (chargingTypes != null && chargingTypes.isNotEmpty) {
            if (!s.chargingPoints
                .any((cp) => chargingTypes.contains(cp.type))) {
              return false;
            }
          }
          if (minPower != null &&
              !s.chargingPoints.any((cp) => cp.power >= minPower)) {
            return false;
          }
          return true;
        }).toList();
      });
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Station>> createStation(Station station) async {
    try {
      await _datasource.query('''
        INSERT INTO stations (
          name, description, location, address, status, is_active
        ) VALUES (
          @name, @description, ST_MakePoint(@longitude, @latitude)::geography,
          @address, 'available', true
        )
      ''', substitutionValues: {
        'name': station.name,
        'description': station.description,
        'latitude': station.location.latitude,
        'longitude': station.location.longitude,
        'address': station.address,
      });
      return Right(station);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Station>> updateStation(Station station) async {
    try {
      await _datasource.query('''
        UPDATE stations SET
          name = @name,
          description = @description,
          location = ST_MakePoint(@longitude, @latitude)::geography,
          address = @address,
          status = CASE WHEN @is_available THEN 'available' ELSE 'maintenance' END,
          updated_at = CURRENT_TIMESTAMP
        WHERE id = @id
      ''', substitutionValues: {
        'name': station.name,
        'description': station.description,
        'latitude': station.location.latitude,
        'longitude': station.location.longitude,
        'address': station.address,
        'is_available': station.isAvailable,
        'id': station.id,
      });
      return Right(station);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> deleteStation(String stationId) async {
    try {
      await _datasource.query(
        'DELETE FROM stations WHERE id = @id',
        substitutionValues: {'id': stationId},
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateStationAvailability(
      String stationId, bool isAvailable) async {
    try {
      await _datasource.query(
        'UPDATE stations SET status = @status, updated_at = CURRENT_TIMESTAMP WHERE id = @id',
        substitutionValues: {
          'status': isAvailable ? 'available' : 'maintenance',
          'id': stationId,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateChargingPointStatus(
      String stationId, String chargingPointId, String status) async {
    try {
      await _datasource.query(
        'UPDATE charger_connectors SET status = @status WHERE id = @id',
        substitutionValues: {
          'status': status,
          'id': chargingPointId,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Stream<List<Station>> watchNearbyStations(
      domain_location.Location location, double radiusInKm) {
    return Stream.empty();
  }

  @override
  Stream<Station?> watchStation(String stationId) {
    return Stream.empty();
  }

  @override
  Future<List<Station>> findNearbyStations({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    final result = await getNearbyStations(
      domain_location.Location(latitude: latitude, longitude: longitude),
      radiusKm,
    );
    return result.fold((_) => [], (s) => s);
  }

  @override
  Future<Either<String, List<Station>>> getAllStations() async {
    try {
      final results = await _datasource.query('SELECT * FROM stations');
      final stationsList = <Station>[];

      for (final row in results) {
        final data = row.toColumnMap();
        final cpResults = await _datasource.query(
          'SELECT * FROM charging_points WHERE station_id = @id',
          substitutionValues: {'id': data['id']},
        );
        stationsList.add(Station.fromJson(_mapRowToStationJson(
            data, cpResults.map((r) => r.toColumnMap()).toList())));
      }
      return Right(stationsList);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
