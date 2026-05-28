import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl {
    return dotenv.env['API_BASE_URL'] ?? 'https://api.voltway.com/api/pagos';
  }

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Headers comunes
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Obtener información de la API
  Future<Map<String, dynamic>> getApiInfo() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
            'Error al obtener información de la API: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener lista de pagos
  Future<List<Map<String, dynamic>>> getPagos() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error al obtener pagos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Crear un nuevo pago
  Future<Map<String, dynamic>> createPago({
    required String transactionId,
    required double amount,
    String currency = 'CUP',
    String? description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/crear'),
        headers: _headers,
        body: jsonEncode({
          'transactionId': transactionId,
          'amount': amount,
          'currency': currency,
          if (description != null) 'description': description,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Error al crear pago: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Generar QR para pago
  Future<Map<String, dynamic>> generateQrPayment({
    required String transactionId,
    required double amount,
    String currency = 'CUP',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/qr'),
        headers: _headers,
        body: jsonEncode({
          'transactionId': transactionId,
          'amount': amount,
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Error al generar QR: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener URL de redirección para ENZONA
  Future<Map<String, dynamic>> getEnzonaRedirect({
    required String transactionId,
    required double amount,
    String currency = 'CUP',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/enzona'),
        headers: _headers,
        body: jsonEncode({
          'transactionId': transactionId,
          'amount': amount,
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
            'Error al obtener URL de ENZONA: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener URL de redirección para Transfermóvil
  Future<Map<String, dynamic>> getTransfermovilRedirect({
    required String transactionId,
    required double amount,
    String currency = 'CUP',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/transfermovil'),
        headers: _headers,
        body: jsonEncode({
          'transactionId': transactionId,
          'amount': amount,
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
            'Error al obtener URL de Transfermóvil: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
