import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/presentation/welcome/bloc/welcome_event.dart';
import 'package:voltway/presentation/welcome/bloc/welcome_state.dart';

class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  WelcomeBloc() : super(WelcomeInitial()) {
    on<LoadWelcomeData>(_onLoadWelcomeData);
    on<NavigateToLogin>(_onNavigateToLogin);
    on<NavigateToRegister>(_onNavigateToRegister);
  }

  Future<void> _onLoadWelcomeData(
    LoadWelcomeData event,
    Emitter<WelcomeState> emit,
  ) async {
    emit(WelcomeLoading());
    try {
      // Aquí iría la lógica para cargar los datos reales
      // Por ahora usamos datos de ejemplo
      emit(const WelcomeLoaded(
        batteryLevel: 75.0,
        estimatedChargingTime: '45 min',
        nearestStation: 'Estación RF19',
        distanceToStation: 2.5,
        estimatedArrivalTime: 15,
      ));
    } catch (e) {
      emit(WelcomeError(e.toString()));
    }
  }

  void _onNavigateToLogin(
    NavigateToLogin event,
    Emitter<WelcomeState> emit,
  ) {
    // La navegación se manejará en el widget
  }

  void _onNavigateToRegister(
    NavigateToRegister event,
    Emitter<WelcomeState> emit,
  ) {
    // La navegación se manejará en el widget
  }
}
