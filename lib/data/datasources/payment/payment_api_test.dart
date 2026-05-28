import 'package:http/http.dart' as http;

void main() async {
  // Configura la URL del servidor
  PaymentApiTest.serverUrl = 'http://localhost:3000';
  
  print('Iniciando pruebas de conexión con la API de pagos...\n');
  print('Usando servidor: ${PaymentApiTest.serverUrl}\n');
  
  print('1. Prueba de conexión básica:');
  final isConnected = await PaymentApiTest.testConnection();
  print('Conexión establecida: $isConnected\n');

  if (!isConnected) {
    print('No se pudo establecer conexión con el servidor.');
    print('Por favor verifica:');
    print('1. Que el servidor esté corriendo en la IP correcta');
    print('2. Que el puerto 3000 esté abierto');
    print('3. Que no haya un firewall bloqueando la conexión\n');
    return;
  }

  print('2. Prueba de endpoints:');
  final endpointResults = await PaymentApiTest.testEndpoints();
  print('\nResultados de endpoints:');
  endpointResults.forEach((key, value) => print('  - $key: $value'));

  print('\n3. Prueba de creación de pago:');
  await PaymentApiTest.testCreatePayment();
}

class PaymentApiTest {
  static String serverUrl = 'http://localhost:3000';
  static String get _baseUrl => '$serverUrl/api/pagos';

  static Future<bool> testConnection() async {
    try {
      print('Intentando conectar a: $_baseUrl');
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('Tiempo de espera agotado después de 5 segundos');
          throw Exception('Timeout');
        },
      );

      print('Código de respuesta: ${response.statusCode}');
      print('Respuesta: ${response.body}\n');
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error de conexión: $e');
      return false;
    }
  }

  static Future<Map<String, bool>> testEndpoints() async {
    final endpoints = {
      'Crear Pago': '/crear',
      'Confirmar Pago': '/confirmar',
      'Estado': '/estado/test',
      'Cancelar': '/cancelar/test',
      'QR': '/qr',
    };

    final results = <String, bool>{};
    
    for (final entry in endpoints.entries) {
      try {
        print('\nProbando endpoint: ${entry.key}');
        print('URL: $_baseUrl${entry.value}');
        
        final response = await http.get(
          Uri.parse('$_baseUrl${entry.value}'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            print('Tiempo de espera agotado después de 5 segundos');
            throw Exception('Timeout');
          },
        );

        results[entry.key] = response.statusCode != 404 && response.statusCode != 500;
        print('Status: ${response.statusCode}');
        print('Respuesta: ${response.body}');
      } catch (e) {
        results[entry.key] = false;
        print('Error: $e');
      }
    }

    return results;
  }

  static Future<void> testCreatePayment() async {
    try {
      print('\nCreando pago de prueba');
      print('URL: $_baseUrl/crear');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/crear'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: '''{
          "sesionId": "test_session",
          "monto": 100,
          "metodoPago": "test",
          "descripcion": "Test de conexión",
          "metadata": {
            "estacionId": "test_station",
            "usuarioId": "test_user",
            "energiaConsumida": 10.5,
            "vehiculoId": "test_vehicle",
            "estado": "test"
          }
        }'''
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('Tiempo de espera agotado después de 5 segundos');
          throw Exception('Timeout');
        },
      );

      print('Status: ${response.statusCode}');
      print('Respuesta: ${response.body}');
    } catch (e) {
      print('Error en prueba de creación de pago: $e');
    }
  }
} 
