import 'package:equatable/equatable.dart';

/// [Vehicle] — Entidad que representa un vehículo eléctrico registrado por el usuario.
/// 
/// Define las especificaciones técnicas (potencia, conector, batería) necesarias
/// para la lógica de carga y visualización en el perfil.
class Vehicle extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String brand;
  final String model;
  final int year;
  final String licensePlate;
  final String plateNumber;
  final double batteryCapacity;
  final double maxChargingPower;
  final String connectorType;
  final String? imageUrl;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.name,
    required this.brand,
    required this.model,
    required this.year,
    required this.licensePlate,
    required this.plateNumber,
    required this.batteryCapacity,
    required this.maxChargingPower,
    required this.connectorType,
    this.imageUrl,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  Vehicle copyWith({
    String? id,
    String? userId,
    String? name,
    String? brand,
    String? model,
    int? year,
    String? licensePlate,
    String? plateNumber,
    double? batteryCapacity,
    double? maxChargingPower,
    String? connectorType,
    String? imageUrl,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      plateNumber: plateNumber ?? this.plateNumber,
      batteryCapacity: batteryCapacity ?? this.batteryCapacity,
      maxChargingPower: maxChargingPower ?? this.maxChargingPower,
      connectorType: connectorType ?? this.connectorType,
      imageUrl: imageUrl ?? this.imageUrl,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Construye desde el mapa camelCase que genera el repositorio
  /// después de convertir las columnas snake_case de Supabase.
  factory Vehicle.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final brandVal = (json['brand'] as String?) ?? '';
    final modelVal = (json['model'] as String?) ?? '';

    DateTime parseDate(dynamic value) {
      if (value == null) return now;
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString()) ?? now;
    }

    return Vehicle(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      name: (json['name'] as String?) ?? '$brandVal $modelVal',
      brand: brandVal,
      model: modelVal,
      year: json['year'] is int
          ? json['year'] as int
          : int.tryParse(json['year']?.toString() ?? '') ?? 0,
      licensePlate: (json['licensePlate'] as String?) ??
          (json['plateNumber'] as String?) ??
          '',
      plateNumber: (json['plateNumber'] as String?) ??
          (json['licensePlate'] as String?) ??
          '',
      batteryCapacity:
          (json['batteryCapacity'] as num?)?.toDouble() ?? 0.0,
      maxChargingPower:
          (json['maxChargingPower'] as num?)?.toDouble() ?? 0.0,
      connectorType: (json['connectorType'] as String?) ?? '',
      imageUrl: json['imageUrl'] as String?,
      isDefault: (json['isDefault'] as bool?) ?? false,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'brand': brand,
      'model': model,
      'year': year,
      'licensePlate': licensePlate,
      'plateNumber': plateNumber,
      'batteryCapacity': batteryCapacity,
      'maxChargingPower': maxChargingPower,
      'connectorType': connectorType,
      'imageUrl': imageUrl,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        brand,
        model,
        year,
        licensePlate,
        plateNumber,
        batteryCapacity,
        maxChargingPower,
        connectorType,
        imageUrl,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
