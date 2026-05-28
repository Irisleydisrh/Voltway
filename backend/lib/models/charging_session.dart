import 'package:json_annotation/json_annotation.dart';
import 'station.dart';

part 'charging_session.g.dart';

@JsonSerializable()
class ChargingSession {
  final String id;
  final String userId;
  final String stationId;
  final String connectorId;
  final String? reservationId;
  final DateTime startTime;
  final DateTime? endTime;
  final int? durationMinutes;
  final double? energyConsumed;
  final double? cost;
  final String status;
  final String stationName;
  final String stationAddress;
  final ConnectorType connectorType;
  final double connectorPower;
  final String? userName;
  final String? userEmail;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChargingSession({
    required this.id,
    required this.userId,
    required this.stationId,
    required this.connectorId,
    this.reservationId,
    required this.startTime,
    this.endTime,
    this.durationMinutes,
    this.energyConsumed,
    this.cost,
    required this.status,
    required this.stationName,
    required this.stationAddress,
    required this.connectorType,
    required this.connectorPower,
    this.userName,
    this.userEmail,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChargingSession.fromJson(Map<String, dynamic> json) =>
      _$ChargingSessionFromJson(json);
  Map<String, dynamic> toJson() => _$ChargingSessionToJson(this);
}

enum ChargingStatus {
  active,
  completed,
  interrupted,
  failed;

  String get value => name;

  static ChargingStatus fromString(String value) {
    return ChargingStatus.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => ChargingStatus.failed,
    );
  }
}

@JsonSerializable()
class StartChargingRequest {
  final String stationId;
  final String connectorId;
  final String? reservationId;

  StartChargingRequest({
    required this.stationId,
    required this.connectorId,
    this.reservationId,
  });

  factory StartChargingRequest.fromJson(Map<String, dynamic> json) =>
      _$StartChargingRequestFromJson(json);
  Map<String, dynamic> toJson() => _$StartChargingRequestToJson(this);
}
