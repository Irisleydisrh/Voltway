// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charging_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargingSession _$ChargingSessionFromJson(Map<String, dynamic> json) =>
    ChargingSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      reservationId: json['reservationId'] as String?,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      energyConsumed: (json['energyConsumed'] as num?)?.toDouble(),
      cost: (json['cost'] as num?)?.toDouble(),
      status: json['status'] as String,
      stationName: json['stationName'] as String,
      stationAddress: json['stationAddress'] as String,
      connectorType: $enumDecode(_$ConnectorTypeEnumMap, json['connectorType']),
      connectorPower: (json['connectorPower'] as num).toDouble(),
      userName: json['userName'] as String?,
      userEmail: json['userEmail'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ChargingSessionToJson(ChargingSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'reservationId': instance.reservationId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'durationMinutes': instance.durationMinutes,
      'energyConsumed': instance.energyConsumed,
      'cost': instance.cost,
      'status': instance.status,
      'stationName': instance.stationName,
      'stationAddress': instance.stationAddress,
      'connectorType': _$ConnectorTypeEnumMap[instance.connectorType]!,
      'connectorPower': instance.connectorPower,
      'userName': instance.userName,
      'userEmail': instance.userEmail,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ConnectorTypeEnumMap = {
  ConnectorType.ccs1: 'ccs1',
  ConnectorType.ccs2: 'ccs2',
  ConnectorType.chademo: 'chademo',
  ConnectorType.type2: 'type2',
  ConnectorType.tesla: 'tesla',
  ConnectorType.j1772: 'j1772',
};

StartChargingRequest _$StartChargingRequestFromJson(
        Map<String, dynamic> json) =>
    StartChargingRequest(
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      reservationId: json['reservationId'] as String?,
    );

Map<String, dynamic> _$StartChargingRequestToJson(
        StartChargingRequest instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'reservationId': instance.reservationId,
    };
