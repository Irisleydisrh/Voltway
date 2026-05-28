import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_static/shelf_static.dart';

import 'core/database/database_connection.dart';
import 'services.dart';
import 'middleware/auth_middleware.dart';
import 'middleware/rate_limit_middleware.dart';
import 'middleware/logging_middleware.dart';
import 'routes/auth_routes.dart';
import 'routes/station_routes.dart';
import 'routes/reservation_routes.dart';
import 'routes/payment_routes.dart';
import 'routes/charging_session_routes.dart';
import 'routes/notification_routes.dart';
import 'routes/analytics_routes.dart';
import 'routes/support_routes.dart';
import 'routes/config_routes.dart';

class VoltwayServer {
  final ServiceLocator _services;
  late final HttpServer _server;

  VoltwayServer(this._services);

  /// Start the server
  Future<void> start({
    String host = 'localhost',
    int port = 8080,
  }) async {
    // Create router
    final router = Router();

    // Initialize middleware
    final authMiddleware = AuthMiddleware(_services.auth);
    final rateLimitMiddleware = RateLimitMiddleware();
    final loggingMiddleware = LoggingMiddleware();

    // Setup CORS
    final corsSettings = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers':
          'Origin, Content-Type, Authorization, X-Requested-With',
      'Access-Control-Allow-Credentials': 'true',
    };

    // Static file handler for uploads
    final staticHandler = createStaticHandler(
      'uploads',
      defaultDocument: 'index.html',
    );

    // Health check endpoint
    router.get('/health', _healthCheckHandler);

    // API routes
    router.mount(
        '/api/auth/', AuthRoutes(_services.auth, authMiddleware).router.call);
    router.mount('/api/stations/',
        StationRoutes(_services.stations, authMiddleware).router.call);
    router.mount('/api/reservations/',
        ReservationRoutes(_services.reservations, authMiddleware).router.call);
    router.mount('/api/payments/',
        PaymentRoutes(_services.payments, authMiddleware).router.call);
    router.mount(
        '/api/sessions/',
        ChargingSessionRoutes(_services.chargingSessions, authMiddleware)
            .router
            .call);
    router.mount(
        '/api/notifications/',
        NotificationRoutes(_services.notifications, authMiddleware)
            .router
            .call);
    router.mount('/api/analytics/',
        AnalyticsRoutes(_services.analytics, authMiddleware).router.call);
    router.mount('/api/support/',
        SupportRoutes(_services.support, authMiddleware).router.call);
    router.mount('/api/config/',
        ConfigRoutes(_services.config, authMiddleware).router.call);

    // WebSocket endpoint for real-time updates
    router.get('/ws', _webSocketHandler);

    // Create pipeline with middleware
    final pipeline = Pipeline()
        .addMiddleware(corsHeaders(headers: corsSettings))
        .addMiddleware(loggingMiddleware.middleware)
        .addMiddleware(rateLimitMiddleware.middleware)
        .addHandler(
          Cascade().add(staticHandler).add(router.call).handler,
        );

    // Start server
    _server = await shelf_io.serve(
      pipeline,
      host,
      port,
    );

    print(
        '🚀 Voltway Server running on http://${_server.address.host}:${_server.port}');

    // Initialize default configuration if needed
    await _initializeDefaults();
  }

  /// Stop the server
  Future<void> stop() async {
    await _server.close();
    await _services.dispose();
    print('🛑 Voltway Server stopped');
  }

  /// Health check handler
  Future<Response> _healthCheckHandler(Request request) async {
    try {
      final status = await _services.getServiceStatus();
      final isHealthy = status['overall_health'] as bool;

      return Response(
        isHealthy ? 200 : 503,
        body: jsonEncode(status),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        503,
        body: jsonEncode({
          'status': 'unhealthy',
          'error': e.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// WebSocket handler for real-time updates
  Future<Response> _webSocketHandler(Request request) async {
    // TODO: Implement WebSocket support for real-time charging updates
    return Response.notFound('WebSocket endpoint not implemented yet');
  }

  /// Initialize default configuration
  Future<void> _initializeDefaults() async {
    try {
      await _services.initializeDefaults();
      print('✅ Default configuration initialized');
    } catch (e) {
      print('⚠️  Failed to initialize default configuration: $e');
    }
  }
}

/// Main server entry point
Future<void> main() async {
  try {
    // Initialize database connection
    final db = DatabaseConnection();
    await db.initialize(
      host: Platform.environment['DATABASE_HOST'] ?? 'localhost',
      port: int.parse(Platform.environment['DATABASE_PORT'] ?? '5432'),
      database: Platform.environment['DATABASE_NAME'] ?? 'voltway_db',
      username: Platform.environment['DATABASE_USER'] ?? 'voltway_app',
      password: Platform.environment['DATABASE_PASSWORD'] ?? 'admin123',
    );

    // Initialize services
    final services = ServiceLocator(db);

    // Create and start server
    final server = VoltwayServer(services);
    await server.start(
      host: Platform.environment['HOST'] ?? '0.0.0.0',
      port: int.parse(Platform.environment['PORT'] ?? '8080'),
    );

    // Handle graceful shutdown
    ProcessSignal.sigint.watch().listen((signal) async {
      print('📴 Received SIGINT, shutting down gracefully...');
      await server.stop();
      exit(0);
    });

    ProcessSignal.sigterm.watch().listen((signal) async {
      print('📴 Received SIGTERM, shutting down gracefully...');
      await server.stop();
      exit(0);
    });
  } catch (e, stackTrace) {
    print('❌ Failed to start server: $e');
    print('Stack trace: $stackTrace');
    exit(1);
  }
}
