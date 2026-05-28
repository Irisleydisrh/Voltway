import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/data/datasources/charging/charging_session_simulator.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/presentation/views/payment_methods_view.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';

class ChargingDemoScreen extends StatefulWidget {
  const ChargingDemoScreen({super.key});

  @override
  State<ChargingDemoScreen> createState() => _ChargingDemoScreenState();
}

class _ChargingDemoScreenState extends State<ChargingDemoScreen> {
  final ChargingSessionSimulator _simulator = ChargingSessionSimulator();
  
  ChargingSession? _currentSession;
  Map<String, dynamic>? _currentProgress;
  bool _isLoading = false;
  String? _error;
  
  StreamSubscription? _sessionSubscription;
  StreamSubscription? _progressSubscription;

  // Configuración de demostración
  final List<Map<String, dynamic>> _demoScenarios = [
    {
      'title': 'Carga Completa',
      'description': 'Simula una carga completa desde 20% hasta 80%',
      'type': ChargingSimulationType.complete,
      'initialBattery': 20.0,
      'targetBattery': 80.0,
      'powerKw': 22.0,
      'pricePerKwh': 0.35,
      'color': Colors.green,
    },
    {
      'title': 'Carga Parcial',
      'description': 'Simula una carga que se detiene automáticamente',
      'type': ChargingSimulationType.partial,
      'initialBattery': 30.0,
      'targetBattery': 70.0,
      'powerKw': 22.0,
      'pricePerKwh': 0.35,
      'color': Colors.blue,
    },
    {
      'title': 'Carga Interrumpida',
      'description': 'Simula una carga que falla por error técnico',
      'type': ChargingSimulationType.interrupted,
      'initialBattery': 15.0,
      'targetBattery': 60.0,
      'powerKw': 22.0,
      'pricePerKwh': 0.35,
      'color': Colors.orange,
    },
    {
      'title': 'Carga Rápida',
      'description': 'Simula una carga rápida de 50kW',
      'type': ChargingSimulationType.complete,
      'initialBattery': 10.0,
      'targetBattery': 90.0,
      'powerKw': 50.0,
      'pricePerKwh': 0.50,
      'color': Colors.purple,
    },
  ];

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

