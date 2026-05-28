import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/repositories/station_repository.dart';

class StationsMapController {
  final StationRepository stationRepository;

  List<Station> stations = [];
  List<Station> operationalStations = [];
  List<Station> availableStations = [];
  List<Station> occupiedStations = [];
  List<Station> offlineStations = [];

  bool hasStations = false;
  bool showEmptyMessage = false;
  String? errorMessage;

  StationsMapController({required this.stationRepository});

  Future<void> showStationsMap() async {
    try {
      // 1. Obtener estaciones
      final result = await stationRepository.getStationsByFilters(); // Fetch all or filter? Original was getAvailableStations?
      // Assuming getAvailableStations returned all operational ones?
      // Let's use getStationsByFilters() which returns all if no filters.

      result.fold(
          (failure) {
            hasStations = false;
            showEmptyMessage = true;
            errorMessage = "Error al cargar las estaciones: $failure";
          },
          (stationsList) {
            stations = stationsList;

            // 2. Verificar si hay estaciones
            if (stations.isEmpty) {
              hasStations = false;
              showEmptyMessage = true;
              return;
            }

            // 3. Procesar estaciones
            hasStations = true;
            showEmptyMessage = false;

            // Limpiar listas
            operationalStations.clear();
            availableStations.clear();
            occupiedStations.clear();
            offlineStations.clear();

            // 4. Verificar estado de cada estación
            for (var station in stations) {
              if (station.currentStatus != 'offline') { // Assuming logic for operational
                operationalStations.add(station);
                if (station.currentStatus == 'available') {
                  availableStations.add(station);
                } else {
                  occupiedStations.add(station);
                }
              } else {
                offlineStations.add(station);
              }
            }
          }
      );
    } catch (e) {
      hasStations = false;
      showEmptyMessage = true;
      errorMessage = "Error al cargar el mapa: $e";
    }
  }
}
