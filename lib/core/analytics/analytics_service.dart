import 'package:logger/logger.dart';

class AnalyticsService {
  final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );

  AnalyticsService(); // En un proyecto real inyectarías la dependencia de analytics aquí

  Future<void> logReservationCreated({
    required String stationId,
    required String userId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    _logger.i(
      'Analytics Event: reservation_created | stationId: $stationId | userId: $userId | startTime: ${startTime.toIso8601String()} | durationMinutes: $durationMinutes'
    );
  }

  Future<void> logChargingStarted({
    required String sessionId,
    required String stationId,
    required String userId,
  }) async {
    _logger.i(
      'Analytics Event: charging_started | sessionId: $sessionId | stationId: $stationId | userId: $userId'
    );
  }

  Future<void> logChargingCompleted({
    required String sessionId,
    required double energyDelivered,
    required double cost,
    required int durationMinutes,
  }) async {
    _logger.i(
      'Analytics Event: charging_completed | sessionId: $sessionId | energyDelivered: $energyDelivered | cost: $cost | durationMinutes: $durationMinutes'
    );
  }

  Future<void> logError({
    required String errorType,
    required String errorMessage,
    String? stackTrace,
  }) async {
    _logger.e(
      'Analytics Event: app_error | errorType: $errorType | errorMessage: $errorMessage | stackTrace: $stackTrace'
    );
  }

  Future<void> logUserAction({
    required String action,
    required String screen,
    Map<String, dynamic>? additionalParams,
  }) async {
    _logger.i(
      'Analytics Event: user_action | action: $action | screen: $screen | params: $additionalParams'
    );
  }

  Future<void> setUserProperties({
    required String userId,
    String? userType,
    String? preferredStation,
  }) async {
    _logger.i(
      'Analytics Setup: setUserProperties | userId: $userId | userType: $userType | preferredStation: $preferredStation'
    );
  }
} 
