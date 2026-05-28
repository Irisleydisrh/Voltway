import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum ConnectorType { type1, type2, ccs, chademo, tesla }

enum StationStatus { available, partiallyOccupied, full, maintenance }

class Connector {
  final String id;
  final ConnectorType type;
  final double power;
  final bool isAvailable;
  final double? currentPrice;

  const Connector({
    required this.id,
    required this.type,
    required this.power,
    required this.isAvailable,
    this.currentPrice,
  });

  factory Connector.fromJson(Map<String, dynamic> json) {
    return Connector(
      id: json['id'] as String,
      type: ConnectorType.values.firstWhere(
        (e) => e.toString() == 'ConnectorType.${json['type']}',
      ),
      power: (json['power'] as num).toDouble(),
      isAvailable: json['isAvailable'] as bool,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'power': power,
      'isAvailable': isAvailable,
      'currentPrice': currentPrice,
    };
  }
}

class ChargingStation extends Equatable {
  final String id;
  final String name;
  final LatLng location;
  final String address;
  final List<Connector> connectors;
  final StationStatus status;
  final double rating;
  final bool isFastCharging;
  final bool allowsReservation;
  final Map<String, dynamic>? metadata;
  final DateTime lastUpdated;

  const ChargingStation({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.connectors,
    required this.status,
    this.rating = 0.0,
    required this.isFastCharging,
    required this.allowsReservation,
    this.metadata,
    required this.lastUpdated,
  });

  factory ChargingStation.fromJson(Map<String, dynamic> json) {
    return ChargingStation(
      id: json['id'] as String,
      name: json['name'] as String,
      location: LatLng(
        (json['location']['latitude'] as num).toDouble(),
        (json['location']['longitude'] as num).toDouble(),
      ),
      address: json['address'] as String,
      connectors: (json['connectors'] as List)
          .map((e) => Connector.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: StationStatus.values.firstWhere(
        (e) => e.toString() == 'StationStatus.${json['status']}',
      ),
      rating: (json['rating'] as num).toDouble(),
      isFastCharging: json['isFastCharging'] as bool,
      allowsReservation: json['allowsReservation'] as bool,
      metadata: json['metadata'] as Map<String, dynamic>?,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
      },
      'address': address,
      'connectors': connectors.map((e) => e.toJson()).toList(),
      'status': status.toString().split('.').last,
      'rating': rating,
      'isFastCharging': isFastCharging,
      'allowsReservation': allowsReservation,
      'metadata': metadata,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  ChargingStation copyWith({
    String? id,
    String? name,
    LatLng? location,
    String? address,
    List<Connector>? connectors,
    StationStatus? status,
    double? rating,
    bool? isFastCharging,
    bool? allowsReservation,
    Map<String, dynamic>? metadata,
    DateTime? lastUpdated,
  }) {
    return ChargingStation(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      address: address ?? this.address,
      connectors: connectors ?? this.connectors,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      isFastCharging: isFastCharging ?? this.isFastCharging,
      allowsReservation: allowsReservation ?? this.allowsReservation,
      metadata: metadata ?? this.metadata,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        location,
        address,
        connectors,
        status,
        rating,
        isFastCharging,
        allowsReservation,
        metadata,
        lastUpdated,
      ];
}
