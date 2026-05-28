import 'auth_service.dart';
import 'station_service.dart';
import 'reservation_service.dart';
import 'payment_service.dart';
import 'charging_session_service.dart';
import 'notification_service.dart';
import 'analytics_service.dart';
import 'support_service.dart';
import 'config_service.dart';
import '../core/database/database_connection.dart';

/// Main service locator that provides access to all business logic services
class ServiceLocator {
  final DatabaseConnection _db;

  late final AuthService auth;
  late final StationService stations;
  late final ReservationService reservations;
  late final PaymentService payments;
  late final ChargingSessionService chargingSessions;
  late final NotificationService notifications;
  late final AnalyticsService analytics;
  late final SupportService support;
  late final ConfigService config;

  ServiceLocator(this._db) {
    _initializeServices();
  }

  void _initializeServices() {
    // Initialize services in dependency order
    config = ConfigService(_db);
    auth = AuthService(_db);
    stations = StationService(_db);
    reservations = ReservationService(_db);
    payments = PaymentService(_db);
    notifications = NotificationService(_db);
    chargingSessions = ChargingSessionService(_db);
    analytics = AnalyticsService(_db);
    support = SupportService(_db);
  }

  /// Initialize default configuration on first startup
  Future<void> initializeDefaults() async {
    await config.initializeDefaultConfig();
  }

  /// Health check for all services
  Future<Map<String, bool>> healthCheck() async {
    final results = <String, bool>{};

    try {
      // Test database connection
      await _db.query('SELECT 1');
      results['database'] = true;
    } catch (e) {
      results['database'] = false;
    }

    // Test auth service
    try {
      await auth.getUserById('test');
      results['auth'] = true;
    } catch (e) {
      results['auth'] = false;
    }

    // Test station service
    try {
      await stations.getStations(limit: 1);
      results['stations'] = true;
    } catch (e) {
      results['stations'] = false;
    }

    // Test reservation service
    try {
      await reservations.getUserReservations('test');
      results['reservations'] = true;
    } catch (e) {
      results['reservations'] = false;
    }

    // Test payment service
    try {
      await payments.getPaymentMethods('test');
      results['payments'] = true;
    } catch (e) {
      results['payments'] = false;
    }

    // Test charging session service
    try {
      await chargingSessions.getActiveSessionsForUser('test');
      results['charging_sessions'] = true;
    } catch (e) {
      results['charging_sessions'] = false;
    }

    // Test notification service
    try {
      await notifications.getUserNotifications('test');
      results['notifications'] = true;
    } catch (e) {
      results['notifications'] = false;
    }

    // Test analytics service
    try {
      await analytics.getSystemStats();
      results['analytics'] = true;
    } catch (e) {
      results['analytics'] = false;
    }

    // Test support service
    try {
      await support.getUserTickets('test');
      results['support'] = true;
    } catch (e) {
      results['support'] = false;
    }

    // Test config service
    try {
      await config.getFeatureFlags();
      results['config'] = true;
    } catch (e) {
      results['config'] = false;
    }

    return results;
  }

  /// Get service status summary
  Future<Map<String, dynamic>> getServiceStatus() async {
    final health = await healthCheck();
    final healthyServices = health.values.where((v) => v).length;
    final totalServices = health.length;

    return {
      'overall_health': healthyServices == totalServices,
      'healthy_services': healthyServices,
      'total_services': totalServices,
      'service_details': health,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Dispose all services and close database connection
  Future<void> dispose() async {
    await _db.close();
  }
}
