import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart'; // Para LatLng
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/presentation/views/reserve_charging_view.dart';
import 'package:voltway/presentation/widgets/custom_button.dart';
import 'package:voltway/presentation/views/charging_simulation_view.dart';

class StationDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> station;

  const StationDetailsSheet({
    super.key,
    required this.station,
  });

  @override
  State<StationDetailsSheet> createState() => _StationDetailsSheetState();
}

class _StationDetailsSheetState extends State<StationDetailsSheet> {
  late Map<String, dynamic> _currentStation;
  Timer? _updateTimer;

  // Estado de carga
  bool _isCharging = false;
  // ignore: unused_field
  String _chargingStatusMessage = '';

  @override
  void initState() {
    super.initState();
    print(
        'DEBUG: StationDetailsSheet inicializado con estación: ${widget.station['name']}');
    _currentStation = widget.station;
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _startRealTimeUpdates() {
    _updateTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _updateStationStatus();
    });
  }

  void _updateStationStatus() {
    setState(() {
      _currentStation = widget.station;
    });
  }

  // Simulación del envío de comando para iniciar carga
  Future<void> _sendStartCommand() async {
    // Aquí pones la lógica real para enviar comando (Bluetooth, etc.)
    await Future.delayed(const Duration(seconds: 1)); // Simula demora
    setState(() {
      _isCharging = true;
      _chargingStatusMessage = 'Carga iniciada correctamente';
    });
  }

  // Simulación del envío de comando para detener carga
  Future<void> _sendStopCommand() async {
    // Aquí pones la lógica real para detener la carga
    await Future.delayed(const Duration(seconds: 1)); // Simula demora
    setState(() {
      _isCharging = false;
      _chargingStatusMessage = 'Carga detenida';
    });
  }

  // Función para manejar el botón de carga
  Future<void> _toggleCharging() async {
    if (_isCharging) {
      await _sendStopCommand();
    } else {
      await _sendStartCommand();
    }
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor activa el servicio de ubicación')),
      );
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Permiso de ubicación denegado permanentemente. Por favor habilítalo en ajustes.')),
      );
      return false;
    }

    return true;
  }

  Future<LatLng?> _getCurrentPosition() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high));
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Error al obtener ubicación: $e');
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo obtener la ubicación actual')),
      );
      return null;
    }
  }

  Future<void> launchMaps() async {
    final currentPosition = await _getCurrentPosition();
    if (currentPosition == null) return;

    final url =
        'https://www.openstreetmap.org/directions?engine=osrm_car&route=${currentPosition.latitude},${currentPosition.longitude};${_currentStation['location']['latitude']},${_currentStation['location']['longitude']}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No se pudo abrir la aplicación de mapas')),
      );
    }
  }

  void _openReservationScreen() {
    // Usar la pantalla de reserva original
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReserveChargingScreen(
          station: _currentStation,
        ),
      ),
    );
  }

  void _openChargingSimulation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChargingSimulationScreen(
          stationId: _currentStation['id'],
          stationName: _currentStation['name'],
        ),
      ),
    );
  }

  // TODO: Use when status chip UI is needed
  // ignore: unused_element
  Widget _buildStatusChip(BuildContext context) {
    final theme = Theme.of(context);
    Color color = Colors.grey;
    String text = 'Desconocido';

    switch (_currentStation['status']) {
      case 'available':
        color = Colors.green;
        text = 'Disponible';
        break;
      case 'partiallyOccupied':
        color = Colors.orange;
        text = 'Parcialmente Ocupada';
        break;
      case 'full':
        color = Colors.red;
        text = 'Llena';
        break;
      case 'maintenance':
        color = Colors.grey;
        text = 'Mantenimiento';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    final status = _currentStation['status'] as String;
    switch (status.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'charging':
        return Colors.orange;
      case 'maintenance':
        return Colors.red;
      case 'offline':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    final status = _currentStation['status'] as String;
    switch (status.toLowerCase()) {
      case 'available':
        return 'Disponible';
      case 'charging':
        return 'En Carga';
      case 'maintenance':
        return 'Mantenimiento';
      case 'offline':
        return 'Fuera de Servicio';
      default:
        return 'Desconocido';
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Remove print when proper logging is implemented
    // ignore: avoid_print
    print('DEBUG: StationDetailsSheet build ejecutándose');

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle para arrastrar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Contenido principal
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título de la estación
                  Text(
                    _currentStation['name'] ?? 'Estación de Carga',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Estado de la estación
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _getStatusColor(),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _getStatusText(),
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: _getStatusColor(),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Información de conectores
                  _buildConnectorsInfo(),
                  const SizedBox(height: 20),

                  // Información de disponibilidad
                  _buildAvailabilityInfo(),
                  const SizedBox(height: 20),

                  // Botones de acción
                  _buildActionButtons(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectorsInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Conectores:',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: (_currentStation['connectors'] as List).map((connector) {
            return Chip(
              label: Text(
                connector as String,
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor:
                  Theme.of(context).primaryColor.withValues(alpha: 0.1),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAvailabilityInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Información de Disponibilidad:',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          Icons.ev_station,
          'Disponibles',
          '${_currentStation['availableSpots']}/${_currentStation['totalSpots']}',
        ),
        _buildInfoRow(
          Icons.timer,
          'Espera',
          '${_currentStation['estimatedWaitTime']} min',
        ),
        _buildInfoRow(
          Icons.power,
          'Tipo',
          _currentStation['isFastCharging'] ? 'Rápida' : 'Normal',
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Primera fila de botones
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: _isCharging ? 'Detener' : 'Iniciar',
                onPressed: _toggleCharging,
                type: _isCharging ? ButtonType.outline : ButtonType.primary,
                icon: _isCharging ? Icons.stop : Icons.play_arrow,
                height: 40.0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomButton(
                text: 'Simular',
                onPressed: _openChargingSimulation,
                type: ButtonType.secondary,
                icon: Icons.science,
                height: 40.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Segunda fila de botones
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Navegar',
                onPressed: launchMaps,
                type: ButtonType.secondary,
                icon: Icons.navigation,
                height: 40.0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomButton(
                text: 'Reservar',
                onPressed: _openReservationScreen,
                type: ButtonType.primary,
                icon: Icons.calendar_today,
                height: 40.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
