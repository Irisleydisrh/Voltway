import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:voltway/presentation/widgets/charging_station/station_details_sheet.dart';
import 'package:voltway/domain/repositories/station_repository.dart';
import '../../domain/entities/station.dart' as domain;
import '../../domain/entities/location.dart' as domain_loc;
import 'package:voltway/injection_container.dart';

enum StationStatus {
  available, // Verde
  partiallyOccupied, // Amarillo
  full, // Rojo
  maintenance // Rojo
}

class ChargingStation {
  final String id;
  final String name;
  final LatLng location;
  final List<String> connectors;
  final int totalSpots;
  int availableSpots;
  int estimatedWaitTime;
  StationStatus status;
  final bool isFastCharging;
  final bool allowsReservation;

  ChargingStation({
    required this.id,
    required this.name,
    required this.location,
    required this.connectors,
    required this.totalSpots,
    required this.availableSpots,
    required this.estimatedWaitTime,
    required this.status,
    required this.isFastCharging,
    required this.allowsReservation,
  });
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<List<domain.Station>>? _stationsSubscription;
  Position? _currentPosition;
  final List<Marker> _markers = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _stationsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    try {
      final permission = await Permission.location.request();
      if (permission.isGranted) {
        await _getCurrentLocation();
        _subscribeToStations(); // Call independently of location for now, or depend on it
      } else {
        setState(() {
          _error = 'Se requiere permiso de ubicación para mostrar las estaciones cercanas';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al inicializar el mapa: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return false;
      setState(() {
        _error = 'Por favor activa el servicio de ubicación';
        _isLoading = false;
      });
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return false;
        setState(() {
          _error = 'Permiso de ubicación denegado';
          _isLoading = false;
        });
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return false;
      setState(() {
        _error = 'Permiso de ubicación denegado permanentemente. Por favor habilítalo en ajustes.';
        _isLoading = false;
      });
      return false;
    }

    return true;
  }

  Future<void> _getCurrentLocation() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _mapController.move(
            LatLng(position.latitude, position.longitude),
            15.0,
          );
        });
        // We can re-subscribe here if we want to search based on new location
        _subscribeToStations();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al obtener la ubicación actual: $e';
        });
      }
    }
  }

  void _subscribeToStations() {
    _stationsSubscription?.cancel();
    
    // Default location if none found (e.g. Center of Havana or current map center)
    // But StationRepo needs generic 'watchStations' usually, or we pass a large radius?
    // Using 50km radius from current position or default
    final lat = _currentPosition?.latitude ?? 23.1136;
    final lng = _currentPosition?.longitude ?? -82.3666;

    final repository = getIt<StationRepository>();
    
    // watchNearbyStations expects Location entity
    final location = domain_loc.Location(latitude: lat, longitude: lng);
    
    _stationsSubscription = repository
        .watchNearbyStations(location, 50.0) // 50km radius
        .listen((stations) {
      _updateStations(stations);
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _error = 'Error al cargar las estaciones: $error';
        });
      }
    });
  }

  Future<void> _searchStations(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      _subscribeToStations();
      return;
    }

    _stationsSubscription?.cancel();
    setState(() {
      _isLoading = true;
      _error = '';
    });

    final repository = getIt<StationRepository>();
    final result = await repository.searchStations(trimmedQuery);

    if (!mounted) return;

    result.fold(
      (error) {
        setState(() {
          _error = 'Error al buscar estaciones: $error';
          _isLoading = false;
        });
      },
      _updateStations,
    );
  }

  void _updateStations(List<domain.Station> stations) {
    // Map domain.Station to local ChargingStation model
    final viewModels = stations.map((s) {
      return ChargingStation(
        id: s.id,
        name: s.name,
        location: LatLng(s.location.latitude, s.location.longitude),
        connectors: s.chargingPoints.map((cp) => cp.type).toSet().toList(), // Unique types
        totalSpots: s.chargingPoints.length, // Assuming 1 point = 1 spot? Or should use availableChargingPoints count?
        // Logic for available spots: check how many are 'available'
        availableSpots: s.chargingPoints.where((p) => p.isAvailable).length,
        estimatedWaitTime: 0, // Not in domain model currently?
        status: _mapStatus(s.currentStatus ?? 'available'),
        isFastCharging: s.chargingPoints.any((p) => p.isFastCharging),
        allowsReservation: true, // Not in domain model? Assume true or add field
      );
    }).toList();

    _updateMarkers(viewModels);
  }

  StationStatus _mapStatus(String status) {
     switch (status.toLowerCase()) {
      case 'available': return StationStatus.available;
      case 'partially_occupied': return StationStatus.partiallyOccupied;
      case 'full': return StationStatus.full;
      case 'maintenance': return StationStatus.maintenance;
      default: return StationStatus.available;
     }
  }

  void _updateMarkers(List<ChargingStation> stations) {
    final markers = stations.map((station) {
      return Marker(
        point: station.location,
        width: 35,
        height: 35,
        child: GestureDetector(
          onTap: () => _showStationDetails(station),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _getStatusColor(station.status),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.ev_station,
                  color: _getStatusColor(station.status),
                  size: 18,
                ),
              ),
              const SizedBox(height: 1),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  '${station.availableSpots}/${station.totalSpots}',
                  style: GoogleFonts.poppins(
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();

    if (mounted) {
      setState(() {
        _markers.clear();
        _markers.addAll(markers);
        _isLoading = false;
      });
    }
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

  void _showStationDetails(ChargingStation station) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: StationDetailsSheet(
          station: {
            'id': station.id,
            'name': station.name,
            'location': {
              'latitude': station.location.latitude,
              'longitude': station.location.longitude,
            },
            'connectors': station.connectors,
            'totalSpots': station.totalSpots,
            'availableSpots': station.availableSpots,
            'estimatedWaitTime': station.estimatedWaitTime,
            'status': station.status.toString().split('.').last,
            'isFastCharging': station.isFastCharging,
            'allowsReservation': station.allowsReservation,
          },
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[400],
              ),
              const SizedBox(height: 16),
              Text(
                _error,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.red[400],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeMap,
                child: Text(
                  'Reintentar',
                  style: GoogleFonts.poppins(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentPosition != null
                ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                : const LatLng(23.1136, -82.3666), // La Habana
            initialZoom: 15.0,
            onTap: (_, __) {
              // Cerrar cualquier panel abierto
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.app',
            ),
            MarkerLayer(markers: _markers),
            if (_currentPosition != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                    ),
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.blue,
                      size: 30,
                    ),
                  ),
                ],
              ),
          ],
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Buscar estaciones...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            // TODO: Implementar búsqueda
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          _searchStations(_searchController.text);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Leyenda de colores
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estado de Estaciones',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildLegendItem(Colors.green, 'Disponible'),
                      _buildLegendItem(Colors.orange, 'Parcial'),
                      _buildLegendItem(Colors.red, 'Completa'),
                      _buildLegendItem(Colors.grey, 'Mantenimiento'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white, width: 1),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
