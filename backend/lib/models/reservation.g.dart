// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Reservation _$ReservationFromJson(Map<String, dynamic> json) => Reservation(
      id: json['id'] as String,
      userId: json['userId'] as String,
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      status: $enumDecode(_$ReservationStatusEnumMap, json['status']),
      actualStartTime: json['actualStartTime'] == null
          ? null
          : DateTime.parse(json['actualStartTime'] as String),
      actualEndTime: json['actualEndTime'] == null
          ? null
          : DateTime.parse(json['actualEndTime'] as String),
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      actualCost: (json['actualCost'] as num?)?.toDouble(),
      cancellationReason: json['cancellationReason'] as String?,
      notes: json['notes'] as String?,
      stationName: json['stationName'] as String,
      stationAddress: json['stationAddress'] as String,
      connectorType: $enumDecode(_$ConnectorTypeEnumMap, json['connectorType']),
      connectorPower: (json['connectorPower'] as num).toDouble(),
      userName: json['userName'] as String?,
      userEmail: json['userEmail'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ReservationToJson(Reservation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'status': _$ReservationStatusEnumMap[instance.status]!,
      'actualStartTime': instance.actualStartTime?.toIso8601String(),
      'actualEndTime': instance.actualEndTime?.toIso8601String(),
      'estimatedCost': instance.estimatedCost,
      'actualCost': instance.actualCost,
      'cancellationReason': instance.cancellationReason,
      'notes': instance.notes,
      'stationName': instance.stationName,
      'stationAddress': instance.stationAddress,
      'connectorType': _$ConnectorTypeEnumMap[instance.connectorType]!,
      'connectorPower': instance.connectorPower,
      'userName': instance.userName,
      'userEmail': instance.userEmail,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ReservationStatusEnumMap = {
  ReservationStatus.pending: 'pending',
  ReservationStatus.confirmed: 'confirmed',
  ReservationStatus.active: 'active',
  ReservationStatus.completed: 'completed',
  ReservationStatus.cancelled: 'cancelled',
  ReservationStatus.noShow: 'noShow',
};

const _$ConnectorTypeEnumMap = {
  ConnectorType.ccs1: 'ccs1',
  ConnectorType.ccs2: 'ccs2',
  ConnectorType.chademo: 'chademo',
  ConnectorType.type2: 'type2',
  ConnectorType.tesla: 'tesla',
  ConnectorType.j1772: 'j1772',
};

CreateReservationRequest _$CreateReservationRequestFromJson(
        Map<String, dynamic> json) =>
    CreateReservationRequest(
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$CreateReservationRequestToJson(
        CreateReservationRequest instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'estimatedCost': instance.estimatedCost,
      'notes': instance.notes,
    };
