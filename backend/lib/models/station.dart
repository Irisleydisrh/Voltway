import 'package:json_annotation/json_annotation.dart';

part 'station.g.dart';

@JsonSerializable()
class Location {
  final double latitude;
  final double longitude;
  final String? address;

  Location({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
  Map<String, dynamic> toJson() => _$LocationToJson(this);
}

enum StationStatus {
  active,
  maintenance,
  planned,
  inactive;

  String get value => name;

  static StationStatus fromString(String value) {
    return StationStatus.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => StationStatus.inactive,
    );
  }
}

enum ChargerStatus {
  available,
  charging,
  maintenance,
  outOfOrder;

  String get value => name;

  static ChargerStatus fromString(String value) {
    return ChargerStatus.values.firstWhere(
      (e) => e.name == value.toLowerCase() || (e == outOfOrder && value.toLowerCase() == 'out_of_order'),
      orElse: () => ChargerStatus.outOfOrder,
    );
  }
}

enum ConnectorType {
  ccs1,
  ccs2,
  chademo,
  type2,
  tesla,
  j1772;

  String get value => name;

  static ConnectorType fromString(String value) {
    return ConnectorType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => ConnectorType.type2,
    );
  }
}

enum ConnectorStatus {
  available,
  occupied,
  reserved,
  faulted,
  unavailable;

  String get value => name;

  static ConnectorStatus fromString(String value) {
    return ConnectorStatus.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => ConnectorStatus.unavailable,
    );
  }
}

@JsonSerializable()
class Connector {
  final String id;
  final String chargerId;
  final ConnectorType type;
  final double powerKw;
  final ConnectorStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Connector({
    required this.id,
    required this.chargerId,
    required this.type,
    required this.powerKw,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Connector.fromJson(Map<String, dynamic> json) =>
      _$ConnectorFromJson(json);
  Map<String, dynamic> toJson() => _$ConnectorToJson(this);
}

@JsonSerializable()
class Charger {
  final String id;
  final String stationId;
  final ChargerStatus status;
  final List<Connector> connectors;
  final DateTime createdAt;
  final DateTime updatedAt;

  Charger({
    required this.id,
    required this.stationId,
    required this.status,
    required this.connectors,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Charger.fromJson(Map<String, dynamic> json) =>
      _$ChargerFromJson(json);
  Map<String, dynamic> toJson() => _$ChargerToJson(this);
}

@JsonSerializable()
class Station {
  final String id;
  final String name;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final StationStatus status;
  final String ownerId;
  final List<Charger> chargers;
  final DateTime createdAt;
  final DateTime updatedAt;

  Station({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.ownerId,
    required this.chargers,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Station.fromJson(Map<String, dynamic> json) =>
      _$StationFromJson(json);
  Map<String, dynamic> toJson() => _$StationToJson(this);
}

@JsonSerializable()
class StationSearchRequest {
  final String? query;
  final double? latitude;
  final double? longitude;
  final double? radiusKm;
  final String? connectorType;
  final bool? availableOnly;
  final int? limit;
  final int? offset;

  StationSearchRequest({
    this.query,
    this.latitude,
    this.longitude,
    this.radiusKm,
    this.connectorType,
    this.availableOnly,
    this.limit,
    this.offset,
  });

  factory StationSearchRequest.fromJson(Map<String, dynamic> json) =>
      _$StationSearchRequestFromJson(json);
  Map<String, dynamic> toJson() => _$StationSearchRequestToJson(this);
}
