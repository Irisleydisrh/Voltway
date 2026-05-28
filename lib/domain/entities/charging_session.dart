import 'package:equatable/equatable.dart';

enum ChargingSessionStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
  failed
}

class ChargingSession extends Equatable {
  final String id;
  final String userId;
  final String vehicleId;
  final String stationId;
  final String stationName;
  final DateTime startTime;
  final DateTime? endTime;
  final double energyDelivered;
  final double cost;
  final ChargingSessionStatus status;
  final String transactionId;
  final Map<String, dynamic>? metadata;

  const ChargingSession({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.stationId,
    required this.stationName,
    required this.startTime,
    this.endTime,
    required this.energyDelivered,
    required this.cost,
    this.status = ChargingSessionStatus.scheduled,
    required this.transactionId,
    this.metadata,
  });

  ChargingSession copyWith({
    String? id,
    String? userId,
    String? vehicleId,
    String? stationId,
    String? stationName,
    DateTime? startTime,
    DateTime? endTime,
    double? energyDelivered,
    double? cost,
    ChargingSessionStatus? status,
    String? transactionId,
    Map<String, dynamic>? metadata,
  }) {
    return ChargingSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleId: vehicleId ?? this.vehicleId,
      stationId: stationId ?? this.stationId,
      stationName: stationName ?? this.stationName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      energyDelivered: energyDelivered ?? this.energyDelivered,
      cost: cost ?? this.cost,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vehicleId': vehicleId,
      'stationId': stationId,
      'stationName': stationName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'energyDelivered': energyDelivered,
      'cost': cost,
      'status': status.toString().split('.').last,
      'transactionId': transactionId,
      'metadata': metadata,
    };
  }

  factory ChargingSession.fromJson(Map<String, dynamic> json) {
    return ChargingSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      vehicleId: json['vehicleId'] as String,
      stationId: json['stationId'] as String,
      stationName: json['stationName'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      energyDelivered: (json['energyDelivered'] as num).toDouble(),
      cost: (json['cost'] as num).toDouble(),
      status: ChargingSessionStatus.values.firstWhere(
        (e) => e.toString() == 'ChargingSessionStatus.${json['status']}',
      ),
      transactionId: json['transactionId'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        vehicleId,
        stationId,
        stationName,
        startTime,
        endTime,
        energyDelivered,
        cost,
        status,
        transactionId,
        metadata,
      ];

  @override
  String toString() {
    return 'ChargingSession(id: $id, stationName: $stationName, '
        'energyDelivered: $energyDelivered kWh, cost: $cost CUP)';
  }
} 
