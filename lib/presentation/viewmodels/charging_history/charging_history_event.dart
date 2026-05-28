import 'package:equatable/equatable.dart';

abstract class ChargingHistoryEvent extends Equatable {
  const ChargingHistoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadChargingHistory extends ChargingHistoryEvent {}

class FilterChargingHistory extends ChargingHistoryEvent {
  final DateTime startDate;
  final DateTime endDate;

  const FilterChargingHistory({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class ExportChargingHistory extends ChargingHistoryEvent {
  final String format; // 'pdf' or 'csv'
  final DateTime? startDate;
  final DateTime? endDate;

  const ExportChargingHistory({
    required this.format,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [format, startDate, endDate];
} 
