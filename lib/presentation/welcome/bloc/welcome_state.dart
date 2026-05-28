import 'package:equatable/equatable.dart';

abstract class WelcomeState extends Equatable {
  const WelcomeState();

  @override
  List<Object> get props => [];
}

class WelcomeInitial extends WelcomeState {}

class WelcomeLoading extends WelcomeState {}

class WelcomeLoaded extends WelcomeState {
  final double batteryLevel;
  final String estimatedChargingTime;
  final String nearestStation;
  final double distanceToStation;
  final int estimatedArrivalTime;

  const WelcomeLoaded({
    required this.batteryLevel,
    required this.estimatedChargingTime,
    required this.nearestStation,
    required this.distanceToStation,
    required this.estimatedArrivalTime,
  });

  @override
  List<Object> get props => [
        batteryLevel,
        estimatedChargingTime,
        nearestStation,
        distanceToStation,
        estimatedArrivalTime,
      ];
}

class WelcomeError extends WelcomeState {
  final String message;

  const WelcomeError(this.message);

  @override
  List<Object> get props => [message];
}
