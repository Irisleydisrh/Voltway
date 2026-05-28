import 'package:equatable/equatable.dart';

enum VehicleType {
  electric,
  hybrid,
  plugInHybrid
}

class Vehicle extends Equatable {
  final String id;
  final String userId;
  final String brand;
  final String model;
  final int year;
  final String licensePlate;
  final VehicleType type;
  final double batteryCapacity;
  final List<String> compatibleConnectors;
  final Map<String, dynamic>? metadata;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.brand,
    required this.model,
    required this.year,
    required this.licensePlate,
    required this.type,
    required this.batteryCapacity,
    required this.compatibleConnectors,
    this.metadata,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      userId: json['userId'] as String,
      brand: json['brand'] as String,
      model: json['model'] as String,
      year: json['year'] as int,
      licensePlate: json['licensePlate'] as String,
      type: VehicleType.values.firstWhere(
        (e) => e.toString() == 'VehicleType.${json['type']}',
      ),
      batteryCapacity: (json['batteryCapacity'] as num).toDouble(),
      compatibleConnectors: (json['compatibleConnectors'] as List)
          .map((e) => e as String)
          .toList(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'brand': brand,
      'model': model,
      'year': year,
      'licensePlate': licensePlate,
      'type': type.toString().split('.').last,
      'batteryCapacity': batteryCapacity,
      'compatibleConnectors': compatibleConnectors,
      'metadata': metadata,
    };
  }

  Vehicle copyWith({
    String? id,
    String? userId,
    String? brand,
    String? model,
    int? year,
    String? licensePlate,
    VehicleType? type,
    double? batteryCapacity,
    List<String>? compatibleConnectors,
    Map<String, dynamic>? metadata,
  }) {
    return Vehicle(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      type: type ?? this.type,
      batteryCapacity: batteryCapacity ?? this.batteryCapacity,
      compatibleConnectors: compatibleConnectors ?? this.compatibleConnectors,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        brand,
        model,
        year,
        licensePlate,
        type,
        batteryCapacity,
        compatibleConnectors,
        metadata,
      ];
} 
