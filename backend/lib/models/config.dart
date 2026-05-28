import 'package:json_annotation/json_annotation.dart';

part 'config.g.dart';

@JsonSerializable()
class SystemConfig {
  final String id;
  final String key;
  final String value;
  final String? description;
  final String dataType;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;

  SystemConfig({
    required this.id,
    required this.key,
    required this.value,
    this.description,
    required this.dataType,
    this.isPublic = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SystemConfig.fromJson(Map<String, dynamic> json) =>
      _$SystemConfigFromJson(json);
  Map<String, dynamic> toJson() => _$SystemConfigToJson(this);

  dynamic get parsedValue {
    switch (dataType) {
      case 'string':
        return value;
      case 'int':
        return int.tryParse(value);
      case 'double':
        return double.tryParse(value);
      case 'bool':
        return value.toLowerCase() == 'true';
      case 'json':
        return value; // Would need json.decode in real implementation
      default:
        return value;
    }
  }
}

enum ConfigKey {
  // Payment settings
  stripePublishableKey,
  stripeSecretKey,
  paypalClientId,
  paypalClientSecret,
  enzonaApiKey,
  transfermovilApiKey,

  // Email settings
  smtpHost,
  smtpPort,
  smtpUsername,
  smtpPassword,
  emailFromAddress,

  // System settings
  maxReservationHours,
  defaultReservationDuration,
  cancellationFeePercentage,
  minimumBalanceWarning,
  sessionTimeoutMinutes,

  // Pricing
  baseChargingRate,
  reservationFee,
  idleFeePerHour,
  peakHourMultiplier,

  // API settings
  apiRateLimitPerMinute,
  jwtExpirationHours,
  refreshTokenExpirationDays,

  // Map settings
  mapboxAccessToken,
  openStreetMapTileUrl,

  // Notification settings
  pushNotificationEnabled,
  emailNotificationEnabled,
  smsNotificationEnabled,

  // Maintenance
  maintenanceMode,
  maintenanceMessage,

  // Analytics
  analyticsEnabled,
  dataRetentionDays;

  String get value {
    switch (this) {
      case ConfigKey.stripePublishableKey:
        return 'stripe_publishable_key';
      case ConfigKey.stripeSecretKey:
        return 'stripe_secret_key';
      case ConfigKey.paypalClientId:
        return 'paypal_client_id';
      case ConfigKey.paypalClientSecret:
        return 'paypal_client_secret';
      case ConfigKey.enzonaApiKey:
        return 'enzona_api_key';
      case ConfigKey.transfermovilApiKey:
        return 'transfermovil_api_key';
      case ConfigKey.smtpHost:
        return 'smtp_host';
      case ConfigKey.smtpPort:
        return 'smtp_port';
      case ConfigKey.smtpUsername:
        return 'smtp_username';
      case ConfigKey.smtpPassword:
        return 'smtp_password';
      case ConfigKey.emailFromAddress:
        return 'email_from_address';
      case ConfigKey.maxReservationHours:
        return 'max_reservation_hours';
      case ConfigKey.defaultReservationDuration:
        return 'default_reservation_duration';
      case ConfigKey.cancellationFeePercentage:
        return 'cancellation_fee_percentage';
      case ConfigKey.minimumBalanceWarning:
        return 'minimum_balance_warning';
      case ConfigKey.sessionTimeoutMinutes:
        return 'session_timeout_minutes';
      case ConfigKey.baseChargingRate:
        return 'base_charging_rate';
      case ConfigKey.reservationFee:
        return 'reservation_fee';
      case ConfigKey.idleFeePerHour:
        return 'idle_fee_per_hour';
      case ConfigKey.peakHourMultiplier:
        return 'peak_hour_multiplier';
      case ConfigKey.apiRateLimitPerMinute:
        return 'api_rate_limit_per_minute';
      case ConfigKey.jwtExpirationHours:
        return 'jwt_expiration_hours';
      case ConfigKey.refreshTokenExpirationDays:
        return 'refresh_token_expiration_days';
      case ConfigKey.mapboxAccessToken:
        return 'mapbox_access_token';
      case ConfigKey.openStreetMapTileUrl:
        return 'openstreetmap_tile_url';
      case ConfigKey.pushNotificationEnabled:
        return 'push_notification_enabled';
      case ConfigKey.emailNotificationEnabled:
        return 'email_notification_enabled';
      case ConfigKey.smsNotificationEnabled:
        return 'sms_notification_enabled';
      case ConfigKey.maintenanceMode:
        return 'maintenance_mode';
      case ConfigKey.maintenanceMessage:
        return 'maintenance_message';
      case ConfigKey.analyticsEnabled:
        return 'analytics_enabled';
      case ConfigKey.dataRetentionDays:
        return 'data_retention_days';
    }
  }

  String get displayName {
    switch (this) {
      case ConfigKey.stripePublishableKey:
        return 'Stripe Publishable Key';
      case ConfigKey.stripeSecretKey:
        return 'Stripe Secret Key';
      case ConfigKey.paypalClientId:
        return 'PayPal Client ID';
      case ConfigKey.paypalClientSecret:
        return 'PayPal Client Secret';
      case ConfigKey.enzonaApiKey:
        return 'EnZona API Key';
      case ConfigKey.transfermovilApiKey:
        return 'Transfermóvil API Key';
      case ConfigKey.smtpHost:
        return 'SMTP Host';
      case ConfigKey.smtpPort:
        return 'SMTP Port';
      case ConfigKey.smtpUsername:
        return 'SMTP Username';
      case ConfigKey.smtpPassword:
        return 'SMTP Password';
      case ConfigKey.emailFromAddress:
        return 'Email From Address';
      case ConfigKey.maxReservationHours:
        return 'Max Reservation Hours';
      case ConfigKey.defaultReservationDuration:
        return 'Default Reservation Duration';
      case ConfigKey.cancellationFeePercentage:
        return 'Cancellation Fee Percentage';
      case ConfigKey.minimumBalanceWarning:
        return 'Minimum Balance Warning';
      case ConfigKey.sessionTimeoutMinutes:
        return 'Session Timeout Minutes';
      case ConfigKey.baseChargingRate:
        return 'Base Charging Rate';
      case ConfigKey.reservationFee:
        return 'Reservation Fee';
      case ConfigKey.idleFeePerHour:
        return 'Idle Fee Per Hour';
      case ConfigKey.peakHourMultiplier:
        return 'Peak Hour Multiplier';
      case ConfigKey.apiRateLimitPerMinute:
        return 'API Rate Limit Per Minute';
      case ConfigKey.jwtExpirationHours:
        return 'JWT Expiration Hours';
      case ConfigKey.refreshTokenExpirationDays:
        return 'Refresh Token Expiration Days';
      case ConfigKey.mapboxAccessToken:
        return 'Mapbox Access Token';
      case ConfigKey.openStreetMapTileUrl:
        return 'OpenStreetMap Tile URL';
      case ConfigKey.pushNotificationEnabled:
        return 'Push Notification Enabled';
      case ConfigKey.emailNotificationEnabled:
        return 'Email Notification Enabled';
      case ConfigKey.smsNotificationEnabled:
        return 'SMS Notification Enabled';
      case ConfigKey.maintenanceMode:
        return 'Maintenance Mode';
      case ConfigKey.maintenanceMessage:
        return 'Maintenance Message';
      case ConfigKey.analyticsEnabled:
        return 'Analytics Enabled';
      case ConfigKey.dataRetentionDays:
        return 'Data Retention Days';
    }
  }

  String get dataType {
    switch (this) {
      case ConfigKey.stripePublishableKey:
      case ConfigKey.stripeSecretKey:
      case ConfigKey.paypalClientId:
      case ConfigKey.paypalClientSecret:
      case ConfigKey.enzonaApiKey:
      case ConfigKey.transfermovilApiKey:
      case ConfigKey.smtpHost:
      case ConfigKey.smtpUsername:
      case ConfigKey.smtpPassword:
      case ConfigKey.emailFromAddress:
      case ConfigKey.mapboxAccessToken:
      case ConfigKey.openStreetMapTileUrl:
      case ConfigKey.maintenanceMessage:
        return 'string';
      case ConfigKey.smtpPort:
      case ConfigKey.maxReservationHours:
      case ConfigKey.defaultReservationDuration:
      case ConfigKey.sessionTimeoutMinutes:
      case ConfigKey.apiRateLimitPerMinute:
      case ConfigKey.jwtExpirationHours:
      case ConfigKey.refreshTokenExpirationDays:
      case ConfigKey.dataRetentionDays:
        return 'int';
      case ConfigKey.baseChargingRate:
      case ConfigKey.reservationFee:
      case ConfigKey.idleFeePerHour:
      case ConfigKey.peakHourMultiplier:
      case ConfigKey.cancellationFeePercentage:
      case ConfigKey.minimumBalanceWarning:
        return 'double';
      case ConfigKey.pushNotificationEnabled:
      case ConfigKey.emailNotificationEnabled:
      case ConfigKey.smsNotificationEnabled:
      case ConfigKey.maintenanceMode:
      case ConfigKey.analyticsEnabled:
        return 'bool';
    }
  }

  bool get isPublic {
    switch (this) {
      case ConfigKey.stripePublishableKey:
      case ConfigKey.paypalClientId:
      case ConfigKey.mapboxAccessToken:
      case ConfigKey.openStreetMapTileUrl:
      case ConfigKey.pushNotificationEnabled:
      case ConfigKey.emailNotificationEnabled:
      case ConfigKey.smsNotificationEnabled:
      case ConfigKey.maintenanceMode:
      case ConfigKey.maintenanceMessage:
        return true;
      default:
        return false;
    }
  }
}

@JsonSerializable()
class AppVersion {
  final String id;
  final String version;
  final String platform;
  final String buildNumber;
  final bool isMandatory;
  final String releaseNotes;
  final String downloadUrl;
  final DateTime releasedAt;

  AppVersion({
    required this.id,
    required this.version,
    required this.platform,
    required this.buildNumber,
    this.isMandatory = false,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.releasedAt,
  });

  factory AppVersion.fromJson(Map<String, dynamic> json) =>
      _$AppVersionFromJson(json);
  Map<String, dynamic> toJson() => _$AppVersionToJson(this);
}

enum Platform {
  ios,
  android,
  web;

  String get value {
    switch (this) {
      case Platform.ios:
        return 'ios';
      case Platform.android:
        return 'android';
      case Platform.web:
        return 'web';
    }
  }

  static Platform fromString(String value) {
    switch (value) {
      case 'ios':
        return Platform.ios;
      case 'android':
        return Platform.android;
      case 'web':
        return Platform.web;
      default:
        throw ArgumentError('Invalid platform: $value');
    }
  }
}