  Future<void> _startDemoScenario(Map<String, dynamic> scenario) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _simulator.startChargingSession(
        stationId: 'demo_station_001',
        stationName: 'Estación de Demostración',
        userId: 'demo_user_001',
        vehicleId: 'demo_vehicle_001',
        initialBatteryLevel: scenario['initialBattery'],
        targetBatteryLevel: scenario['targetBattery'],
        simulationType: scenario['type'],
        customPowerKw: scenario['powerKw'],
        customPricePerKwh: scenario['pricePerKwh'],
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

  Future<void> _stopCurrentSession() async {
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
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '¡Sesión Completada!',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu sesión de carga ha sido completada exitosamente:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            _buildSessionSummary(session),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ahora puedes proceder al pago y generar tu recibo digital.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.green[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _navigateToPayment(session);
            },
            icon: const Icon(Icons.payment),
            label: Text(
              'Pagar Ahora',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _generateReceipt(session);
            },
            icon: const Icon(Icons.receipt),
            label: Text(
              'Ver Recibo',
              style: GoogleFonts.poppins(),
            ),
          ),
          TextButton(
            onPressed: () {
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

  void _showSessionFailedDialog(ChargingSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.orange, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sesión Interrumpida',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La sesión de carga fue interrumpida por un error técnico:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            _buildSessionSummary(session),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Si se entregó energía, deberás pagar por el consumo realizado.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (session.energyDelivered > 0)
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _navigateToPayment(session);
              },
              icon: const Icon(Icons.payment),
              label: Text(
                'Pagar Consumo',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ),
          TextButton(
            onPressed: () {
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
        _buildSummaryRow('⏱️ Tiempo total', _formatDuration(duration)),
        _buildSummaryRow('⚡ Energía entregada', '${session.energyDelivered.toStringAsFixed(2)} kWh'),
        _buildSummaryRow('💰 Costo total', '${session.cost.toStringAsFixed(2)} CUP'),
        if (session.metadata != null) ...[
          _buildSummaryRow('🔋 Batería inicial', '${session.metadata!['initialBatteryLevel']}%'),
          _buildSummaryRow('🔋 Batería final', '${_simulator.currentBatteryLevel.toStringAsFixed(1)}%'),
        ],
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins()),
          Text(
            value,
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
        ],
      ),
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
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                const Text('Recibo generado y compartido exitosamente'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Text('Error al generar el recibo: $e'),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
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
          'Demostración de Carga',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header informativo
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[50]!, Colors.blue[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.science,
                        size: 48,
                        color: Colors.blue[600],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Simulador de Sesiones de Carga',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Prueba diferentes escenarios de carga, pago y generación de recibos',
                        style: GoogleFonts.poppins(
                          color: Colors.blue[700],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Escenarios de demostración
                Text(
                  'Escenarios de Demostración',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ..._demoScenarios.map((scenario) => _buildScenarioCard(scenario)),

                const SizedBox(height: 24),

                // Estado actual de la sesión
                if (_currentSession != null) ...[
                  Text(
                    'Estado de la Sesión Actual',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCurrentSessionCard(),
                  const SizedBox(height: 16),
                ],

                // Botón para detener sesión actual
                if (_simulator.isSimulating) ...[
                  ElevatedButton.icon(
                    onPressed: _stopCurrentSession,
                    icon: const Icon(Icons.stop),
                    label: Text(
                      'Detener Sesión Actual',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: GoogleFonts.poppins(color: Colors.red[900]),
                          ),
                        ),
                      ],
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

  Widget _buildScenarioCard(Map<String, dynamic> scenario) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scenario['color'].withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.ev_station,
                    color: scenario['color'],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scenario['title'],
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        scenario['description'],
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Detalles del escenario
            Row(
              children: [
                Expanded(
                  child: _buildScenarioDetail('🔋 Batería', '${scenario['initialBattery']}% → ${scenario['targetBattery']}%'),
                ),
                Expanded(
                  child: _buildScenarioDetail('⚡ Potencia', '${scenario['powerKw']} kW'),
                ),
                Expanded(
                  child: _buildScenarioDetail('💰 Precio', '${scenario['pricePerKwh']} CUP/kWh'),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _simulator.isSimulating ? null : () => _startDemoScenario(scenario),
              icon: const Icon(Icons.play_arrow),
              label: Text(
                'Iniciar Simulación',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: scenario['color'],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScenarioDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentSessionCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.electric_car,
                  color: _getStatusColor(_currentSession!.status),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Sesión en Progreso',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_currentSession!.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(_currentSession!.status),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(_currentSession!.status),
                    ),
                  ),
                ),
              ],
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
            _buildInfoRow('⚡ Energía', '${_currentSession!.energyDelivered.toStringAsFixed(2)} kWh'),
            _buildInfoRow('💰 Costo', '${_currentSession!.cost.toStringAsFixed(2)} CUP'),
            _buildInfoRow('🕐 Inicio', _formatDateTime(_currentSession!.startTime)),
            
            if (_currentProgress != null) ...[
              _buildInfoRow('⏱️ Tiempo', _formatDuration(_currentProgress!['elapsedTime'] as Duration)),
              if (_currentSession!.metadata != null && 
                  _currentSession!.metadata!['simulationType'] == 'ChargingSimulationType.complete')
                _buildInfoRow('⏳ Restante', _formatDuration(_currentProgress!['estimatedTimeRemaining'] as Duration)),
            ],
          ],
        ),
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
            label,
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

  Color _getStatusColor(ChargingSessionStatus status) {
    switch (status) {
      case ChargingSessionStatus.scheduled:
        return Colors.blue;
      case ChargingSessionStatus.inProgress:
        return Colors.green;
      case ChargingSessionStatus.completed:
        return Colors.green;
      case ChargingSessionStatus.cancelled:
        return Colors.grey;
      case ChargingSessionStatus.failed:
        return Colors.orange;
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
