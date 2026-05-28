import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/data/datasources/payment_api_service.dart';
import 'package:voltway/data/datasources/payment_service.dart';
// ignore: unused_import
import 'package:voltway/presentation/shared/widgets/state_widgets.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';

class PaymentScreen extends StatefulWidget {
  final ChargingSession session;

  const PaymentScreen({
    super.key,
    required this.session,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentApiService _paymentService = PaymentApiService();
  bool _isLoading = false;
  String? _error;
  String? _selectedPaymentMethod;
  String? _paymentIntentId;
  Timer? _statusCheckTimer;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'enzona',
      'name': 'ENZONA',
      'description': 'Pague con su cuenta de ENZONA',
      'icon': 'assets/icons/enzona_logo.png',
    },
    {
      'id': 'transfermovil',
      'name': 'Transfermovil',
      'description': 'Pague con su cuenta de Transfermovil',
      'icon': 'assets/icons/transfermovil_logo.png',
    },
  ];

  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_selectedPaymentMethod == null) {
      setState(() => _error = 'Por favor seleccione un método de pago');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Crear intención de pago
      final paymentIntent = await _paymentService.createPaymentIntent(
        session: widget.session,
        paymentMethod: _selectedPaymentMethod!,
      );

      _paymentIntentId = paymentIntent['id'] as String;

      // Iniciar verificación de estado
      _startStatusCheck();

      // Mostrar QR o redireccionar según el método
      if (_selectedPaymentMethod == 'transfermovil') {
        _showTransfermovilQR(paymentIntent['qrCode'] as String);
      } else {
        // ENZONA - Redireccionar al navegador
        final url = paymentIntent['redirectUrl'] as String;
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        } else {
          throw Exception('No se pudo abrir el enlace de pago');
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _startStatusCheck() {
    _statusCheckTimer?.cancel();
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (_paymentIntentId == null) {
        timer.cancel();
        return;
      }

      try {
        final status = await _paymentService.getPaymentStatus(_paymentIntentId!);
        
        if (status['status'] == 'completed') {
          timer.cancel();
          _onPaymentSuccess();
        } else if (status['status'] == 'failed') {
          timer.cancel();
          _onPaymentFailure(status['message'] as String);
        }
      } catch (e) {
        print('Error al verificar estado: $e');
      }
    });
  }

  void _onPaymentSuccess() {
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          '¡Pago Exitoso!',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green[700],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'El pago se ha procesado correctamente.',
              style: GoogleFonts.poppins(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Cerrar diálogo
              try {
                final paymentService = PaymentService();
                await paymentService.shareReceipt(widget.session);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al generar el recibo: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
              Navigator.pop(context); // Volver a pantalla anterior
            },
            child: Text(
              'Ver Recibo',
              style: GoogleFonts.poppins(),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pop(context); // Volver a pantalla anterior
            },
            child: Text(
              'Cerrar',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  void _onPaymentFailure(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Error en el Pago',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red[400],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: GoogleFonts.poppins(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cerrar',
              style: GoogleFonts.poppins(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processPayment();
            },
            child: Text(
              'Reintentar',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  void _showTransfermovilQR(String qrCode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Pagar con Transfermovil',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(qrCode),
            const SizedBox(height: 16),
            Text(
              'Escanee el código QR con la aplicación Transfermovil',
              style: GoogleFonts.poppins(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _paymentService.cancelPayment(_paymentIntentId!);
              Navigator.pop(context);
            },
            child: Text(
              'Cancelar',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _paymentIntentId == null,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        
        final shouldCancel = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              '¿Cancelar Pago?',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              '¿Está seguro que desea cancelar el pago?',
              style: GoogleFonts.poppins(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'No',
                  style: GoogleFonts.poppins(),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: Text(
                  'Sí, Cancelar',
                  style: GoogleFonts.poppins(),
                ),
              ),
            ],
          ),
        );

        if (shouldCancel == true) {
          if (_paymentIntentId != null) {
            await _paymentService.cancelPayment(_paymentIntentId!);
          }
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: Text(
                'Realizar Pago',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Resumen de la carga
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resumen de Carga',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow('Estación', widget.session.stationName),
                          _buildDetailRow(
                            'Energía',
                            '${widget.session.energyDelivered} kWh',
                          ),
                          _buildDetailRow(
                            'Total a Pagar',
                            '${widget.session.cost} CUP',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Métodos de pago
                  Text(
                    'Seleccione el método de pago',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Lista de métodos de pago
                  ...List.generate(
                    _paymentMethods.length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildPaymentOption(
                        title: _paymentMethods[index]['name'] as String,
                        description: _paymentMethods[index]['description'] as String,
                        icon: _paymentMethods[index]['icon'] as String,
                        value: _paymentMethods[index]['id'] as String,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Error message
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        style: GoogleFonts.poppins(
                          color: Colors.red,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // Botón de pago
                  ElevatedButton(
                    onPressed: _processPayment,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Pagar ${widget.session.cost} CUP',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String description,
    required String icon,
    required String value,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Image.asset(
              icon,
              width: 48,
              height: 48,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value),
            ),
          ],
        ),
      ),
    );
  }
} 
