import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/data/datasources/payment/payment_api_test.dart';

class ApiStatusIndicator extends StatefulWidget {
  const ApiStatusIndicator({super.key});

  @override
  State<ApiStatusIndicator> createState() => _ApiStatusIndicatorState();
}

class _ApiStatusIndicatorState extends State<ApiStatusIndicator> {
  bool _isLoading = true;
  bool _isConnected = false;
  String _errorMessage = '';
  Map<String, dynamic> _endpointStatus = {};

  @override
  void initState() {
    super.initState();
    _checkApiStatus();
  }

  Future<void> _checkApiStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final isConnected = await PaymentApiTest.testConnection();
      if (isConnected) {
        final endpoints = await PaymentApiTest.testEndpoints();
        setState(() {
          _isConnected = true;
          _endpointStatus = endpoints;
        });
      } else {
        setState(() {
          _isConnected = false;
          _errorMessage = 'No se pudo conectar con la API de pagos';
        });
      }
    } catch (e) {
      setState(() {
        _isConnected = false;
        _errorMessage = e.toString();
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  _isConnected ? Icons.check_circle : Icons.error,
                  color: _isConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'API de Pagos',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _checkApiStatus,
                  tooltip: 'Verificar conexión',
                ),
              ],
            ),
            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage,
                style: GoogleFonts.poppins(
                  color: Colors.red,
                  fontSize: 14,
                ),
              ),
            ],
            if (_isConnected && _endpointStatus.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Estado de los Endpoints:',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              ...(_endpointStatus.entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(
                          entry.value == true
                              ? Icons.check_circle_outline
                              : Icons.error_outline,
                          color: entry.value == true ? Colors.green : Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          entry.key,
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ],
                    ),
                  ))),
            ],
          ],
        ),
      ),
    );
  }
} 
