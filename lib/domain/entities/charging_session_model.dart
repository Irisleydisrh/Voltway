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
  final String stationId;
  final String connectorId;
  final DateTime startTime;
  final DateTime? endTime;
  final double? energyDelivered;
  final double? cost;
  final ChargingSessionStatus status;
  final Map<String, dynamic>? metadata;

  const ChargingSession({
    required this.id,
    required this.userId,
    required this.stationId,
    required this.connectorId,
    required this.startTime,
    this.endTime,
    this.energyDelivered,
    this.cost,
    required this.status,
    this.metadata,
  });

  factory ChargingSession.fromJson(Map<String, dynamic> json) {
    return ChargingSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      energyDelivered: (json['energyDelivered'] as num?)?.toDouble(),
      cost: (json['cost'] as num?)?.toDouble(),
      status: ChargingSessionStatus.values.firstWhere(
        (e) => e.toString() == 'ChargingSessionStatus.${json['status']}',
      ),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'stationId': stationId,
      'connectorId': connectorId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'energyDelivered': energyDelivered,
      'cost': cost,
      'status': status.toString().split('.').last,
      'metadata': metadata,
    };
  }

  ChargingSession copyWith({
    String? id,
    String? userId,
    String? stationId,
    String? connectorId,
    DateTime? startTime,
    DateTime? endTime,
    double? energyDelivered,
    double? cost,
    ChargingSessionStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return ChargingSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      stationId: stationId ?? this.stationId,
      connectorId: connectorId ?? this.connectorId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      energyDelivered: energyDelivered ?? this.energyDelivered,
      cost: cost ?? this.cost,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        stationId,
        connectorId,
        startTime,
        endTime,
        energyDelivered,
        cost,
        status,
        metadata,
      ];
} 
