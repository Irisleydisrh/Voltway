import 'dart:async';
import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/entities/charging_point.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';
import 'package:voltway/presentation/views/payment_view.dart';

class ChargingControlScreen extends StatefulWidget {
  final Station station;
  final ChargingPoint chargingPoint;

  const ChargingControlScreen({
    super.key,
    required this.station,
    required this.chargingPoint,
  });

  @override
  State<ChargingControlScreen> createState() => _ChargingControlScreenState();
}

class _ChargingControlScreenState extends State<ChargingControlScreen> {
  bool _isCharging = false;
  bool _isLoading = false;
  ChargingSession? _currentSession;
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  double _energyDelivered = 0.0;
  double _estimatedCost = 0.0;

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkExistingSession() async {
    setState(() => _isLoading = true);
    try {
      // TODO: Implementar verificación de sesión existente
      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      _showError('Error al verificar la sesión: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startCharging() async {
    setState(() => _isLoading = true);
    try {
      // Crear nueva sesión de carga
      _currentSession = ChargingSession(
        id: 'session_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'current_user_id', // TODO: Obtener del AuthViewModel
        vehicleId: 'current_vehicle_id', // TODO: Obtener del VehicleBloc
        stationId: widget.station.id,
        stationName: widget.station.name,
        startTime: DateTime.now(),
        status: ChargingSessionStatus.inProgress,
        energyDelivered: 0.0,  // Initial value
        cost: 0.0,  // Initial value
        transactionId: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      );

      // Iniciar temporizador
      _timer = Timer.periodic(const Duration(seconds: 1), _updateChargingStatus);

      setState(() {
        _isCharging = true;
        _isLoading = false;
      });
    } catch (e) {
      _showError('Error al iniciar la carga: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _stopCharging() async {
    setState(() => _isLoading = true);
    try {
      _timer?.cancel();

      // Actualizar sesión
      _currentSession = _currentSession?.copyWith(
        endTime: DateTime.now(),
        energyDelivered: _energyDelivered,
        cost: _estimatedCost,
        status: ChargingSessionStatus.completed,
      );

      setState(() {
        _isCharging = false;
        _isLoading = false;
      });

      // Navegar a la pantalla de pago
      if (_currentSession != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(session: _currentSession!),
          ),
        );
      }
    } catch (e) {
      _showError('Error al detener la carga: $e');
      setState(() => _isLoading = false);
    }
  }

  void _updateChargingStatus(Timer timer) {
    if (!_isCharging) return;

    setState(() {
      _elapsedTime += const Duration(seconds: 1);
      
      // Simular entrega de energía (en la realidad esto vendría del hardware)
      _energyDelivered = widget.chargingPoint.power * _elapsedTime.inHours;
      
      // Calcular costo
      _estimatedCost = _energyDelivered * (widget.chargingPoint.pricePerKwh ?? 0);
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Control de Carga',
          style: GoogleFonts.poppins(
            fontSize: 20,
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
                // Información de la estación
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.station.name,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.station.address,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Información del punto de carga
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Punto de Carga',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Tipo', widget.chargingPoint.type),
                        _buildDetailRow(
                          'Potencia',
                          '${widget.chargingPoint.power} kW',
                        ),
                        _buildDetailRow(
                          'Tarifa',
                          '${widget.chargingPoint.pricePerKwh ?? 0} CUP/kWh',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Estado de la carga
                if (_isCharging) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estado de la Carga',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow(
                            'Tiempo',
                            '${_elapsedTime.inHours}:${_elapsedTime.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_elapsedTime.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                          ),
                          _buildDetailRow(
                            'Energía',
                            '${_energyDelivered.toStringAsFixed(2)} kWh',
                          ),
                          _buildDetailRow(
                            'Costo Estimado',
                            '${_estimatedCost.toStringAsFixed(2)} CUP',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Botón de control
                ElevatedButton(
                  onPressed: _isCharging ? _stopCharging : _startCharging,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: _isCharging ? Colors.red : Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isCharging ? 'Detener Carga' : 'Iniciar Carga',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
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
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
} 
