import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class ActiveChargingScreen extends StatefulWidget {
  final String stationName;
  final String connectorType;
  final double powerKw;

  const ActiveChargingScreen({
    super.key,
    required this.stationName,
    required this.connectorType,
    required this.powerKw,
  });

  @override
  State<ActiveChargingScreen> createState() => _ActiveChargingScreenState();
}

class _ActiveChargingScreenState extends State<ActiveChargingScreen> {
  late Timer _timer;
  Duration _duration = Duration.zero;
  double _energyDelivered = 0.0;
  double _estimatedCost = 0.0;
  final double _pricePerKwh = 0.35; // Precio por kWh
  bool _isCharging = true;
  double _batteryLevel = 45.0; // Nivel de batería simulado
  final double _targetBatteryLevel = 80.0; // Nivel objetivo

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isCharging) {
        setState(() {
          _duration += const Duration(seconds: 1);
          // Calcular la energía entregada basada en la potencia
          _energyDelivered = (widget.powerKw * _duration.inHours) +
              (widget.powerKw * (_duration.inMinutes % 60) / 60);
          _estimatedCost = _energyDelivered * _pricePerKwh;
          
          // Simular incremento de batería
          if (_batteryLevel < _targetBatteryLevel) {
            _batteryLevel += 0.01; // Incremento simulado
          }
        });
      }
    });
  }

  void _toggleCharging() {
    setState(() {
      _isCharging = !_isCharging;
    });
    if (!_isCharging) {
      _showStopChargingDialog();
    }
  }

  void _showStopChargingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '¿Detener la carga?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Estás seguro de que deseas detener la sesión de carga?',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            Text(
              'Resumen de la sesión:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            Text('• Tiempo: ${_formatDuration(_duration)}'),
            Text('• Energía: ${_energyDelivered.toStringAsFixed(2)} kWh'),
            Text('• Costo estimado: \$${_estimatedCost.toStringAsFixed(2)}'),
            Text('• Batería actual: ${_batteryLevel.toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _isCharging = true);
            },
            child: Text(
              'Cancelar',
              style: GoogleFonts.poppins(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishCharging();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Detener',
              style: GoogleFonts.poppins(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _finishCharging() {
    // Aquí se guardaría la sesión en la base de datos
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Sesión Completada',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu sesión de carga ha sido completada:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            Text('• Tiempo total: ${_formatDuration(_duration)}'),
            Text('• Energía entregada: ${_energyDelivered.toStringAsFixed(2)} kWh'),
            Text('• Costo total: \$${_estimatedCost.toStringAsFixed(2)}'),
            Text('• Batería final: ${_batteryLevel.toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pop(context); // Volver al dashboard
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade900,
            ),
            child: Text(
              'Aceptar',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Carga Activa',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(
                    'Información de la Sesión',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estación: ${widget.stationName}'),
                      Text('Conector: ${widget.connectorType}'),
                      Text('Potencia: ${widget.powerKw} kW'),
                      Text('Precio: \$$_pricePerKwh/kWh'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK', style: GoogleFonts.poppins()),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Información de la estación
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.ev_station,
                          color: Colors.blue.shade900,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.stationName,
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${widget.connectorType} • ${widget.powerKw} kW',
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Indicador de batería
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: CircularProgressIndicator(
                          value: _batteryLevel / 100,
                          strokeWidth: 12,
                          backgroundColor: Colors.grey[200],
                          color: _isCharging ? Colors.green : Colors.red,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_batteryLevel.toStringAsFixed(1)}%',
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: _isCharging ? Colors.green : Colors.red,
                            ),
                          ),
                          Text(
                            _isCharging ? 'Cargando' : 'Detenido',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: _isCharging ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Detalles de la sesión
                Expanded(
                  child: Column(
                    children: [
                      _buildInfoCard(
                        'Tiempo',
                        _formatDuration(_duration),
                        Icons.timer,
                        Colors.blue,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        'Energía',
                        '${_energyDelivered.toStringAsFixed(2)} kWh',
                        Icons.bolt,
                        Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        'Costo Estimado',
                        '\$${_estimatedCost.toStringAsFixed(2)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        'Potencia',
                        '${widget.powerKw} kW',
                        Icons.speed,
                        Colors.purple,
                      ),
                    ],
                  ),
                ),
                
                // Botón de control
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _toggleCharging,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCharging ? Colors.red : Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isCharging ? Icons.stop : Icons.play_arrow,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isCharging ? 'Detener Carga' : 'Reanudar Carga',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 
