import 'package:freezed_annotation/freezed_annotation.dart';

part 'station_failures.freezed.dart';

@freezed
class StationFailure with _$StationFailure {
  const factory StationFailure.serverError() = _ServerError;
  const factory StationFailure.unauthorized() = _Unauthorized;
  const factory StationFailure.stationOffline() = _StationOffline;
  const factory StationFailure.stationNotAvailable() = _StationNotAvailable;
  const factory StationFailure.stationNotFound() = _StationNotFound;
  const factory StationFailure.invalidReservationTime() = _InvalidReservationTime;
  const factory StationFailure.reservationConflict() = _ReservationConflict;
  const factory StationFailure.networkError() = _NetworkError;
} 
