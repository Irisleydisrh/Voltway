import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/data/datasources/charging/charging_session_simulator.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/presentation/views/payment_methods_view.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';

class ChargingSimulationScreen extends StatefulWidget {
  final String stationId;
  final String stationName;

  const ChargingSimulationScreen({
    super.key,
    required this.stationId,
    required this.stationName,
  });

  @override
  State<ChargingSimulationScreen> createState() => _ChargingSimulationScreenState();
}

class _ChargingSimulationScreenState extends State<ChargingSimulationScreen> {
  final ChargingSessionSimulator _simulator = ChargingSessionSimulator();
  
  ChargingSession? _currentSession;
  Map<String, dynamic>? _currentProgress;
  bool _isLoading = false;
  String? _error;
  
  StreamSubscription? _sessionSubscription;
  StreamSubscription? _progressSubscription;

  // Configuración de simulación
  double _initialBatteryLevel = 25.0;
  double _targetBatteryLevel = 80.0;
  ChargingSimulationType _selectedSimulationType = ChargingSimulationType.complete;
  double _powerKw = 22.0;
  double _pricePerKwh = 0.35;

  @override
  void initState() {
    super.initState();
    _setupStreamListeners();
  }

  @override
  void dispose() {
    _sessionSubscription?.cancel();
    _progressSubscription?.cancel();
    super.dispose();
  }

  void _setupStreamListeners() {
    _sessionSubscription = _simulator.sessionStatusStream.listen((session) {
      setState(() {
        _currentSession = session;
      });

      // Si la sesión se completó, mostrar opciones de pago
      if (session.status == ChargingSessionStatus.completed) {
        _showSessionCompletedDialog(session);
      } else if (session.status == ChargingSessionStatus.failed) {
        _showSessionFailedDialog(session);
      }
    });

    _progressSubscription = _simulator.chargingProgressStream.listen((progress) {
      setState(() {
        _currentProgress = progress;
      });
    });
  }

