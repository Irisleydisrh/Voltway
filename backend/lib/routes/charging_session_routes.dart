import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/charging_session_service.dart';
import '../middleware/auth_middleware.dart';

class ChargingSessionRoutes {
  final Router router;
  final ChargingSessionService _chargingSessionService;
  final AuthMiddleware _authMiddleware;

  ChargingSessionRoutes(this._chargingSessionService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/sessions
    router.get('/', _authMiddleware.middleware(_getUserSessionsHandler));

    // GET /api/sessions/<id>
    router.get('/<id>', _authMiddleware.middleware(_getSessionByIdHandler));

    // POST /api/sessions
    router.post('/', _authMiddleware.middleware(_startSessionHandler));

    // PUT /api/sessions/<id>/stop
    router.put('/<id>/stop', _authMiddleware.middleware(_stopSessionHandler));

    // PUT /api/sessions/<id>/pause
    router.put('/<id>/pause', _authMiddleware.middleware(_pauseSessionHandler));

    // PUT /api/sessions/<id>/resume
    router.put(
        '/<id>/resume', _authMiddleware.middleware(_resumeSessionHandler));

    // GET /api/sessions/<id>/status
    router.get(
        '/<id>/status', _authMiddleware.middleware(_getSessionStatusHandler));

    // GET /api/sessions/active
    router.get(
        '/active', _authMiddleware.middleware(_getActiveSessionsHandler));

    // GET /api/sessions/station/<stationId>
    router.get('/station/<stationId>',
        _authMiddleware.requireAdmin(_getStationSessionsHandler));

    // GET /api/sessions/history
    router.get(
        '/history', _authMiddleware.middleware(_getSessionHistoryHandler));

    // POST /api/sessions/<id>/emergency-stop
    router.post('/<id>/emergency-stop',
        _authMiddleware.requireAdmin(_emergencyStopHandler));

    // GET /api/sessions/<id>/consumption
    router.get('/<id>/consumption',
        _authMiddleware.middleware(_getConsumptionDataHandler));

    // WebSocket endpoint for real-time updates
    router.get('/<id>/live', _webSocketHandler);
  }

  /// Get user's charging sessions
  Future<Response> _getUserSessionsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final status = queryParams['status'];
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final sessions = await _chargingSessionService.getUserSessions(
        userId,
        status: status,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': sessions.map((s) => s.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': sessions.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get charging sessions',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get session by ID
  Future<Response> _getSessionByIdHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final session = await _chargingSessionService.getSessionById(sessionId);

      if (session == null || session.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Charging session not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': session.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get charging session',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Start new charging session
  Future<Response> _startSessionHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final session = await _chargingSessionService.startSession(
        userId: userId,
        stationId: data['stationId'],
        connectorId: data['connectorId'],
        reservationId: data['reservationId'],
      );

      return Response(
        201,
        body: jsonEncode({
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

  /// Stop charging session
  Future<Response> _stopSessionHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final stoppedSession =
          await _chargingSessionService.stopSession(sessionId, userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charging session stopped successfully',
          'data': stoppedSession.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to stop charging session',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Pause charging session
  Future<Response> _pauseSessionHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;
      // userId checked via auth middleware

      final pausedSession =
          await _chargingSessionService.pauseSession(sessionId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charging session paused successfully',
          'data': pausedSession.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to pause charging session',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Resume charging session
  Future<Response> _resumeSessionHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;

      final resumedSession =
          await _chargingSessionService.resumeSession(sessionId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Charging session resumed successfully',
          'data': resumedSession.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to resume charging session',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get session status
  Future<Response> _getSessionStatusHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;

      final status = await _chargingSessionService.getSessionStatus(sessionId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': status,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get session status',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get active sessions for user
  Future<Response> _getActiveSessionsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final sessions =
          await _chargingSessionService.getActiveSessionsForUser(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': sessions.map((s) => s.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get active sessions',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station sessions (admin only)
  Future<Response> _getStationSessionsHandler(Request request) async {
    try {
      final stationId = request.params['stationId']!;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '50') ?? 50;

      final sessions = await _chargingSessionService.getStationSessions(
        stationId,
        limit: limit,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': sessions.map((s) => s.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station sessions',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get session history for user
  Future<Response> _getSessionHistoryHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '50') ?? 50;

      final sessions = await _chargingSessionService.getSessionHistory(
        userId,
        limit: limit,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': sessions.map((s) => s.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'total': sessions.length,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get session history',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Emergency stop session (admin only)
  Future<Response> _emergencyStopHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final reason = data['reason'] ?? 'Emergency stop by administrator';

      final stoppedSession = await _chargingSessionService.emergencyStopSession(
        sessionId,
        reason: reason,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Emergency stop executed successfully',
          'data': stoppedSession.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Emergency stop failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get consumption data for session
  Future<Response> _getConsumptionDataHandler(Request request) async {
    try {
      final sessionId = request.params['id']!;

      final consumption =
          await _chargingSessionService.getConsumptionData(sessionId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': consumption,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get consumption data',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// WebSocket handler for real-time session updates
  Future<Response> _webSocketHandler(Request request) async {
    // TODO: Implement WebSocket connection for real-time session updates
    // This would require WebSocket support in shelf
    return Response.notFound('WebSocket endpoint not implemented yet');
  }
}
