import 'package:json_annotation/json_annotation.dart';

part 'notification.g.dart';

@JsonSerializable()
class Notification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  Notification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
  });

  factory Notification.fromJson(Map<String, dynamic> json) =>
      _$NotificationFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationToJson(this);

  Notification markAsRead() {
    return Notification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      message: message,
      data: data,
      isRead: true,
      createdAt: createdAt,
      readAt: DateTime.now(),
    );
  }
}

enum NotificationType {
  reservationConfirmed,
  reservationCancelled,
  chargingStarted,
  chargingCompleted,
  paymentSuccessful,
  paymentFailed,
  stationOffline,
  stationMaintenance,
  lowBalance,
  promotion,
  systemUpdate;

  String get value => name;

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.name == value.toLowerCase() || (e == reservationConfirmed && value.toLowerCase() == 'reservation_confirmed') || (e == reservationCancelled && value.toLowerCase() == 'reservation_cancelled') || (e == chargingStarted && value.toLowerCase() == 'charging_started') || (e == chargingCompleted && value.toLowerCase() == 'charging_completed') || (e == paymentSuccessful && value.toLowerCase() == 'payment_successful') || (e == paymentFailed && value.toLowerCase() == 'payment_failed') || (e == stationOffline && value.toLowerCase() == 'station_offline') || (e == stationMaintenance && value.toLowerCase() == 'station_maintenance') || (e == lowBalance && value.toLowerCase() == 'low_balance') || (e == systemUpdate && value.toLowerCase() == 'system_update'),
      orElse: () => NotificationType.systemUpdate,
    );
  }
}

@JsonSerializable()
class PushToken {
  final String id;
  final String userId;
  final String token;
  final String platform;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  PushToken({
    required this.id,
    required this.userId,
    required this.token,
    required this.platform,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PushToken.fromJson(Map<String, dynamic> json) =>
      _$PushTokenFromJson(json);
  Map<String, dynamic> toJson() => _$PushTokenToJson(this);
}

enum PushPlatform {
  ios,
  android,
  web;

  String get value => name;

  static PushPlatform fromString(String value) {
    return PushPlatform.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => PushPlatform.web,
    );
  }
}

@JsonSerializable()
class NotificationSettings {
  final String userId;
  final bool emailNotifications;
  final bool pushNotifications;
  final bool smsNotifications;
  final Set<NotificationType> enabledTypes;
  final DateTime updatedAt;

  NotificationSettings({
    required this.userId,
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.smsNotifications = false,
    Set<NotificationType>? enabledTypes,
    required this.updatedAt,
  }) : enabledTypes = enabledTypes ?? NotificationType.values.toSet();

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);

  bool isTypeEnabled(NotificationType type) => enabledTypes.contains(type);
}
