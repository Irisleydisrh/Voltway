import 'dart:async';
import 'dart:math';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/data/datasources/payment_service.dart';

enum ChargingSimulationType {
  complete, // Carga completa hasta 100%
  partial,  // Carga parcial con detención manual
  interrupted // Carga interrumpida por error
}

class ChargingSessionSimulator {
  static final ChargingSessionSimulator _instance = ChargingSessionSimulator._internal();
  factory ChargingSessionSimulator() => _instance;
  ChargingSessionSimulator._internal();

  // Stream controllers para notificar cambios en tiempo real
  final _sessionStatusController = StreamController<ChargingSession>.broadcast();
  final _chargingProgressController = StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<ChargingSession> get sessionStatusStream => _sessionStatusController.stream;
  Stream<Map<String, dynamic>> get chargingProgressStream => _chargingProgressController.stream;

  // Variables de simulación
  Timer? _simulationTimer;
  ChargingSession? _currentSession;
  double _currentBatteryLevel = 0.0;
  double _targetBatteryLevel = 100.0;
  double _powerKw = 22.0; // Potencia del cargador en kW
  double _pricePerKwh = 0.35; // Precio por kWh en CUP
  bool _isSimulating = false;

  // Configuración de la simulación
  final double _batteryCapacity = 75.0; // Capacidad de batería en kWh
  final double _chargingEfficiency = 0.95; // Eficiencia de carga (95%)

  /// Inicia una simulación de sesión de carga
  Future<ChargingSession> startChargingSession({
    required String stationId,
    required String stationName,
    required String userId,
    required String vehicleId,
    required double initialBatteryLevel,
    required double targetBatteryLevel,
    required ChargingSimulationType simulationType,
    double? customPowerKw,
    double? customPricePerKwh,
  }) async {
    if (_isSimulating) {
      throw Exception('Ya hay una simulación en curso');
    }

    // Configurar parámetros de simulación
    _currentBatteryLevel = initialBatteryLevel;
    _targetBatteryLevel = targetBatteryLevel;
    _powerKw = customPowerKw ?? _powerKw;
    _pricePerKwh = customPricePerKwh ?? _pricePerKwh;

    // Crear nueva sesión de carga
    _currentSession = ChargingSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      vehicleId: vehicleId,
      stationId: stationId,
      stationName: stationName,
      startTime: DateTime.now(),
      status: ChargingSessionStatus.inProgress,
      energyDelivered: 0.0,
      cost: 0.0,
      transactionId: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      metadata: {
        'simulationType': simulationType.toString(),
        'initialBatteryLevel': initialBatteryLevel,
        'targetBatteryLevel': targetBatteryLevel,
        'powerKw': _powerKw,
        'pricePerKwh': _pricePerKwh,
        'batteryCapacity': _batteryCapacity,
      },
    );

    _isSimulating = true;
    
    // Notificar inicio de sesión
    _sessionStatusController.add(_currentSession!);
    
    // Iniciar simulación según el tipo
    switch (simulationType) {
      case ChargingSimulationType.complete:
        _startCompleteChargingSimulation();
        break;
      case ChargingSimulationType.partial:
        _startPartialChargingSimulation();
        break;
      case ChargingSimulationType.interrupted:
        _startInterruptedChargingSimulation();
        break;
    }

