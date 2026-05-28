import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:voltway/domain/entities/station.dart';
import 'package:voltway/domain/entities/charging_session.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  // final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Inicializar zonas horarias
    tz.initializeTimeZones();

    // Configurar notificaciones locales
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _localNotifications.initialize(settings);

    // Solicitar permisos para notificaciones push
    // await _requestPermissions();

    // Manejar notificaciones cuando la app está en segundo plano
    // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Manejar notificaciones cuando la app está abierta
    // FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  /*
  Future<void> _requestPermissions() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }
  */

  // Notificación de batería baja
  Future<void> showLowBatteryAlert({
    required int batteryLevel,
    required List<Station> nearbyStations,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'battery_alerts',
      'Battery Alerts',
      channelDescription: 'Alertas de nivel de batería',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    String nearestStation = nearbyStations.isNotEmpty
        ? '${nearbyStations[0].name} a ${nearbyStations[0].distance.toStringAsFixed(1)} km'
        : 'No hay estaciones cercanas';

    await _localNotifications.show(
      1,
      '¡Batería Baja!',
      'Nivel de batería al $batteryLevel%. Estación más cercana: $nearestStation',
      details,
    );
  }

  // Notificación de estación disponible
  Future<void> showStationAvailableNotification(Station station) async {
    const androidDetails = AndroidNotificationDetails(
      'station_alerts',
      'Station Alerts',
      channelDescription: 'Alertas de disponibilidad de estaciones',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      2,
      'Estación Disponible',
      '${station.name} ahora tiene puntos de carga disponibles',
      details,
    );
  }

  // Notificación de reserva próxima
  Future<void> scheduleReservationReminder(ChargingSession reservation) async {
    final androidDetails = AndroidNotificationDetails(
      'reservation_reminders',
      'Reservation Reminders',
      channelDescription: 'Recordatorios de reservas',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    // Programar recordatorio 15 minutos antes
    final scheduledDate = reservation.startTime.subtract(const Duration(minutes: 15));

    await _localNotifications.zonedSchedule(
      3,
      'Recordatorio de Reserva',
      'Tu reserva en ${reservation.stationName} comienza en 15 minutos',
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Notificación de carga completada
  Future<void> showChargingCompleteNotification(ChargingSession session) async {
    const androidDetails = AndroidNotificationDetails(
      'charging_alerts',
      'Charging Alerts',
      channelDescription: 'Alertas de estado de carga',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      4,
      'Carga Completada',
      'Tu vehículo ha completado la carga en ${session.stationName}',
      details,
    );
  }

  /*
  // Manejador de mensajes en segundo plano
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print('Mensaje recibido en segundo plano: ${message.messageId}');
  }

  // Manejador de mensajes en primer plano
  void _handleForegroundMessage(RemoteMessage message) {
    print('Mensaje recibido en primer plano: ${message.messageId}');
    
    if (message.notification != null) {
      _localNotifications.show(
        5,
        message.notification!.title ?? '',
        message.notification!.body ?? '',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'push_notifications',
            'Push Notifications',
            channelDescription: 'Notificaciones push de la aplicación',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    }
  }
  */
} 
