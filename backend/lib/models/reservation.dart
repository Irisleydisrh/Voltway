import 'package:json_annotation/json_annotation.dart';
import 'station.dart';

part 'reservation.g.dart';

@JsonSerializable()
class Reservation {
  final String id;
  final String userId;
  final String stationId;
  final String connectorId;
  final DateTime startTime;
  final DateTime endTime;
  final ReservationStatus status;
  final DateTime? actualStartTime;
  final DateTime? actualEndTime;
  final double? estimatedCost;
  final double? actualCost;
  final String? cancellationReason;
  final String? notes;
  final String stationName;
  final String stationAddress;
  final ConnectorType connectorType;
  final double connectorPower;
  final String? userName;
  final String? userEmail;
  final DateTime createdAt;
  final DateTime updatedAt;

  Reservation({
    required this.id,
    required this.userId,
    required this.stationId,
    required this.connectorId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.actualStartTime,
    this.actualEndTime,
    this.estimatedCost,
    this.actualCost,
    this.cancellationReason,
    this.notes,
    required this.stationName,
    required this.stationAddress,
    required this.connectorType,
    required this.connectorPower,
    this.userName,
    this.userEmail,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) =>
      _$ReservationFromJson(json);
  Map<String, dynamic> toJson() => _$ReservationToJson(this);
}

enum ReservationStatus {
  pending,
  confirmed,
  active,
  completed,
  cancelled,
  noShow;

  String get value {
    switch (this) {
      case ReservationStatus.pending:
        return 'pending';
      case ReservationStatus.confirmed:
        return 'confirmed';
      case ReservationStatus.active:
        return 'active';
      case ReservationStatus.completed:
        return 'completed';
      case ReservationStatus.cancelled:
        return 'cancelled';
      case ReservationStatus.noShow:
        return 'no_show';
    }
  }

  static ReservationStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ReservationStatus.pending;
      case 'confirmed':
        return ReservationStatus.confirmed;
      case 'active':
        return ReservationStatus.active;
      case 'completed':
        return ReservationStatus.completed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'no_show':
        return ReservationStatus.noShow;
      default:
        return ReservationStatus.pending;
    }
  }
}

@JsonSerializable()
class CreateReservationRequest {
  final String stationId;
  final String connectorId;
  final DateTime startTime;
  final DateTime endTime;
  final double? estimatedCost;
  final String? notes;

  CreateReservationRequest({
    required this.stationId,
    required this.connectorId,
    required this.startTime,
    required this.endTime,
    this.estimatedCost,
    this.notes,
  });

  factory CreateReservationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateReservationRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateReservationRequestToJson(this);
}
