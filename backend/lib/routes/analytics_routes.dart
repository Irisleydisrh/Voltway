import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/analytics_service.dart';
import '../middleware/auth_middleware.dart';

class AnalyticsRoutes {
  final Router router;
  final AnalyticsService _analyticsService;
  final AuthMiddleware _authMiddleware;

  AnalyticsRoutes(this._analyticsService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/analytics/system
    router.get('/system', _authMiddleware.requireAdmin(_getSystemStatsHandler));

    // GET /api/analytics/users
    router.get('/users', _authMiddleware.requireAdmin(_getUserStatsHandler));

    // GET /api/analytics/stations
    router.get(
        '/stations', _authMiddleware.requireAdmin(_getStationStatsHandler));

    // GET /api/analytics/sessions
    router.get(
        '/sessions', _authMiddleware.requireAdmin(_getSessionStatsHandler));

    // GET /api/analytics/payments
    router.get(
        '/payments', _authMiddleware.requireAdmin(_getPaymentStatsHandler));

    // GET /api/analytics/revenue
    router.get(
        '/revenue', _authMiddleware.requireAdmin(_getRevenueStatsHandler));

    // GET /api/analytics/user/<userId>
    router.get('/user/<userId>',
        _authMiddleware.requireAdmin(_getUserAnalyticsHandler));

    // GET /api/analytics/station/<stationId>
    router.get('/station/<stationId>',
        _authMiddleware.requireAdmin(_getStationAnalyticsHandler));

    // GET /api/analytics/dashboard
    router.get(
        '/dashboard', _authMiddleware.requireAdmin(_getDashboardDataHandler));

    // GET /api/analytics/reports
    router.get('/reports', _authMiddleware.requireAdmin(_getReportsHandler));

    // POST /api/analytics/reports/generate
    router.post('/reports/generate',
        _authMiddleware.requireAdmin(_generateReportHandler));

    // GET /api/analytics/trends
    router.get('/trends', _authMiddleware.requireAdmin(_getTrendsHandler));

    // GET /api/analytics/peak-hours
    router.get(
        '/peak-hours', _authMiddleware.requireAdmin(_getPeakHoursHandler));
  }

  /// Get system-wide statistics
  Future<Response> _getSystemStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getSystemStats(
        startDate: startDate,
        endDate: endDate,
      );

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
          'error': 'Failed to get system statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get user statistics
  Future<Response> _getUserStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getUserStats(
        startDate: startDate,
        endDate: endDate,
      );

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
          'error': 'Failed to get user statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get station statistics
  Future<Response> _getStationStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getStationStats(
        startDate: startDate,
        endDate: endDate,
      );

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

  /// Get charging session statistics
  Future<Response> _getSessionStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getSessionStats(
        startDate: startDate,
        endDate: endDate,
      );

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
          'error': 'Failed to get session statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get payment statistics
  Future<Response> _getPaymentStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getPaymentStats(
        startDate: startDate,
        endDate: endDate,
      );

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
          'error': 'Failed to get payment statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get revenue statistics
  Future<Response> _getRevenueStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _analyticsService.getRevenueStats(
        startDate: startDate,
        endDate: endDate,
      );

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
          'error': 'Failed to get revenue statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get analytics for specific user
  Future<Response> _getUserAnalyticsHandler(Request request) async {
    try {
      final userId = request.params['userId']!;
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final analytics = await _analyticsService.getUserAnalytics(
        userId,
        startDate: startDate,
        endDate: endDate,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': analytics,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get user analytics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get analytics for specific station
  Future<Response> _getStationAnalyticsHandler(Request request) async {
    try {
      final stationId = request.params['stationId']!;
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final analytics = await _analyticsService.getStationAnalytics(
        stationId,
        startDate: startDate,
        endDate: endDate,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': analytics,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get station analytics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get dashboard data
  Future<Response> _getDashboardDataHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final period = queryParams['period'] ?? '30d';

      final dashboard = await _analyticsService.getDashboardData(period);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': dashboard,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get dashboard data',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get available reports
  Future<Response> _getReportsHandler(Request request) async {
    try {
      final reports = await _analyticsService.getAvailableReports();

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': reports,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get reports',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Generate custom report
  Future<Response> _generateReportHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final reportType = data['reportType'] as String? ?? 'revenue';
      final startDate =
          data['startDate'] != null ? DateTime.parse(data['startDate']) : null;
      final endDate =
          data['endDate'] != null ? DateTime.parse(data['endDate']) : null;

      final report = await _analyticsService.generateReport(
        reportType,
        startDate: startDate,
        endDate: endDate,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Report generated successfully',
          'data': report,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to generate report',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get usage trends
  Future<Response> _getTrendsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final metric = queryParams['metric'] ?? 'sessions';
      final period = queryParams['period'] ?? '30d';
      final interval = queryParams['interval'] ?? 'day';

      final trends = await _analyticsService.getUsageTrends(
        metric: metric,
        period: period,
        interval: interval,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': trends,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get trends',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get peak usage hours
  Future<Response> _getPeakHoursHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final days = int.tryParse(queryParams['days'] ?? '30') ?? 30;

      final peakHours = await _analyticsService.getPeakUsageHours(days: days);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': peakHours,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get peak hours',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
