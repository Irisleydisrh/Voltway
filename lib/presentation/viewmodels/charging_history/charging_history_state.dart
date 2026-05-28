import 'package:equatable/equatable.dart';
import 'package:voltway/domain/entities/charging_session.dart';

abstract class ChargingHistoryState extends Equatable {
  const ChargingHistoryState();

  @override
  List<Object?> get props => [];
}

class ChargingHistoryInitial extends ChargingHistoryState {}

class ChargingHistoryLoading extends ChargingHistoryState {}

class ChargingHistoryLoaded extends ChargingHistoryState {
  final List<ChargingSession> sessions;

  const ChargingHistoryLoaded(this.sessions);

  @override
  List<Object?> get props => [sessions];
}

class ChargingHistoryError extends ChargingHistoryState {
  final String message;

  const ChargingHistoryError(this.message);

  @override
  List<Object?> get props => [message];
} 
