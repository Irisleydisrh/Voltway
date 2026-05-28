import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/station_service.dart';
import '../models/station.dart';
import '../middleware/auth_middleware.dart';

class StationRoutes {
  final Router router;
  final StationService _stationService;
  final AuthMiddleware _authMiddleware;

  StationRoutes(this._stationService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/stations
    router.get('/', _getStationsHandler);

    // GET /api/stations/search
    router.get('/search', _searchStationsHandler);

    // GET /api/stations/nearby
    router.get('/nearby', _getNearbyStationsHandler);

    // GET /api/stations/<id>
    router.get('/<id>', _getStationByIdHandler);

    // POST /api/stations
    router.post('/', _authMiddleware.requireAdmin(_createStationHandler));

    // PUT /api/stations/<id>
    router.put('/<id>', _authMiddleware.requireAdmin(_updateStationHandler));

    // DELETE /api/stations/<id>
    router.delete('/<id>', _authMiddleware.requireAdmin(_deleteStationHandler));

    // GET /api/stations/<id>/chargers
    router.get('/<id>/chargers', _getStationChargersHandler);

    // POST /api/stations/<id>/chargers
    router.post(
        '/<id>/chargers', _authMiddleware.requireAdmin(_addChargerHandler));

    // PUT /api/stations/<id>/chargers/<chargerId>
    router.put('/<id>/chargers/<chargerId>',
        _authMiddleware.requireAdmin(_updateChargerHandler));

    // DELETE /api/stations/<id>/chargers/<chargerId>
    router.delete('/<id>/chargers/<chargerId>',
        _authMiddleware.requireAdmin(_removeChargerHandler));

    // GET /api/stations/<id>/availability
    router.get('/<id>/availability', _getStationAvailabilityHandler);

    // GET /api/stations/<id>/reviews
    router.get('/<id>/reviews', _getStationReviewsHandler);

    // POST /api/stations/<id>/reviews
    router.post('/<id>/reviews', _authMiddleware.middleware(_addReviewHandler));

    // GET /api/stations/<id>/stats
    router.get('/<id>/stats', _getStationStatsHandler);
  }

  /// Get all stations with pagination
  Future<Response> _getStationsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;
      final connectorType = queryParams['connectorType'];
      final availableOnly = queryParams['available'] == 'true';

      final stations = await _stationService.getStations(
        connectorType: connectorType,
        availableOnly: availableOnly,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stations.map((s) => s.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': stations.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get stations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Search stations
  Future<Response> _searchStationsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final query = queryParams['q'] ?? '';

      // Use the named version
      final stations = await _stationService.searchStations(
        query: query,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stations.map((s) => s.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Search failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get nearby stations
  Future<Response> _getNearbyStationsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final lat = double.tryParse(queryParams['lat'] ?? '');
      final lng = double.tryParse(queryParams['lng'] ?? '');
      final radius = double.tryParse(queryParams['radius'] ?? '10.0') ?? 10.0;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;

      if (lat == null || lng == null) {
        return Response(
          400,
          body: jsonEncode({
            'success': false,
            'error': 'Missing required parameters: lat, lng',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      final stations = await _stationService.getNearbyStations(
        lat,
        lng,
        radiusKm: radius,
        limit: limit,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stations.map((s) => s.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get nearby stations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station by ID
  Future<Response> _getStationByIdHandler(Request request) async {
    try {
      final id = request.params['id']!;
      final station = await _stationService.getStationById(id);

      if (station == null) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Station not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': station.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Create new station
  Future<Response> _createStationHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final station = await _stationService.createStation(
        name: data['name'],
        description: data['description'] as String? ?? '',
        address: data['address'] as String? ?? '',
        latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
        ownerId: data['ownerId'] as String? ?? '',
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Station created successfully',
          'data': station.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to create station',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update station
  Future<Response> _updateStationHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final statusStr = data['status'] as String?;
      final StationStatus? status = statusStr != null
          ? StationStatus.values.firstWhere(
              (e) => e.name == statusStr,
              orElse: () => StationStatus.active,
            )
          : null;

      final updatedStation = await _stationService.updateStation(
        id: stationId,
        name: data['name'] as String?,
        description: data['description'] as String?,
        address: data['address'] as String?,
        status: status?.value,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Station updated successfully',
          'data': updatedStation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update station',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Delete station
  Future<Response> _deleteStationHandler(Request request) async {
    try {
      final id = request.params['id']!;
      await _stationService.deleteStation(id);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Station deleted successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to delete station',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station chargers
  Future<Response> _getStationChargersHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final chargers = await _stationService.getStationChargers(stationId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': chargers.map((c) => c.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station chargers',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Add charger to station
  Future<Response> _addChargerHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final chargerNumber = data['chargerNumber'] as String? ??
          'CHG_${DateTime.now().millisecondsSinceEpoch}';
      final maxPowerKw = (data['maxPowerKw'] as num?)?.toDouble() ?? 22.0;

      final charger = await _stationService.addCharger(
        stationId: stationId,
        chargerNumber: chargerNumber,
        maxPowerKw: maxPowerKw,
        model: data['model'] as String?,
        manufacturer: data['manufacturer'] as String?,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Charger added successfully',
          'data': charger.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to add charger',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update charger
  Future<Response> _updateChargerHandler(Request request) async {
    try {
      final chargerId = request.params['chargerId']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final updatedCharger = await _stationService.updateCharger(
        chargerId,
        chargerNumber: data['chargerNumber'] as String?,
        maxPowerKw: (data['maxPowerKw'] as num?)?.toDouble(),
        status: data['status'] as String?,
        model: data['model'] as String?,
        manufacturer: data['manufacturer'] as String?,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charger updated successfully',
          'data': updatedCharger.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update charger',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Remove charger from station
  Future<Response> _removeChargerHandler(Request request) async {
    try {
      final chargerId = request.params['chargerId']!;

      await _stationService.removeCharger(chargerId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charger removed successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to remove charger',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station availability
  Future<Response> _getStationAvailabilityHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final availability =
          await _stationService.getStationAvailability(stationId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': availability,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station availability',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station reviews
  Future<Response> _getStationReviewsHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;

      final reviews = await _stationService.getStationReviews(
        stationId,
        limit: limit,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reviews,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station reviews',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Add review to station
  Future<Response> _addReviewHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final review = await _stationService.addReview(
        stationId: stationId,
        userId: userId,
        rating: (data['rating'] as num).toInt(),
        comment: data['comment'] as String?,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Review added successfully',
          'data': review,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to add review',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station statistics
  Future<Response> _getStationStatsHandler(Request request) async {
    try {
      final stationId = request.params['id']!;
      final stats = await _stationService.getStationStats(stationId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stats,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
