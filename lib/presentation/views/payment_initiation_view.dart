import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Necesario para redirigir a pasarelas
// Necesario para llamar al backend
// Necesario para jsonEncode/Decode
import 'package:qr_flutter/qr_flutter.dart';
import 'package:voltway/core/services/api_service.dart';

// Posiblemente necesitemos un estado para manejar la carga, errores y el QR mostrado
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'bloc/payment_initiation_bloc.dart'; // Ejemplo de un bloc

// Necesitaremos una librería para generar QR si el backend devuelve datos sin imagen
// import 'package:qr_flutter/qr_flutter.dart';

class PaymentInitiationScreen extends StatefulWidget {
  // Cambio a StatefulWidget para manejar estados de UI (carga, QR)
  final double amount;
  final String transactionId; // Necesitaremos un ID de transacción
  // Puedes añadir más detalles de la transacción si son necesarios para el backend

  const PaymentInitiationScreen(
      {super.key, required this.amount, required this.transactionId});

  @override
  State<PaymentInitiationScreen> createState() =>
      _PaymentInitiationScreenState();
}

class _PaymentInitiationScreenState extends State<PaymentInitiationScreen> {
  bool _isLoading = false;
  String? _errorMessage;
  final _apiService = ApiService();

  // TODO: Implementar lógica para manejar deep links al regresar de las pasarelas

  Future<void> _payWithQr() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.generateQrPayment(
        transactionId: widget.transactionId,
        amount: widget.amount,
      );

      final qrData = response['qr_data'] as String;
      _showQrDialog(qrData);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _payWithEnzona() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getEnzonaRedirect(
        transactionId: widget.transactionId,
        amount: widget.amount,
      );

      final redirectUrl = response['redirect_url'] as String;
      final uri = Uri.parse(redirectUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        setState(() {
          _errorMessage = 'No se pudo abrir ENZONA';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _payWithTransfermovil() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getTransfermovilRedirect(
        transactionId: widget.transactionId,
        amount: widget.amount,
      );

      final redirectUrl = response['redirect_url'] as String;
      final uri = Uri.parse(redirectUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        setState(() {
          _errorMessage = 'No se pudo abrir Transfermóvil';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showQrDialog(String qrData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Escanear para Pagar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 16),
            const Text(
              'Escanee este código QR con la aplicación de pago (ENZONA o Transfermóvil) para completar la transacción.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Pago'),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Text(
                                'Monto a pagar',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '\$${widget.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Card(
                            color: Colors.red.shade50,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _payWithQr,
                        icon: const Icon(Icons.qr_code),
                        label: const Text('Pagar con QR'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _payWithEnzona,
                        icon: const Icon(Icons.payment),
                        label: const Text('Pagar con ENZONA'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _payWithTransfermovil,
                        icon: const Icon(Icons.phone_android),
                        label: const Text('Pagar con Transfermóvil'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