    return _currentSession!;
  }

  /// Simula una carga completa hasta el nivel objetivo
  void _startCompleteChargingSimulation() {
    _simulationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isSimulating || _currentSession == null) {
        timer.cancel();
        return;
      }

      // Calcular incremento de batería
      final energyPerSecond = (_powerKw * _chargingEfficiency) / 3600; // kWh por segundo
      final batteryIncrement = (energyPerSecond / _batteryCapacity) * 100; // Porcentaje por segundo
      
      _currentBatteryLevel += batteryIncrement;
      
      // Limitar al nivel objetivo
      if (_currentBatteryLevel >= _targetBatteryLevel) {
        _currentBatteryLevel = _targetBatteryLevel;
        _completeChargingSession();
        timer.cancel();
        return;
      }

      // Calcular energía entregada y costo
      final energyDelivered = (_currentBatteryLevel - _currentSession!.metadata!['initialBatteryLevel']) * _batteryCapacity / 100;
      final cost = energyDelivered * _pricePerKwh;

      // Actualizar sesión
      _currentSession = _currentSession!.copyWith(
        energyDelivered: energyDelivered,
        cost: cost,
      );

      // Notificar progreso
      _notifyProgress();
    });
  }

  /// Simula una carga parcial con detención manual
  void _startPartialChargingSimulation() {
    final random = Random();
    final stopAfterMinutes = 15 + random.nextInt(45); // Detener entre 15-60 minutos
    
    _simulationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isSimulating || _currentSession == null) {
        timer.cancel();
        return;
      }

      // Calcular incremento de batería
      final energyPerSecond = (_powerKw * _chargingEfficiency) / 3600;
      final batteryIncrement = (energyPerSecond / _batteryCapacity) * 100;
      
      _currentBatteryLevel += batteryIncrement;

      // Calcular energía entregada y costo
      final energyDelivered = (_currentBatteryLevel - _currentSession!.metadata!['initialBatteryLevel']) * _batteryCapacity / 100;
      final cost = energyDelivered * _pricePerKwh;

      // Actualizar sesión
      _currentSession = _currentSession!.copyWith(
        energyDelivered: energyDelivered,
        cost: cost,
      );

      // Notificar progreso
      _notifyProgress();

      // Detener después del tiempo especificado
      final elapsedMinutes = DateTime.now().difference(_currentSession!.startTime).inMinutes;
      if (elapsedMinutes >= stopAfterMinutes) {
        _stopChargingSession();
        timer.cancel();
      }
    });
  }

  /// Simula una carga interrumpida por error
  void _startInterruptedChargingSimulation() {
    final random = Random();
    final interruptAfterMinutes = 5 + random.nextInt(10); // Interrumpir entre 5-15 minutos
    
    _simulationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isSimulating || _currentSession == null) {
        timer.cancel();
        return;
      }

      // Calcular incremento de batería
      final energyPerSecond = (_powerKw * _chargingEfficiency) / 3600;
      final batteryIncrement = (energyPerSecond / _batteryCapacity) * 100;
      
      _currentBatteryLevel += batteryIncrement;

      // Calcular energía entregada y costo
      final energyDelivered = (_currentBatteryLevel - _currentSession!.metadata!['initialBatteryLevel']) * _batteryCapacity / 100;
      final cost = energyDelivered * _pricePerKwh;

      // Actualizar sesión
      _currentSession = _currentSession!.copyWith(
        energyDelivered: energyDelivered,
        cost: cost,
      );

      // Notificar progreso
      _notifyProgress();

      // Interrumpir después del tiempo especificado
      final elapsedMinutes = DateTime.now().difference(_currentSession!.startTime).inMinutes;
      if (elapsedMinutes >= interruptAfterMinutes) {
        _interruptChargingSession();
        timer.cancel();
      }
    });
  }

  /// Detiene manualmente la sesión de carga
  Future<void> stopChargingSession() async {
    if (!_isSimulating || _currentSession == null) {
      throw Exception('No hay una simulación activa');
    }

    _stopChargingSession();
  }

  void _stopChargingSession() {
    _isSimulating = false;
    _simulationTimer?.cancel();

    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        endTime: DateTime.now(),
        status: ChargingSessionStatus.completed,
      );

      _sessionStatusController.add(_currentSession!);
    }
  }

  void _completeChargingSession() {
    _isSimulating = false;
    _simulationTimer?.cancel();

    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        endTime: DateTime.now(),
        status: ChargingSessionStatus.completed,
      );

      _sessionStatusController.add(_currentSession!);
    }
  }

  void _interruptChargingSession() {
    _isSimulating = false;
    _simulationTimer?.cancel();

    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        endTime: DateTime.now(),
        status: ChargingSessionStatus.failed,
      );

      _sessionStatusController.add(_currentSession!);
    }
  }

  void _notifyProgress() {
    if (_currentSession != null) {
      _sessionStatusController.add(_currentSession!);
      
      _chargingProgressController.add({
        'batteryLevel': _currentBatteryLevel,
        'energyDelivered': _currentSession!.energyDelivered,
        'cost': _currentSession!.cost,
        'elapsedTime': DateTime.now().difference(_currentSession!.startTime),
        'estimatedTimeRemaining': _calculateEstimatedTimeRemaining(),
      });
    }
  }

  Duration _calculateEstimatedTimeRemaining() {
    if (_currentBatteryLevel >= _targetBatteryLevel) return Duration.zero;
    
    final remainingBattery = _targetBatteryLevel - _currentBatteryLevel;
    final energyPerSecond = (_powerKw * _chargingEfficiency) / 3600;
    final batteryIncrementPerSecond = (energyPerSecond / _batteryCapacity) * 100;
    
    final secondsRemaining = remainingBattery / batteryIncrementPerSecond;
    return Duration(seconds: secondsRemaining.toInt());
  }

  /// Obtiene la sesión actual
  ChargingSession? get currentSession => _currentSession;

  /// Verifica si hay una simulación activa
  bool get isSimulating => _isSimulating;

  /// Obtiene el nivel actual de batería
  double get currentBatteryLevel => _currentBatteryLevel;

  /// Calcula el precio total de la sesión
  double calculateSessionPrice() {
    if (_currentSession == null) return 0.0;
    return _currentSession!.cost;
  }

  /// Genera un recibo digital para la sesión
  Future<void> generateAndShareReceipt() async {
    if (_currentSession == null) {
      throw Exception('No hay una sesión de carga para generar recibo');
    }

    if (_currentSession!.status != ChargingSessionStatus.completed) {
      throw Exception('La sesión debe estar completada para generar el recibo');
    }

    try {
      final paymentService = PaymentService();
      await paymentService.shareReceipt(_currentSession!);
    } catch (e) {
      throw Exception('Error al generar el recibo: $e');
    }
  }

  /// Limpia los recursos de la simulación
  void dispose() {
    _isSimulating = false;
    _simulationTimer?.cancel();
    _sessionStatusController.close();
    _chargingProgressController.close();
  }
} 
