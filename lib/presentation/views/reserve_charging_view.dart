import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/domain/entities/user.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/reservation_repository.dart';
import 'package:voltway/domain/repositories/user_repository.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';

class ReserveChargingScreen extends StatefulWidget {
  final Map<String, dynamic> station;

  const ReserveChargingScreen({
    super.key,
    required this.station,
  });

  @override
  State<ReserveChargingScreen> createState() => _ReserveChargingScreenState();
}

class _ReserveChargingScreenState extends State<ReserveChargingScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedConnector;
  int _estimatedDuration = 30; // minutos
  bool _isLoading = false;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _adjustInitialTime();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _adjustInitialTime() {
    // Ajustar la hora al siguiente intervalo de 30 minutos
    final now = DateTime.now();
    final minutes = now.minute;
    final remainder = minutes % 30;
    if (remainder != 0) {
      _selectedTime = TimeOfDay.fromDateTime(
        now.add(Duration(minutes: 30 - remainder)),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      locale: const Locale('es', 'ES'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade900,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade900,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  double _calculateEstimatedCost() {
    // Cálculo básico del costo estimado
    final basePrice = 0.15; // Precio por kWh
    final power = 22.0; // kW promedio
    final hours = _estimatedDuration / 60.0;
    return basePrice * power * hours;
  }

  Future<bool> _checkAvailability(DateTime startTime, int duration) async {
    try {
      return await getIt<ReservationRepository>().checkAvailability(
        stationId: widget.station['id'],
        startTime: startTime,
        durationMinutes: duration,
      );
    } catch (e) {
      return false;
    }
  }

  Future<User?> _resolveCurrentUser() async {
    final authUser = await getIt<AuthRepository>().getCurrentUser();
    if (authUser != null) {
      return authUser;
    }
    final fallback = await getIt<UserRepository>().getCurrentUser();
    return fallback.fold((_) => null, (user) => user);
  }

  Future<void> _makeReservation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedConnector == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un conector'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await _resolveCurrentUser();
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final reservationDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Verificar que la fecha no sea en el pasado
      if (reservationDateTime.isBefore(DateTime.now())) {
        throw Exception('No se pueden hacer reservas en el pasado');
      }

      // Verificar disponibilidad
      final isAvailable = await _checkAvailability(reservationDateTime, _estimatedDuration);
      if (!isAvailable) {
        throw Exception('El horario seleccionado no está disponible');
      }

      final endDateTime = reservationDateTime.add(Duration(minutes: _estimatedDuration));

      // Crear la reserva
      final result = await getIt<ReservationRepository>().createReservation({
        'userId': user.id,
        'stationId': widget.station['id'],
        'stationName': widget.station['name'],
        'connectorId': _selectedConnector,
        'startTime': reservationDateTime.toIso8601String(),
        'endTime': endDateTime.toIso8601String(),
        'duration': _estimatedDuration,
        'status': 'active',
        'notes': _notesController.text,
        'estimatedCost': _calculateEstimatedCost(),
      });

      result.fold(
        (failure) => throw Exception(failure),
        (_) => null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reserva creada exitosamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(
          'Reservar Punto de Carga',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Información de la estación
                  Card(
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información de la Estación',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.location_on,
                            widget.station['name'] ?? 'Estación de Carga',
                          ),
                          _buildInfoRow(
                            Icons.ev_station,
                            'Conectores disponibles: ${(widget.station['connectors'] as List).length}',
                          ),
                          _buildInfoRow(
                            Icons.power,
                            'Potencia: ${widget.station['isFastCharging'] == true ? 'Rápida' : 'Normal'}',
                          ),
                          _buildInfoRow(
                            Icons.attach_money,
                            'Costo estimado: \$${_calculateEstimatedCost().toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Selección de conector
                  Card(
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selecciona un Conector',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: (widget.station['connectors'] as List).map((type) {
                              final connectorType = type as String;
                              return ChoiceChip(
                                label: Text(
                                  connectorType,
                                  style: GoogleFonts.poppins(
                                    color: _selectedConnector == connectorType ? Colors.white : Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                selected: _selectedConnector == connectorType,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedConnector = selected ? connectorType : null;
                                  });
                                },
                                backgroundColor: Colors.white.withValues(alpha: 0.05),
                                selectedColor: AppTheme.primaryBlue,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Selección de fecha y hora
                  Card(
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fecha y Hora de Reserva',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => _selectDate(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today, color: AppTheme.primaryBlue, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            DateFormat('d MMM yyyy', 'es_ES').format(_selectedDate),
                                            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap: () => _selectTime(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.access_time, color: AppTheme.primaryBlue, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _selectedTime.format(context),
                                            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Duración de la reserva
                  Card(
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Duración de la Reserva',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Slider(
                            value: _estimatedDuration.toDouble(),
                            min: 30,
                            max: 120,
                            divisions: 3,
                            activeColor: AppTheme.primaryBlue,
                            inactiveColor: Colors.white10,
                            label: '$_estimatedDuration min',
                            onChanged: (value) {
                              setState(() {
                                _estimatedDuration = value.round();
                              });
                            },
                          ),
                          Text(
                            'Duración seleccionada: $_estimatedDuration minutos',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Notas adicionales
                  Card(
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notas Adicionales (Opcional)',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Agrega notas sobre tu reserva...',
                              hintStyle: GoogleFonts.poppins(color: Colors.white38),
                              fillColor: Colors.white.withValues(alpha: 0.05),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Botón de confirmar reserva
                  ElevatedButton(
                    onPressed: _isLoading ? null : _makeReservation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: AppTheme.primaryGreen.withValues(alpha: 0.4),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Confirmar Reserva',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 
