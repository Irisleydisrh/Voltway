import 'package:equatable/equatable.dart';

class Profile extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? imageUrl;
  final bool chargingNotifications;
  final bool promotions;
  final bool stationUpdates;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.imageUrl,
    required this.chargingNotifications,
    required this.promotions,
    required this.stationUpdates,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        imageUrl,
        chargingNotifications,
        promotions,
        stationUpdates,
      ];

  Profile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? imageUrl,
    bool? chargingNotifications,
    bool? promotions,
    bool? stationUpdates,
  }) {
    return Profile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      chargingNotifications: chargingNotifications ?? this.chargingNotifications,
      promotions: promotions ?? this.promotions,
      stationUpdates: stationUpdates ?? this.stationUpdates,
    );
  }
} 
