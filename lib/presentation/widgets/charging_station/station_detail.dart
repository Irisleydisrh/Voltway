import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart'; // Para LatLng
import 'package:url_launcher/url_launcher.dart';

import 'package:voltway/domain/entities/charging_station_model.dart';
import 'package:voltway/presentation/widgets/custom_button.dart';

class StationDetail extends StatefulWidget {
  final ChargingStation station;
  final VoidCallback onReserve;
  final VoidCallback onNavigate;

  const StationDetail({
    super.key,
    required this.station,
    required this.onReserve,
    required this.onNavigate,
  });

  @override
  State<StationDetail> createState() => _StationDetailState();
}

class _StationDetailState extends State<StationDetail> {
  late ChargingStation _currentStation;
  Timer? _updateTimer;

  // Estado de carga
  bool _isCharging = false;
  String _chargingStatusMessage = '';

  @override
  void initState() {
    super.initState();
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
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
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
        'https://www.openstreetmap.org/directions?engine=osrm_car&route=${currentPosition.latitude},${currentPosition.longitude};${_currentStation.location.latitude},${_currentStation.location.longitude}';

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

  Widget _buildStatusChip(BuildContext context) {
    final theme = Theme.of(context);
    Color color;
    String text;

    switch (_currentStation.status) {
      case StationStatus.available:
        color = Colors.green;
        text = 'Disponible';
        break;
      case StationStatus.partiallyOccupied:
        color = Colors.orange;
        text = 'Parcialmente Ocupada';
        break;
      case StationStatus.full:
        color = Colors.red;
        text = 'Llena';
        break;
      case StationStatus.maintenance:
        color = Colors.grey;
        text = 'Mantenimiento';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectorTile(BuildContext context, Connector connector) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.power,
          color: connector.isAvailable ? Colors.green : Colors.grey,
        ),
        title: Text(
          'Tipo ${connector.type.toString().split('.').last.toUpperCase()}',
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(
          '${connector.power} kW',
          style: theme.textTheme.bodyMedium,
        ),
        trailing: connector.currentPrice != null
            ? Text(
                '\$${connector.currentPrice!.toStringAsFixed(2)}/kWh',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                ),
              )
            : null,
      ),
    );
  }

  Color _getStatusColor(StationStatus status) {
    switch (status) {
      case StationStatus.available:
        return Colors.green;
      case StationStatus.partiallyOccupied:
        return Colors.orange;
      case StationStatus.full:
        return Colors.red;
      case StationStatus.maintenance:
        return Colors.grey;
      }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 300,
            child: FlutterMap(
              mapController: MapController(),
              options: MapOptions(
                initialCenter: _currentStation.location,
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      width: 40.0,
                      height: 40.0,
                      point: _currentStation.location,
                      child: Icon(
                        Icons.location_pin,
                        color: _getStatusColor(_currentStation.status),
                        size: 40.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _currentStation.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _buildStatusChip(context),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Conectores (${_currentStation.connectors.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _currentStation.connectors.length,
                  itemBuilder: (context, index) {
                    final connector = _currentStation.connectors[index];
                    return _buildConnectorTile(context, connector);
                  },
                ),
                const SizedBox(height: 16),
                if (_currentStation.status == StationStatus.available ||
                    _currentStation.status == StationStatus.partiallyOccupied)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomButton(
                        text: _isCharging ? 'Detener Carga' : 'Iniciar Carga',
                        onPressed: _toggleCharging,
                        type: _isCharging
                            ? ButtonType.outline
                            : ButtonType.primary,
                        icon: _isCharging ? Icons.stop : Icons.play_arrow,
                      ),
                      if (_chargingStatusMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _chargingStatusMessage,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _isCharging ? Colors.green : Colors.red,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Navegar',
                        onPressed: launchMaps,
                        type: ButtonType.secondary,
                        icon: Icons.navigation,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomButton(
                        text: 'Reservar',
                        onPressed: widget.onReserve,
                        type: ButtonType.primary,
                        icon: Icons.calendar_today,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
