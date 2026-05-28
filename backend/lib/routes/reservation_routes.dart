import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/reservation_service.dart';
import '../models/reservation.dart';
import '../middleware/auth_middleware.dart';

class ReservationRoutes {
  final Router router;
  final ReservationService _reservationService;
  final AuthMiddleware _authMiddleware;

  ReservationRoutes(this._reservationService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/reservations
    router.get('/', _authMiddleware.middleware(_getUserReservationsHandler));

    // GET /api/reservations/<id>
    router.get('/<id>', _authMiddleware.middleware(_getReservationByIdHandler));

    // POST /api/reservations
    router.post('/', _authMiddleware.middleware(_createReservationHandler));

    // PUT /api/reservations/<id>
    router.put('/<id>', _authMiddleware.middleware(_updateReservationHandler));

    // DELETE /api/reservations/<id>
    router.delete(
        '/<id>', _authMiddleware.middleware(_cancelReservationHandler));

    // POST /api/reservations/<id>/confirm
    router.post('/<id>/confirm',
        _authMiddleware.middleware(_confirmReservationHandler));

    // POST /api/reservations/<id>/start
    router.post(
        '/<id>/start', _authMiddleware.middleware(_startChargingHandler));

    // POST /api/reservations/<id>/extend
    router.post(
        '/<id>/extend', _authMiddleware.middleware(_extendReservationHandler));

    // GET /api/reservations/station/<stationId>
    router.get('/station/<stationId>',
        _authMiddleware.requireAdmin(_getStationReservationsHandler));

    // GET /api/reservations/active
    router.get(
        '/active', _authMiddleware.middleware(_getActiveReservationsHandler));

    // GET /api/reservations/upcoming
    router.get('/upcoming',
        _authMiddleware.middleware(_getUpcomingReservationsHandler));

    // GET /api/reservations/history
    router.get(
        '/history', _authMiddleware.middleware(_getReservationHistoryHandler));
  }

  /// Get user's reservations
  Future<Response> _getUserReservationsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final statusStr = queryParams['status'];
      final ReservationStatus? status = statusStr != null
          ? ReservationStatus.values.firstWhere(
              (e) => e.name == statusStr,
              orElse: () => ReservationStatus.pending,
            )
          : null;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final reservations = await _reservationService.getUserReservations(
        userId,
        status: status,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservations.map((r) => r.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': reservations.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get reservations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get reservation by ID
  Future<Response> _getReservationByIdHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final reservation =
          await _reservationService.getReservationById(reservationId);

      if (reservation == null || reservation.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Reservation not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Create new reservation
  Future<Response> _createReservationHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final reservation = await _reservationService.createReservation(
        userId: userId,
        stationId: data['stationId'] as String,
        connectorId: data['connectorId'] as String,
        startTime: DateTime.parse(data['startTime'] as String),
        endTime: DateTime.parse(data['endTime'] as String),
        estimatedCost: (data['estimatedCost'] as num?)?.toDouble(),
        notes: data['notes'] as String?,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Reservation created successfully',
          'data': reservation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to create reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update reservation
  Future<Response> _updateReservationHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;
      // userId is validated by auth middleware
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final updatedReservation = await _reservationService.updateReservation(
        reservationId,
        startTime: data['startTime'] != null
            ? DateTime.parse(data['startTime'] as String)
            : null,
        endTime: data['endTime'] != null
            ? DateTime.parse(data['endTime'] as String)
            : null,
        notes: data['notes'] as String?,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Reservation updated successfully',
          'data': updatedReservation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Cancel reservation
  Future<Response> _cancelReservationHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;
      final userId = request.context['userId'] as String;

      await _reservationService.cancelReservation(reservationId, userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Reservation cancelled successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to cancel reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Confirm reservation
  Future<Response> _confirmReservationHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;

      final confirmedReservation = await _reservationService.confirmReservation(
        reservationId,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Reservation confirmed successfully',
          'data': confirmedReservation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to confirm reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Start charging session from reservation
  Future<Response> _startChargingHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;

      final session = await _reservationService.startChargingFromReservation(
        reservationId,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charging session started successfully',
          'data': session.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to start charging session',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Extend reservation
  Future<Response> _extendReservationHandler(Request request) async {
    try {
      final reservationId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final userId = request.context['userId'] as String;
      final newEndTime = DateTime.parse(data['newEndTime'] as String);

      final extendedReservation = await _reservationService.extendReservation(
        reservationId,
        userId,
        newEndTime,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Reservation extended successfully',
          'data': extendedReservation.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to extend reservation',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station reservations (admin only)
  Future<Response> _getStationReservationsHandler(Request request) async {
    try {
      final stationId = request.params['stationId']!;

      final reservations = await _reservationService.getStationReservations(
        stationId,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservations.map((r) => r.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station reservations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get active reservations for user
  Future<Response> _getActiveReservationsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final reservations =
          await _reservationService.getActiveReservations(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservations.map((r) => r.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get active reservations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get upcoming reservations for user
  Future<Response> _getUpcomingReservationsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final reservations =
          await _reservationService.getActiveReservations(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservations.map((r) => r.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get upcoming reservations',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get reservation history for user
  Future<Response> _getReservationHistoryHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;

      final reservations = await _reservationService.getReservationHistory(
        userId,
        limit: limit,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reservations.map((r) => r.toJson()).toList(),
          'pagination': {
            'limit': limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get reservation history',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
