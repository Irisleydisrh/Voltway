import 'dart:async';
import 'package:logger/logger.dart';
import 'package:voltway/data/datasources/payment_api_service.dart';

enum LogLevel { debug, info, warning, error }

class LogEntry {
  final LogLevel level;
  final String message;
  final String? paymentId;
  final String? status;
  final String? errorMessage;
  final DateTime timestamp;

  LogEntry({
    required this.level,
    required this.message,
    this.paymentId,
    this.status,
    this.errorMessage,
  }) : timestamp = DateTime.now();
}

class PaymentWebhookHandler {
  // --------------------- SINGLETON ---------------------
  static final PaymentWebhookHandler _instance = PaymentWebhookHandler._internal();
  factory PaymentWebhookHandler() => _instance;
  PaymentWebhookHandler._internal() {
    _logger = Logger(
      printer: PrettyPrinter(methodCount: 0, colors: true, printTime: true),
      level: _isProduction ? Level.error : Level.debug,
    );
  }

  // --------------------- DEPENDENCIAS ---------------------
  final _paymentApiService = PaymentApiService();

  // --------------------- STREAMS ---------------------
  final _webhookController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get webhookStream => _webhookController.stream;

  final _logController = StreamController<LogEntry>.broadcast();
  Stream<LogEntry> get logStream => _logController.stream;

  late final Logger _logger;
  final bool _isProduction = bool.fromEnvironment('dart.vm.product');

  // --------------------- HANDLER ---------------------
  Future<void> handleWebhookRequest(Map<String, dynamic> request) async {
    final paymentId = request['paymentId'] as String?;
    final status = request['status'] as String?;
    final errorMessage = request['errorMessage'] as String?;

    if (paymentId == null || status == null) {
      await _log(LogLevel.error, 'Webhook inválido', errorMessage: 'Faltan campos paymentId o status');
      return;
    }

    _webhookController.add({
      'paymentId': paymentId,
      'status': status,
      'timestamp': DateTime.now().toIso8601String(),
      if (errorMessage != null) 'errorMessage': errorMessage,
    });

    try {
      await _log(LogLevel.info, 'Webhook recibido', paymentId: paymentId, status: status, errorMessage: errorMessage);

      switch (status) {
        case 'completed':
          await _paymentApiService.confirmPayment(paymentIntentId: paymentId, paymentData: request);
          await _log(LogLevel.info, 'Pago confirmado', paymentId: paymentId, status: status);
          break;

        case 'failed':
        case 'cancelled':
          await _paymentApiService.cancelPayment(paymentId);
          await _log(LogLevel.warning, 'Pago fallido/cancelado', paymentId: paymentId, status: status, errorMessage: errorMessage);
          break;

        default:
          final currentStatus = await _paymentApiService.getPaymentStatus(paymentId);
          if (currentStatus['status'] == 'completed') {
            await _paymentApiService.confirmPayment(paymentIntentId: paymentId, paymentData: currentStatus);
            await _log(LogLevel.info, 'Pago confirmado tras verificación', paymentId: paymentId, status: currentStatus['status']);
          } else {
            await _log(LogLevel.warning, 'Estado desconocido de pago', paymentId: paymentId, status: status);
          }
      }
    } catch (e) {
      await _log(LogLevel.error, 'Error procesando webhook', paymentId: paymentId, status: status, errorMessage: e.toString());
      if (!_isProduction) rethrow;
    }
  }

  // --------------------- SIMULACIÓN ---------------------
  Future<void> simulatePaymentWebhook({
    required String paymentId,
    required String status,
    String? errorMessage,
  }) async {
    await handleWebhookRequest({
      'paymentId': paymentId,
      'status': status,
      if (errorMessage != null) 'errorMessage': errorMessage,
    });
  }

  void dispose() {
    _webhookController.close();
    _logController.close();
    _logger.i('PaymentWebhookHandler disposed');
  }

  // --------------------- LOGGING ---------------------
  Future<void> _log(
    LogLevel level,
    String message, {
    String? paymentId,
    String? status,
    String? errorMessage,
  }) async {
    // Crear logEntry
    final entry = LogEntry(
      level: level,
      message: message,
      paymentId: paymentId,
      status: status,
      errorMessage: errorMessage,
    );

    // Emitir a stream
    _logController.add(entry);

    // Log en consola
    switch (level) {
      case LogLevel.debug:
        _logger.d(message, error: errorMessage);
        break;
      case LogLevel.info:
        _logger.i(message, error: errorMessage);
        break;
      case LogLevel.warning:
        _logger.w(message, error: errorMessage);
        break;
      case LogLevel.error:
        _logger.e(message, error: errorMessage);
        break;
    }
  }

  // --------------------- FILTRADO DE LOGS ---------------------
  Stream<LogEntry> logStreamByLevel(LogLevel level) {
    return _logController.stream.where((entry) => entry.level == level);
  }
}
