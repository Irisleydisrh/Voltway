import 'package:equatable/equatable.dart';

class UserPreferences extends Equatable {
  final String userId;
  final bool notificationsEnabled;
  final bool emailNotificationsEnabled;
  final bool pushNotificationsEnabled;
  final bool locationServicesEnabled;
  final String preferredLanguage;
  final String preferredCurrency;
  final Map<String, dynamic>? chargingPreferences;
  final Map<String, dynamic>? displayPreferences;
  final Map<String, dynamic>? privacyPreferences;

  const UserPreferences({
    required this.userId,
    this.notificationsEnabled = true,
    this.emailNotificationsEnabled = true,
    this.pushNotificationsEnabled = true,
    this.locationServicesEnabled = true,
    this.preferredLanguage = 'en',
    this.preferredCurrency = 'USD',
    this.chargingPreferences,
    this.displayPreferences,
    this.privacyPreferences,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      userId: json['userId'] as String,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      emailNotificationsEnabled: json['emailNotificationsEnabled'] as bool? ?? true,
      pushNotificationsEnabled: json['pushNotificationsEnabled'] as bool? ?? true,
      locationServicesEnabled: json['locationServicesEnabled'] as bool? ?? true,
      preferredLanguage: json['preferredLanguage'] as String? ?? 'en',
      preferredCurrency: json['preferredCurrency'] as String? ?? 'USD',
      chargingPreferences: json['chargingPreferences'] as Map<String, dynamic>?,
      displayPreferences: json['displayPreferences'] as Map<String, dynamic>?,
      privacyPreferences: json['privacyPreferences'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'notificationsEnabled': notificationsEnabled,
      'emailNotificationsEnabled': emailNotificationsEnabled,
      'pushNotificationsEnabled': pushNotificationsEnabled,
      'locationServicesEnabled': locationServicesEnabled,
      'preferredLanguage': preferredLanguage,
      'preferredCurrency': preferredCurrency,
      'chargingPreferences': chargingPreferences,
      'displayPreferences': displayPreferences,
      'privacyPreferences': privacyPreferences,
    };
  }

  UserPreferences copyWith({
    String? userId,
    bool? notificationsEnabled,
    bool? emailNotificationsEnabled,
    bool? pushNotificationsEnabled,
    bool? locationServicesEnabled,
    String? preferredLanguage,
    String? preferredCurrency,
    Map<String, dynamic>? chargingPreferences,
    Map<String, dynamic>? displayPreferences,
    Map<String, dynamic>? privacyPreferences,
  }) {
    return UserPreferences(
      userId: userId ?? this.userId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotificationsEnabled: emailNotificationsEnabled ?? this.emailNotificationsEnabled,
      pushNotificationsEnabled: pushNotificationsEnabled ?? this.pushNotificationsEnabled,
      locationServicesEnabled: locationServicesEnabled ?? this.locationServicesEnabled,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      chargingPreferences: chargingPreferences ?? this.chargingPreferences,
      displayPreferences: displayPreferences ?? this.displayPreferences,
      privacyPreferences: privacyPreferences ?? this.privacyPreferences,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        notificationsEnabled,
        emailNotificationsEnabled,
        pushNotificationsEnabled,
        locationServicesEnabled,
        preferredLanguage,
        preferredCurrency,
        chargingPreferences,
        displayPreferences,
        privacyPreferences,
      ];
} 
