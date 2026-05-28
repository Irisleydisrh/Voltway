import 'package:equatable/equatable.dart';

enum ConnectorType {
  type1,    // SAE J1772
  type2,    // Mennekes
  ccs,      // Combined Charging System
  chademo,  // CHAdeMO
  tesla     // Tesla Supercharger
}

class ChargingPoint extends Equatable {
  final String id;
  final String type;
  final double power;
  final bool isAvailable;
  final bool isFastCharging;
  final double? pricePerKwh;
  final String? currentUserId;
  final DateTime? occupiedUntil;

  const ChargingPoint({
    required this.id,
    required this.type,
    required this.power,
    this.isAvailable = true,
    this.isFastCharging = false,
    this.pricePerKwh,
    this.currentUserId,
    this.occupiedUntil,
  });

  // Métodos que demuestran alta cohesión - Funcionalidad del punto de carga
  bool isOccupied() {
    return !isAvailable && currentUserId != null;
  }

  bool canBeReserved() {
    return isAvailable && occupiedUntil == null;
  }

  Duration? getTimeUntilAvailable() {
    if (occupiedUntil == null || isAvailable) return null;
    return occupiedUntil!.difference(DateTime.now());
  }

  double calculateChargingCost(double kwhRequested) {
    return (pricePerKwh ?? 0) * kwhRequested;
  }

  double calculateChargingTime(double batteryCapacityKwh, double currentChargePercentage) {
    final remainingCapacity = batteryCapacityKwh * (1 - currentChargePercentage);
    return remainingCapacity / power;  // Tiempo en horas
  }

  bool isCompatibleWith(String connectorType) {
    return type.toLowerCase() == connectorType.toLowerCase();
  }

  bool canProvideRequestedPower(double requestedPower) {
    return power >= requestedPower;
  }

  ChargingPoint startCharging(String userId) {
    if (!isAvailable) throw Exception('Punto de carga no disponible');
    return copyWith(
      isAvailable: false,
      currentUserId: userId,
      occupiedUntil: DateTime.now().add(const Duration(hours: 2)), // Tiempo estimado por defecto
    );
  }

  ChargingPoint stopCharging() {
    return copyWith(
      isAvailable: true,
      currentUserId: null,
      occupiedUntil: null,
    );
  }

  ChargingPoint reserve(String userId, DateTime until) {
    if (!canBeReserved()) throw Exception('Punto de carga no puede ser reservado');
    return copyWith(
      isAvailable: false,
      currentUserId: userId,
      occupiedUntil: until,
    );
  }

  ChargingPoint cancelReservation() {
    if (isAvailable || currentUserId == null) {
      throw Exception('No hay reserva activa para cancelar');
    }
    return copyWith(
      isAvailable: true,
      currentUserId: null,
      occupiedUntil: null,
    );
  }

  // Métodos existentes
  ChargingPoint copyWith({
    String? id,
    String? type,
    double? power,
    bool? isAvailable,
    bool? isFastCharging,
    double? pricePerKwh,
    String? currentUserId,
    DateTime? occupiedUntil,
  }) {
    return ChargingPoint(
      id: id ?? this.id,
      type: type ?? this.type,
      power: power ?? this.power,
      isAvailable: isAvailable ?? this.isAvailable,
      isFastCharging: isFastCharging ?? this.isFastCharging,
      pricePerKwh: pricePerKwh ?? this.pricePerKwh,
      currentUserId: currentUserId ?? this.currentUserId,
      occupiedUntil: occupiedUntil ?? this.occupiedUntil,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'power': power,
      'isAvailable': isAvailable,
      'isFastCharging': isFastCharging,
      'pricePerKwh': pricePerKwh,
      'currentUserId': currentUserId,
      'occupiedUntil': occupiedUntil?.toIso8601String(),
    };
  }

  factory ChargingPoint.fromJson(Map<String, dynamic> json) {
    return ChargingPoint(
      id: json['id'] as String,
      type: json['type'] as String,
      power: (json['power'] as num).toDouble(),
      isAvailable: json['isAvailable'] as bool? ?? true,
      isFastCharging: json['isFastCharging'] as bool? ?? false,
      pricePerKwh: (json['pricePerKwh'] as num?)?.toDouble(),
      currentUserId: json['currentUserId'] as String?,
      occupiedUntil: json['occupiedUntil'] != null
          ? DateTime.parse(json['occupiedUntil'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    power,
    isAvailable,
    isFastCharging,
    pricePerKwh,
    currentUserId,
    occupiedUntil,
  ];
}
