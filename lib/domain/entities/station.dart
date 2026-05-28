import 'package:equatable/equatable.dart';
import 'package:voltway/domain/entities/charging_point.dart';
import 'package:voltway/domain/entities/location.dart';

/// [Station] — Entidad que representa una estación de carga de conductores eléctricos.
/// 
/// Contiene la ubicación geográfica, los puntos de carga disponibles,
/// la operabilidad actual y la información de precios.
class Station extends Equatable {
  final String id;
  final String name;
  final String description;
  final Location location;
  final String address;
  final List<ChargingPoint> chargingPoints;
  final Map<String, double> pricing;
  final bool isAvailable;
  final double rating;
  final int totalRatings;
  final String lastUpdated;
  final double distance;
  final Map<String, dynamic>? metadata;
  final bool isOperational;
  final Duration? minReservationTime;
  final Map<String, String>? operatingHours;
  final DateTime? lastStatusUpdate;
  final String? currentStatus;
  final int? totalConnectors;
  final int? availableConnectors;

  const Station({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.address,
    required this.chargingPoints,
    required this.pricing,
    required this.isAvailable,
    required this.rating,
    required this.totalRatings,
    required this.lastUpdated,
    this.distance = 0.0,
    this.metadata,
    this.isOperational = true,
    this.minReservationTime,
    this.operatingHours,
    this.lastStatusUpdate,
    this.currentStatus,
    this.totalConnectors,
    this.availableConnectors,
  });

  bool get hasAvailablePoints => chargingPoints.any((point) => point.isAvailable);
  
  int get availablePointsCount => chargingPoints.where((point) => point.isAvailable).length;

  double get availabilityPercentage {
    if (totalConnectors == null || totalConnectors == 0) return 0.0;
    return ((availableConnectors ?? 0) / totalConnectors!) * 100;
  }

  Station copyWith({
    String? id,
    String? name,
    String? description,
    Location? location,
    String? address,
    List<ChargingPoint>? chargingPoints,
    Map<String, double>? pricing,
    bool? isAvailable,
    double? rating,
    int? totalRatings,
    String? lastUpdated,
    double? distance,
    Map<String, dynamic>? metadata,
    bool? isOperational,
    Duration? minReservationTime,
    Map<String, String>? operatingHours,
    DateTime? lastStatusUpdate,
    String? currentStatus,
    int? totalConnectors,
    int? availableConnectors,
  }) {
    return Station(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      address: address ?? this.address,
      chargingPoints: chargingPoints ?? this.chargingPoints,
      pricing: pricing ?? this.pricing,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      distance: distance ?? this.distance,
      metadata: metadata ?? this.metadata,
      isOperational: isOperational ?? this.isOperational,
      minReservationTime: minReservationTime ?? this.minReservationTime,
      operatingHours: operatingHours ?? this.operatingHours,
      lastStatusUpdate: lastStatusUpdate ?? this.lastStatusUpdate,
      currentStatus: currentStatus ?? this.currentStatus,
      totalConnectors: totalConnectors ?? this.totalConnectors,
      availableConnectors: availableConnectors ?? this.availableConnectors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location.toJson(),
      'address': address,
      'chargingPoints': chargingPoints.map((point) => point.toJson()).toList(),
      'pricing': pricing,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalRatings': totalRatings,
      'lastUpdated': lastUpdated,
      'distance': distance,
      'metadata': metadata,
      'isOperational': isOperational,
      'minReservationTime': minReservationTime?.inSeconds,
      'operatingHours': operatingHours,
      'lastStatusUpdate': lastStatusUpdate?.toIso8601String(),
      'currentStatus': currentStatus,
      'totalConnectors': totalConnectors,
      'availableConnectors': availableConnectors,
    };
  }

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      location: Location.fromJson(json['location'] as Map<String, dynamic>),
      address: json['address'] as String,
      chargingPoints: (json['chargingPoints'] as List)
          .map((e) => ChargingPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      pricing: Map<String, double>.from(json['pricing'] as Map),
      isAvailable: json['isAvailable'] as bool,
      rating: (json['rating'] as num).toDouble(),
      totalRatings: json['totalRatings'] as int,
      lastUpdated: json['lastUpdated'] as String,
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      metadata: json['metadata'] as Map<String, dynamic>?,
      isOperational: json['isOperational'] as bool? ?? true,
      minReservationTime: json['minReservationTime'] != null
          ? Duration(seconds: json['minReservationTime'] as int)
          : null,
      operatingHours: json['operatingHours'] as Map<String, String>?,
      lastStatusUpdate: json['lastStatusUpdate'] != null
          ? DateTime.parse(json['lastStatusUpdate'] as String)
          : null,
      currentStatus: json['currentStatus'] as String?,
      totalConnectors: json['totalConnectors'] as int?,
      availableConnectors: json['availableConnectors'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        location,
        address,
        chargingPoints,
        pricing,
        isAvailable,
        rating,
        totalRatings,
        lastUpdated,
        distance,
        metadata,
        isOperational,
        minReservationTime,
        operatingHours,
        lastStatusUpdate,
        currentStatus,
        totalConnectors,
        availableConnectors,
      ];
}

class StationReservationModel {
  final String id;
  final String stationId;
  final String userId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;

  const StationReservationModel({
    required this.id,
    required this.stationId,
    required this.userId,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory StationReservationModel.fromJson(Map<String, dynamic> json) {
    return StationReservationModel(
      id: json['id'] as String,
      stationId: json['stationId'] as String,
      userId: json['userId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stationId': stationId,
      'userId': userId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status,
    };
  }
} 
