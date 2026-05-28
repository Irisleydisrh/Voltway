import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:voltway/domain/entities/charging_session.dart';

class PaymentApiService {
  static final PaymentApiService _instance = PaymentApiService._internal();
  factory PaymentApiService() => _instance;
  PaymentApiService._internal();

  // URL base de la API de pagos
  final String _baseUrl = 'http://localhost:3000/api/pagos';

  Future<Map<String, dynamic>> createPaymentIntent({
    required ChargingSession session,
    required String paymentMethod,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/crear'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'sesionId': session.id,
          'monto': session.cost,
          'metodoPago': paymentMethod,
          'descripcion': 'Carga en ${session.stationName}',
          'metadata': {
            'estacionId': session.stationId,
            'usuarioId': session.userId,
            'energiaConsumida': session.energyDelivered,
            'vehiculoId': session.vehicleId,
            'estado': session.status.toString().split('.').last,
          },
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw _handleError(response);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> confirmPayment({
    required String paymentIntentId,
    required Map<String, dynamic> paymentData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/confirmar'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'intentId': paymentIntentId,
          'datosPago': paymentData,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw _handleError(response);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPaymentStatus(String paymentIntentId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/estado/$paymentIntentId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'status': _mapPaymentStatus(data['estado'] as String),
          'message': data['mensaje'] as String,
          'transactionId': data['transaccionId'] as String,
          'amount': data['monto'] as num,
          'timestamp': data['timestamp'],
        };
      } else {
        throw _handleError(response);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> cancelPayment(String paymentIntentId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/cancelar/$paymentIntentId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw _handleError(response);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _mapPaymentStatus(String apiStatus) {
    switch (apiStatus.toLowerCase()) {
      case 'completado':
        return 'completed';
      case 'fallido':
        return 'failed';
      case 'pendiente':
        return 'pending';
      case 'cancelado':
        return 'cancelled';
      default:
        return 'unknown';
    }
  }

  Exception _handleError(dynamic error) {
    if (error is http.Response) {
      try {
        final body = jsonDecode(error.body);
        return Exception(body['mensaje'] ?? 'Error en el servidor');
      } catch (_) {
        return Exception('Error en el servidor: ${error.statusCode}');
      }
    }

    if (error is Exception) {
      return error;
    }

    return Exception('Error desconocido: $error');
  }
}