  Future<void> _startChargingSession() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _simulator.startChargingSession(
        stationId: widget.stationId,
        stationName: widget.stationName,
        userId: 'current_user_id', // TODO: Obtener del AuthViewModel
        vehicleId: 'current_vehicle_id', // TODO: Obtener del VehicleBloc
        initialBatteryLevel: _initialBatteryLevel,
        targetBatteryLevel: _targetBatteryLevel,
        simulationType: _selectedSimulationType,
        customPowerKw: _powerKw,
        customPricePerKwh: _pricePerKwh,
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _stopChargingSession() async {
    try {
      await _simulator.stopChargingSession();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  void _showSessionCompletedDialog(ChargingSession session) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          '¡Sesión Completada!',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            Text(
              'Tu sesión de carga ha sido completada exitosamente:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            _buildSessionSummary(session),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToPayment(session);
            },
            child: Text(
              'Pagar',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _generateReceipt(session);
            },
            child: Text(
              'Ver Recibo',
              style: GoogleFonts.poppins(),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Volver a la pantalla anterior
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

  void _showSessionFailedDialog(ChargingSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Sesión Interrumpida',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              'La sesión de carga fue interrumpida por un error:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            _buildSessionSummary(session),
            const SizedBox(height: 8),
            Text(
              'Si se entregó energía, deberás pagar por el consumo.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          if (session.energyDelivered > 0)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _navigateToPayment(session);
              },
              child: Text(
                'Pagar',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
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

  Widget _buildSessionSummary(ChargingSession session) {
    final duration = session.endTime?.difference(session.startTime) ?? Duration.zero;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• Tiempo total: ${_formatDuration(duration)}'),
        Text('• Energía entregada: ${session.energyDelivered.toStringAsFixed(2)} kWh'),
        Text('• Costo total: ${session.cost.toStringAsFixed(2)} CUP'),
        if (session.metadata != null) ...[
          Text('• Batería inicial: ${session.metadata!['initialBatteryLevel']}%'),
          Text('• Batería final: ${_simulator.currentBatteryLevel.toStringAsFixed(1)}%'),
        ],
      ],
    );
  }

  void _navigateToPayment(ChargingSession session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PaymentMethodsScreen(),
      ),
    );
  }

  Future<void> _generateReceipt(ChargingSession session) async {
    try {
      await _simulator.generateAndShareReceipt();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recibo generado y compartido exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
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
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Simulación de Carga',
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
                // Configuración de simulación
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Configuración de Simulación',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Tipo de simulación
                        Text(
                          'Tipo de Simulación:',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<ChargingSimulationType>(
                          initialValue: _selectedSimulationType,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: ChargingSimulationType.values.map((type) {
                            String label;
                            switch (type) {
                              case ChargingSimulationType.complete:
                                label = 'Carga Completa (hasta objetivo)';
                                break;
                              case ChargingSimulationType.partial:
                                label = 'Carga Parcial (detención automática)';
                                break;
                              case ChargingSimulationType.interrupted:
                                label = 'Carga Interrumpida (simula error)';
                                break;
                            }
                            return DropdownMenuItem(
                              value: type,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSimulationType = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Nivel de batería inicial
                        Text(
                          'Nivel de Batería Inicial: ${_initialBatteryLevel.toStringAsFixed(1)}%',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        Slider(
                          value: _initialBatteryLevel,
                          min: 5.0,
                          max: 50.0,
                          divisions: 45,
                          label: '${_initialBatteryLevel.toStringAsFixed(1)}%',
                          onChanged: (value) {
                            setState(() {
                              _initialBatteryLevel = value;
                              if (_targetBatteryLevel <= value) {
                                _targetBatteryLevel = value + 10;
                              }
                            });
                          },
                        ),

                        // Nivel de batería objetivo
                        Text(
                          'Nivel de Batería Objetivo: ${_targetBatteryLevel.toStringAsFixed(1)}%',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        Slider(
                          value: _targetBatteryLevel,
                          min: _initialBatteryLevel + 10,
                          max: 100.0,
                          divisions: (100 - _initialBatteryLevel - 10).toInt(),
                          label: '${_targetBatteryLevel.toStringAsFixed(1)}%',
                          onChanged: (value) {
                            setState(() {
                              _targetBatteryLevel = value;
                            });
                          },
                        ),

                        // Potencia del cargador
                        Text(
                          'Potencia del Cargador: ${_powerKw.toStringAsFixed(1)} kW',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        Slider(
                          value: _powerKw,
                          min: 7.0,
                          max: 50.0,
                          divisions: 43,
                          label: '${_powerKw.toStringAsFixed(1)} kW',
                          onChanged: (value) {
                            setState(() {
                              _powerKw = value;
                            });
                          },
                        ),

                        // Precio por kWh
                        Text(
                          'Precio por kWh: ${_pricePerKwh.toStringAsFixed(2)} CUP',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        Slider(
                          value: _pricePerKwh,
                          min: 0.20,
                          max: 0.80,
                          divisions: 60,
                          label: '${_pricePerKwh.toStringAsFixed(2)} CUP',
                          onChanged: (value) {
                            setState(() {
                              _pricePerKwh = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Estado actual de la sesión
                if (_currentSession != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estado de la Sesión',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Indicador de progreso de batería
                          if (_currentProgress != null) ...[
                            LinearProgressIndicator(
                              value: (_currentProgress!['batteryLevel'] as double) / 100,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getBatteryColor(_currentProgress!['batteryLevel'] as double),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Batería: ${(_currentProgress!['batteryLevel'] as double).toStringAsFixed(1)}%',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Información de la sesión
                          _buildInfoRow('Estado', _getStatusText(_currentSession!.status)),
                          _buildInfoRow('Energía', '${_currentSession!.energyDelivered.toStringAsFixed(2)} kWh'),
                          _buildInfoRow('Costo', '${_currentSession!.cost.toStringAsFixed(2)} CUP'),
                          _buildInfoRow('Inicio', _formatDateTime(_currentSession!.startTime)),
                          if (_currentSession!.endTime != null)
                            _buildInfoRow('Fin', _formatDateTime(_currentSession!.endTime!)),
                          
                          if (_currentProgress != null) ...[
                            _buildInfoRow('Tiempo', _formatDuration(_currentProgress!['elapsedTime'] as Duration)),
                            if (_selectedSimulationType == ChargingSimulationType.complete)
                              _buildInfoRow('Tiempo Restante', _formatDuration(_currentProgress!['estimatedTimeRemaining'] as Duration)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Botones de control
                if (!_simulator.isSimulating) ...[
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _startChargingSession,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      'Iniciar Simulación',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: _stopChargingSession,
                    icon: const Icon(Icons.stop),
                    label: Text(
                      'Detener Simulación',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _error!,
                      style: GoogleFonts.poppins(color: Colors.red[900]),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(),
          ),
        ],
      ),
    );
  }

  String _getStatusText(ChargingSessionStatus status) {
    switch (status) {
      case ChargingSessionStatus.scheduled:
        return 'Programada';
      case ChargingSessionStatus.inProgress:
        return 'En Progreso';
      case ChargingSessionStatus.completed:
        return 'Completada';
      case ChargingSessionStatus.cancelled:
        return 'Cancelada';
      case ChargingSessionStatus.failed:
        return 'Fallida';
    }
  }

  Color _getBatteryColor(double batteryLevel) {
    if (batteryLevel < 20) return Colors.red;
    if (batteryLevel < 40) return Colors.orange;
    if (batteryLevel < 60) return Colors.yellow;
    if (batteryLevel < 80) return Colors.lightGreen;
    return Colors.green;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
} 
