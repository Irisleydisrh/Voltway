import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/data/datasources/postgres_datasource.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/presentation/viewmodels/charging_history/charging_history_event.dart';
import 'package:voltway/presentation/viewmodels/charging_history/charging_history_state.dart';

class ChargingHistoryViewModel
    extends Bloc<ChargingHistoryEvent, ChargingHistoryState> {
  final PostgresDatasource _datasource;
  final AuthRepository _authRepository;

  ChargingHistoryViewModel({
    PostgresDatasource? datasource,
    AuthRepository? authRepository,
  })  : _datasource = datasource ?? getIt<PostgresDatasource>(),
        _authRepository = authRepository ?? getIt<AuthRepository>(),
        super(ChargingHistoryInitial()) {
    on<LoadChargingHistory>(_onLoadChargingHistory);
    on<FilterChargingHistory>(_onFilterChargingHistory);
  }

  ChargingSessionStatus _mapStatus(String? status) {
    switch (status) {
      case 'active':
        return ChargingSessionStatus.inProgress;
      case 'completed':
        return ChargingSessionStatus.completed;
      case 'interrupted':
        return ChargingSessionStatus.cancelled;
      case 'failed':
        return ChargingSessionStatus.failed;
      default:
        return ChargingSessionStatus.scheduled;
    }
  }

  ChargingSession _mapSession(Map<String, dynamic> data) {
    final startTimeValue = data['start_time'];
    final endTimeValue = data['end_time'];

    return ChargingSession(
      id: data['id'].toString(),
      userId: data['user_id'].toString(),
      vehicleId: data['vehicle_id']?.toString() ?? '',
      stationId: data['station_id'].toString(),
      stationName: data['station_name'] as String? ?? 'Estacion',
      startTime: startTimeValue is DateTime
          ? startTimeValue
          : DateTime.tryParse(startTimeValue?.toString() ?? '') ??
              DateTime.now(),
      endTime: endTimeValue == null
          ? null
          : endTimeValue is DateTime
              ? endTimeValue
              : DateTime.tryParse(endTimeValue.toString()),
      energyDelivered: (data['energy_delivered'] as num?)?.toDouble() ?? 0.0,
      cost: (data['cost'] as num?)?.toDouble() ?? 0.0,
      status: _mapStatus(data['status'] as String?),
      transactionId: '',
    );
  }

  Future<List<ChargingSession>> _loadSessions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final currentUser = await _authRepository.getCurrentUser();
    if (currentUser == null) return [];

    final sql = StringBuffer('''
      SELECT
        cs.id,
        cs.user_id,
        cs.vehicle_id,
        cs.station_id,
        s.name AS station_name,
        cs.start_time,
        cs.end_time,
        cs.energy_delivered,
        cs.cost,
        cs.status
      FROM charging_sessions cs
      JOIN stations s ON s.id = cs.station_id
      WHERE cs.user_id = @user_id
    ''');

    final params = <String, dynamic>{'user_id': currentUser.id};

    if (startDate != null) {
      sql.write(' AND cs.start_time >= @start_date');
      params['start_date'] = startDate.toIso8601String();
    }

    if (endDate != null) {
      sql.write(' AND cs.start_time <= @end_date');
      params['end_date'] = endDate.toIso8601String();
    }

    sql.write(' ORDER BY cs.start_time DESC');

    final results = await _datasource.query(
      sql.toString(),
      substitutionValues: params,
    );

    return results.map((row) => _mapSession(row.toColumnMap())).toList();
  }

  Future<void> _onLoadChargingHistory(
    LoadChargingHistory event,
    Emitter<ChargingHistoryState> emit,
  ) async {
    try {
      emit(ChargingHistoryLoading());
      final sessions = await _loadSessions();
      emit(ChargingHistoryLoaded(sessions));
    } catch (e) {
      emit(ChargingHistoryError(e.toString()));
    }
  }

  Future<void> _onFilterChargingHistory(
    FilterChargingHistory event,
    Emitter<ChargingHistoryState> emit,
  ) async {
    try {
      emit(ChargingHistoryLoading());
      final sessions = await _loadSessions(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(ChargingHistoryLoaded(sessions));
    } catch (e) {
      emit(ChargingHistoryError(e.toString()));
    }
  }
}
