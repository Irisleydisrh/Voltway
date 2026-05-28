import 'package:equatable/equatable.dart';

class ChargingHistory extends Equatable {
  final String id;
  final String vehicleId;
  final String stationId;
  final String userId;
  final String stationName;
  final String startTime;
  final String? endTime;
  final double startBatteryLevel;
  final double? endBatteryLevel;
  final double? energyConsumed;
  final double? cost;
  final String status;
  final String? errorMessage;

  const ChargingHistory({
    required this.id,
    required this.vehicleId,
    required this.stationId,
    required this.userId,
    required this.stationName,
    required this.startTime,
    this.endTime,
    required this.startBatteryLevel,
    this.endBatteryLevel,
    this.energyConsumed,
    this.cost,
    required this.status,
    this.errorMessage,
  });

  ChargingHistory copyWith({
    String? id,
    String? vehicleId,
    String? stationId,
    String? userId,
    String? stationName,
    String? startTime,
    String? endTime,
    double? startBatteryLevel,
    double? endBatteryLevel,
    double? energyConsumed,
    double? cost,
    String? status,
    String? errorMessage,
  }) {
    return ChargingHistory(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      stationId: stationId ?? this.stationId,
      userId: userId ?? this.userId,
      stationName: stationName ?? this.stationName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startBatteryLevel: startBatteryLevel ?? this.startBatteryLevel,
      endBatteryLevel: endBatteryLevel ?? this.endBatteryLevel,
      energyConsumed: energyConsumed ?? this.energyConsumed,
      cost: cost ?? this.cost,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'stationId': stationId,
      'userId': userId,
      'stationName': stationName,
      'startTime': startTime,
      'endTime': endTime,
      'startBatteryLevel': startBatteryLevel,
      'endBatteryLevel': endBatteryLevel,
      'energyConsumed': energyConsumed,
      'cost': cost,
      'status': status,
      'errorMessage': errorMessage,
    };
  }

  factory ChargingHistory.fromJson(Map<String, dynamic> json) {
    return ChargingHistory(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      stationId: json['stationId'] as String,
      userId: json['userId'] as String? ?? '',
      stationName: json['stationName'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String?,
      startBatteryLevel: (json['startBatteryLevel'] as num?)?.toDouble() ?? 0.0,
      endBatteryLevel: (json['endBatteryLevel'] as num?)?.toDouble(),
      energyConsumed: (json['energyConsumed'] as num?)?.toDouble(),
      cost: (json['cost'] as num?)?.toDouble(),
      status: json['status'] as String,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        stationId,
        userId,
        stationName,
        startTime,
        endTime,
        startBatteryLevel,
        endBatteryLevel,
        energyConsumed,
        cost,
        status,
        errorMessage,
      ];
}
