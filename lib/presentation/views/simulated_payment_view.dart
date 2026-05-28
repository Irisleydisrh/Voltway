import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/data/datasources/simulated_payment_service.dart';

class SimulatedPaymentScreen extends StatefulWidget {
  final ChargingSession session;

  const SimulatedPaymentScreen({
    super.key,
    required this.session,
  });

  @override
  State<SimulatedPaymentScreen> createState() => _SimulatedPaymentScreenState();
}

class _SimulatedPaymentScreenState extends State<SimulatedPaymentScreen> {
  final _paymentService = SimulatedPaymentService();
  bool _isLoading = false;
  String? _error;
  String? _selectedPaymentMethod;
  String? _paymentId;
  StreamSubscription? _paymentStatusSubscription;

  @override
  void initState() {
    super.initState();
    _setupPaymentStatusListener();
  }

  @override
  void dispose() {
    _paymentStatusSubscription?.cancel();
    super.dispose();
  }

  void _setupPaymentStatusListener() {
    _paymentStatusSubscription = _paymentService.paymentStatusStream.listen((status) {
      if (status['paymentId'] == _paymentId) {
        _handlePaymentStatus(status);
      }
    });
  }

  void _handlePaymentStatus(Map<String, dynamic> status) {
    final paymentStatus = status['status'] as String;
    final message = status['message'] as String;

    if (paymentStatus == PaymentStatus.completed.toString()) {
      _showSuccessDialog(message);
    } else if (paymentStatus == PaymentStatus.failed.toString()) {
      _showErrorDialog(message);
    } else if (paymentStatus == PaymentStatus.cancelled.toString()) {
      _showCancelledDialog(message);
    }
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
      final result = await _paymentService.createPayment(
        session: widget.session,
        paymentMethod: _selectedPaymentMethod!,
      );

      _paymentId = result['paymentId'] as String;

      if (result['type'] == 'qr') {
        _paymentService.showQrDialog(context, result['qrData'] as Map<String, dynamic>);
      } else {
        await _paymentService.redirectToPaymentGateway(result['redirectUrl'] as String);
      }

      // Iniciar procesamiento del pago
      _paymentService.processPayment(_paymentId!);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(String message) {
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
              message,
              style: GoogleFonts.poppins(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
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

  void _showErrorDialog(String message) {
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

  void _showCancelledDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Pago Cancelado',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cancel_outlined,
              color: Colors.orange[400],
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
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pago',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Detalles de la sesión
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Detalles de la Carga',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Estación', widget.session.stationName),
                        _buildDetailRow('Energía', '${widget.session.energyDelivered} kWh'),
                        _buildDetailRow('Duración', '${widget.session.endTime?.difference(widget.session.startTime).inMinutes ?? 0} min'),
                        _buildDetailRow('Costo', '${widget.session.cost} CUP'),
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

                // QR Payment
                _buildPaymentMethodCard(
                  title: 'Pago con QR',
                  subtitle: 'Escanea el código QR con tu aplicación de pago',
                  icon: Icons.qr_code,
                  value: 'qr',
                ),
                const SizedBox(height: 12),

                // Payment Gateway
                _buildPaymentMethodCard(
                  title: 'Pasarela de Pago',
                  subtitle: 'Serás redirigido a la pasarela de pago',
                  icon: Icons.payment,
                  value: 'gateway',
                ),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: GoogleFonts.poppins(
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 24),

                // Botón de pago
                ElevatedButton(
                  onPressed: _isLoading ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Procesando...'
                        : 'Pagar ${widget.session.cost} CUP',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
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

  Widget _buildPaymentMethodCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return Card(
      color: isSelected ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : null,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedPaymentMethod = value;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Theme.of(context).primaryColor : null,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
} 
