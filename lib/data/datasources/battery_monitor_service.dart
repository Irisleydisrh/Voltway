import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:voltway/domain/repositories/station_repository.dart';
import 'package:voltway/domain/entities/location.dart';
import 'package:get_it/get_it.dart';

class BatteryMonitorService {
  static const platform = MethodChannel('battery_channel');
  final _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final _stationRepository = GetIt.instance<StationRepository>();
  static const double _searchRadiusKm = 5.0;
  
  Future<void> initialize() async {
    await _notificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
  }

  Future<void> startMonitoring() async {
    await checkBatteryStatus();
  }

  Future<void> checkBatteryStatus() async {
    try {
      final int batteryLevel = await platform.invokeMethod('getBatteryLevel') ?? 0;
      if (batteryLevel <= 20) {
        await _showLowBatteryNotification();
        await _findNearbyChargingStations();
      }
    } on PlatformException {
      // Handle platform errors
    }
  }

  Future<void> _showLowBatteryNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'battery_channel',
      'Battery Alerts',
      channelDescription: 'Alerts for low battery',
      importance: Importance.high,
    );

    await _notificationsPlugin.show(
      0,
      'Batería Baja',
      'Tu batería está por debajo del 20%. Encuentra una estación cercana.',
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> _findNearbyChargingStations() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      debugPrint('Buscando estaciones cercanas en: ${position.latitude}, ${position.longitude}');
      
      final result = await _stationRepository.getNearbyStations(
        Location(latitude: position.latitude, longitude: position.longitude),
        _searchRadiusKm,
      );
      
      result.fold(
        (error) => debugPrint('Error al buscar estaciones: $error'),
        (stations) async {
          if (stations.isNotEmpty) {
            await _showNearbyStationsNotification(stations.length);
          } else {
            await _showNoStationsNotification();
          }
        },
      );
    } catch (e) {
      debugPrint('Error al buscar estaciones: $e');
    }
  }

  Future<void> _showNearbyStationsNotification(int count) async {
    const androidDetails = AndroidNotificationDetails(
      'stations_channel',
      'Station Alerts',
      channelDescription: 'Alerts for nearby charging stations',
      importance: Importance.high,
    );

    await _notificationsPlugin.show(
      1,
      'Estaciones Cercanas',
      'Encontramos $count estaciones de carga cerca de ti.',
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> _showNoStationsNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'stations_channel',
      'Station Alerts',
      channelDescription: 'Alerts for nearby charging stations',
      importance: Importance.high,
    );

    await _notificationsPlugin.show(
      1,
      'Sin Estaciones Cercanas',
      'No encontramos estaciones de carga en un radio de ${_searchRadiusKm}km.',
      const NotificationDetails(android: androidDetails),
    );
  }
} 
