import 'package:freezed_annotation/freezed_annotation.dart';

part 'reservation_failures.freezed.dart';

@freezed
class ReservationFailure with _$ReservationFailure implements Exception {
  const factory ReservationFailure.unauthorized() = _Unauthorized;
  const factory ReservationFailure.stationNotAvailable() = _StationNotAvailable;
  const factory ReservationFailure.minimumTimeNotMet() = _MinimumTimeNotMet;
  const factory ReservationFailure.outsideOperatingHours() = _OutsideOperatingHours;
  const factory ReservationFailure.timeSlotConflict() = _TimeSlotConflict;
  const factory ReservationFailure.serverError(String message) = _ServerError;
} 
