// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
    );

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
    };

Connector _$ConnectorFromJson(Map<String, dynamic> json) => Connector(
      id: json['id'] as String,
      chargerId: json['chargerId'] as String,
      type: $enumDecode(_$ConnectorTypeEnumMap, json['type']),
      powerKw: (json['powerKw'] as num).toDouble(),
      status: $enumDecode(_$ConnectorStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ConnectorToJson(Connector instance) => <String, dynamic>{
      'id': instance.id,
      'chargerId': instance.chargerId,
      'type': _$ConnectorTypeEnumMap[instance.type]!,
      'powerKw': instance.powerKw,
      'status': _$ConnectorStatusEnumMap[instance.status]!,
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

const _$ConnectorStatusEnumMap = {
  ConnectorStatus.available: 'available',
  ConnectorStatus.occupied: 'occupied',
  ConnectorStatus.reserved: 'reserved',
  ConnectorStatus.faulted: 'faulted',
  ConnectorStatus.unavailable: 'unavailable',
};

Charger _$ChargerFromJson(Map<String, dynamic> json) => Charger(
      id: json['id'] as String,
      stationId: json['stationId'] as String,
      status: $enumDecode(_$ChargerStatusEnumMap, json['status']),
      connectors: (json['connectors'] as List<dynamic>)
          .map((e) => Connector.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ChargerToJson(Charger instance) => <String, dynamic>{
      'id': instance.id,
      'stationId': instance.stationId,
      'status': _$ChargerStatusEnumMap[instance.status]!,
      'connectors': instance.connectors,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ChargerStatusEnumMap = {
  ChargerStatus.available: 'available',
  ChargerStatus.charging: 'charging',
  ChargerStatus.maintenance: 'maintenance',
  ChargerStatus.outOfOrder: 'outOfOrder',
};

Station _$StationFromJson(Map<String, dynamic> json) => Station(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      status: $enumDecode(_$StationStatusEnumMap, json['status']),
      ownerId: json['ownerId'] as String,
      chargers: (json['chargers'] as List<dynamic>)
          .map((e) => Charger.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$StationToJson(Station instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'status': _$StationStatusEnumMap[instance.status]!,
      'ownerId': instance.ownerId,
      'chargers': instance.chargers,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$StationStatusEnumMap = {
  StationStatus.active: 'active',
  StationStatus.maintenance: 'maintenance',
  StationStatus.planned: 'planned',
  StationStatus.inactive: 'inactive',
};

StationSearchRequest _$StationSearchRequestFromJson(
        Map<String, dynamic> json) =>
    StationSearchRequest(
      query: json['query'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      radiusKm: (json['radiusKm'] as num?)?.toDouble(),
      connectorType: json['connectorType'] as String?,
      availableOnly: json['availableOnly'] as bool?,
      limit: (json['limit'] as num?)?.toInt(),
      offset: (json['offset'] as num?)?.toInt(),
    );

Map<String, dynamic> _$StationSearchRequestToJson(
        StationSearchRequest instance) =>
    <String, dynamic>{
      'query': instance.query,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'radiusKm': instance.radiusKm,
      'connectorType': instance.connectorType,
      'availableOnly': instance.availableOnly,
      'limit': instance.limit,
      'offset': instance.offset,
    };
