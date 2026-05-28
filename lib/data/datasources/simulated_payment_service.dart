import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:voltway/domain/entities/charging_session.dart';

enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled
}

class SimulatedPaymentService {
  static final SimulatedPaymentService _instance = SimulatedPaymentService._internal();
  factory SimulatedPaymentService() => _instance;
  SimulatedPaymentService._internal();

  // Stream controller para notificar cambios en el estado del pago
  final _paymentStatusController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get paymentStatusStream => _paymentStatusController.stream;

  // Simular la creación de un pago
  Future<Map<String, dynamic>> createPayment({
    required ChargingSession session,
    required String paymentMethod,
  }) async {
    // Simular delay de red
    await Future.delayed(const Duration(seconds: 1));

    final paymentId = 'PAY-${DateTime.now().millisecondsSinceEpoch}';
    
    // Notificar estado inicial
    _paymentStatusController.add({
      'paymentId': paymentId,
      'status': PaymentStatus.pending.toString(),
      'message': 'Pago iniciado',
    });

    if (paymentMethod == 'qr') {
      // Generar datos para el QR
      final qrData = {
        'paymentId': paymentId,
        'amount': session.cost,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      return {
        'paymentId': paymentId,
        'qrData': qrData,
        'type': 'qr',
      };
    } else {
      // Simular URL de redirección para pasarela de pago
      final redirectUrl = 'phase://payment?paymentId=$paymentId&amount=${session.cost}';
      
      return {
        'paymentId': paymentId,
        'redirectUrl': redirectUrl,
        'type': 'redirect',
      };
    }
  }

  // Simular el procesamiento del pago
  Future<void> processPayment(String paymentId) async {
    // Notificar que el pago está siendo procesado
    _paymentStatusController.add({
      'paymentId': paymentId,
      'status': PaymentStatus.processing.toString(),
      'message': 'Procesando pago...',
    });

    // Simular delay de procesamiento
    await Future.delayed(const Duration(seconds: 3));

    // Simular resultado aleatorio del pago
    final random = DateTime.now().millisecondsSinceEpoch % 3;
    PaymentStatus status;
    String message;

    switch (random) {
      case 0:
        status = PaymentStatus.completed;
        message = 'Pago completado exitosamente';
        break;
      case 1:
        status = PaymentStatus.failed;
        message = 'El pago ha fallado';
        break;
      default:
        status = PaymentStatus.cancelled;
        message = 'El pago ha sido cancelado';
    }

    _paymentStatusController.add({
      'paymentId': paymentId,
      'status': status.toString(),
      'message': message,
    });
  }

  // Simular la cancelación del pago
  Future<void> cancelPayment(String paymentId) async {
    _paymentStatusController.add({
      'paymentId': paymentId,
      'status': PaymentStatus.cancelled.toString(),
      'message': 'Pago cancelado por el usuario',
    });
  }

  // Verificar el estado del pago
  Future<Map<String, dynamic>> checkPaymentStatus(String paymentId) async {
    // En una implementación real, esto consultaría al backend
    // Para la simulación, devolvemos un estado aleatorio
    final random = DateTime.now().millisecondsSinceEpoch % 3;
    PaymentStatus status;
    String message;

    switch (random) {
      case 0:
        status = PaymentStatus.completed;
        message = 'Pago completado exitosamente';
        break;
      case 1:
        status = PaymentStatus.failed;
        message = 'El pago ha fallado';
        break;
      default:
        status = PaymentStatus.pending;
        message = 'Pago pendiente';
    }

    return {
      'paymentId': paymentId,
      'status': status.toString(),
      'message': message,
    };
  }

  // Mostrar diálogo con QR
  void showQrDialog(BuildContext context, Map<String, dynamic> qrData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Escanea el código QR'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: qrData.toString(),
              version: QrVersions.auto,
              size: 200.0,
            ),
            const SizedBox(height: 16),
            const Text('Escanea este código con tu aplicación de pago'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              cancelPayment(qrData['paymentId'] as String);
            },
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  // Redirigir a pasarela de pago
  Future<void> redirectToPaymentGateway(String redirectUrl) async {
    final uri = Uri.parse(redirectUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('No se pudo abrir la pasarela de pago');
    }
  }

  void dispose() {
    _paymentStatusController.close();
  }
} 
