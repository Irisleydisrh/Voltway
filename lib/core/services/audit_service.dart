import 'package:logger/logger.dart';
import 'package:voltway/data/datasources/postgres_datasource.dart';

/// Servicio para registrar eventos críticos en el sistema de auditoría.
class AuditService {
  final PostgresDatasource _datasource;
  final Logger _logger = Logger();
  
  AuditService({required PostgresDatasource datasource}) : _datasource = datasource;

  /// Registra un evento de auditoría.
  Future<void> logEvent({
    required String userId,
    required String eventType,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _datasource.query(
        'INSERT INTO audit_logs (user_id, event_type, description, metadata, created_at, ip_address, user_agent) '
        'VALUES (@userId, @eventType, @description, @metadata, @createdAt, @ipAddress, @userAgent)',
        substitutionValues: {
          'userId': userId,
          'eventType': eventType,
          'description': description,
          'metadata': metadata ?? {},
          'createdAt': DateTime.now().toIso8601String(),
          'ipAddress': await _getClientIp(),
          'userAgent': await _getUserAgent(),
        },
      );
    } catch (e) {
      // Si falla el registro, guardamos localmente
      _logger.e('Error logging audit event: $e');
      _logLocally(userId, eventType, description, metadata);
    }
  }

  /// Registra un evento de inicio de sesión.
  Future<void> logLogin({
    required String userId,
    required String method,
    required bool success,
    String? errorMessage,
  }) async {
    await logEvent(
      userId: userId,
      eventType: 'LOGIN',
      description: 'User login attempt',
      metadata: {
        'method': method,
        'success': success,
        if (errorMessage != null) 'errorMessage': errorMessage,
      },
    );
  }

  /// Registra un evento de pago.
  Future<void> logPayment({
    required String userId,
    required String paymentId,
    required double amount,
    required String currency,
    required bool success,
    String? errorMessage,
  }) async {
    await logEvent(
      userId: userId,
      eventType: 'PAYMENT',
      description: 'Payment transaction',
      metadata: {
        'paymentId': paymentId,
        'amount': amount,
        'currency': currency,
        'success': success,
        if (errorMessage != null) 'errorMessage': errorMessage,
      },
    );
  }

  /// Registra un evento de eliminación de cuenta.
  Future<void> logAccountDeletion({
    required String userId,
    required String reason,
  }) async {
    await logEvent(
      userId: userId,
      eventType: 'ACCOUNT_DELETION',
      description: 'User account deletion',
      metadata: {
        'reason': reason,
      },
    );
  }

  /// Obtiene la IP del cliente (simulado para frontend).
  Future<String> _getClientIp() async {
    return 'CLIENT_IP';
  }

  /// Obtiene el User Agent del cliente.
  Future<String> _getUserAgent() async {
    return 'MOBILE_APP';
  }

  /// Registra eventos localmente cuando falla Postgres.
  void _logLocally(
    String userId,
    String eventType,
    String description,
    Map<String, dynamic>? metadata,
  ) {
    _logger.i('Local audit log: $userId - $eventType - $description');
  }
} 
