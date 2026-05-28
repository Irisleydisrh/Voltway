import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/domain/entities/charging_point.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/reservation_repository.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';

class ReservationScreen extends StatefulWidget {
  final Map<String, dynamic> station;
  final ChargingPoint chargingPoint;

  const ReservationScreen({
    super.key,
    required this.station,
    required this.chargingPoint,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  Duration _duration = const Duration(minutes: 30);
  bool _isLoading = false;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final _authRepository = getIt<AuthRepository>();

  final List<Duration> _availableDurations = [
    const Duration(minutes: 30),
    const Duration(minutes: 45),
    const Duration(hours: 1),
    const Duration(hours: 1, minutes: 30),
    const Duration(hours: 2),
  ];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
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

  Future<void> _initializeNotifications() async {
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _notifications.initialize(initSettings);
  }

  Future<void> _scheduleNotification(DateTime reservationTime) async {
    const androidDetails = AndroidNotificationDetails(
      'reservations_channel',
      'Reservaciones',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    // Notificar 30 minutos antes
    final reminderTime = reservationTime.subtract(const Duration(minutes: 30));
    // Check if reminder time is in future
    if (reminderTime.isBefore(DateTime.now())) {
        return; 
    }

    await _notifications.zonedSchedule(
      0,
      'Recordatorio de reserva',
      'Tu reserva en ${widget.station['name']} comienza en 30 minutos',
      tz.TZDateTime.from(reminderTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<bool> _checkOperatingHours(DateTime startTime, int duration) {
       // Verificar horario de operación de la estación
      final operatingHours = widget.station['operatingHours'] as Map<String, dynamic>? ?? {
        'monday': '06:00-22:00',
        'tuesday': '06:00-22:00',
        'wednesday': '06:00-22:00',
        'thursday': '06:00-22:00',
        'friday': '06:00-22:00',
        'saturday': '06:00-22:00',
        'sunday': '06:00-22:00',
      };
      
      final dayOfWeek = DateFormat('EEEE').format(startTime).toLowerCase();
      final hours = operatingHours[dayOfWeek] as String? ?? '06:00-22:00';
      
      if (hours == 'closed') return Future.value(false);

      final times = hours.split('-');
      if (times.length != 2) return Future.value(true); // Default stay open if data is weird

      final openTime = times[0];
      final closeTime = times[1];
      
      final open = TimeOfDay.fromDateTime(DateFormat.Hm().parse(openTime));
      final close = TimeOfDay.fromDateTime(DateFormat.Hm().parse(closeTime));
      final time = TimeOfDay.fromDateTime(startTime);

      // Convertir a minutos para comparación
      final timeInMinutes = time.hour * 60 + time.minute;
      final openInMinutes = open.hour * 60 + open.minute;
      final closeInMinutes = close.hour * 60 + close.minute;

      return Future.value(timeInMinutes >= openInMinutes && 
             timeInMinutes + duration <= closeInMinutes);
  }

  Future<void> _createReservation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final startTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Verificar que la fecha no sea en el pasado
      if (startTime.isBefore(DateTime.now())) {
        throw Exception('No se pueden hacer reservas en el pasado');
      }

      // 1. Check Operating Hours (Local check)
      if (!await _checkOperatingHours(startTime, _duration.inMinutes)) {
          throw Exception('La estación está cerrada en este horario');
      }

      // 2. Check Availability via Repository (Database check)
      final repo = getIt<ReservationRepository>();
      final isAvailable = await repo.checkAvailability(
          stationId: widget.station['id'], 
          startTime: startTime, 
          durationMinutes: _duration.inMinutes
      );

      if (!isAvailable) {
        throw Exception('El horario seleccionado no está disponible (ya reservado)');
      }

      // Crear reserva
      final user = await _authRepository.getCurrentUser();
      if (user == null) throw Exception('Usuario no autenticado');

      final result = await repo.createReservation({
        'user_id': user.id,
        'station_id': widget.station['id'],
        'station_name': widget.station['name'],
        'charging_point_id': widget.chargingPoint.id,
        'start_time': startTime.toIso8601String(),
        'duration': _duration.inMinutes,
        'status': 'active',
        'notes': _notesController.text,
        'created_at': DateTime.now().toIso8601String(),
        'estimated_cost': _calculateEstimatedCost(),
      });

      result.fold(
          (failure) => throw Exception(failure),
          (_) async {
              // Programar notificación
              await _scheduleNotification(startTime);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Reserva creada exitosamente'),
                    backgroundColor: AppTheme.primaryGreen,
                    duration: Duration(seconds: 2),
                ),
                );
                Navigator.pop(context);
              }
          }
      );

    } catch (e) {
      if (mounted) {
        setState(() {
            _error = e.toString().replaceFirst('Exception: ', '');
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: AppTheme.errorColor,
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

  double _calculateEstimatedCost() {
    // Cálculo básico del costo estimado
    final basePrice = 0.15; // Precio por kWh
    final power = widget.chargingPoint.power;
    final hours = _duration.inMinutes / 60.0;
    return basePrice * power * hours;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      locale: const Locale('es', 'ES'),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.white,
              surface: AppTheme.surfaceColor,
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
          data: AppTheme.darkTheme.copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.white,
              surface: AppTheme.surfaceColor,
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
          ),
        ),
        backgroundColor: AppTheme.darkBackground,
        foregroundColor: Colors.white,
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
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.location_on,
                            widget.station['name'] ?? 'Estación de Carga',
                          ),
                          _buildInfoRow(
                            Icons.ev_station,
                            'Punto: ${widget.chargingPoint.id}',
                          ),
                          _buildInfoRow(
                            Icons.power,
                            'Potencia: ${widget.chargingPoint.power} kW',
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

                  // Selección de fecha
                  Card(
                    color: AppTheme.surfaceColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fecha de Reserva',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                borderRadius: BorderRadius.circular(8),
                                color: AppTheme.darkBackground,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, color: AppTheme.primaryBlue),
                                  const SizedBox(width: 12),
                                  Text(
                                    DateFormat('EEEE, d MMMM yyyy', 'es_ES').format(_selectedDate),
                                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Selección de hora
                  Card(
                    color: AppTheme.surfaceColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hora de Inicio',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => _selectTime(context),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                borderRadius: BorderRadius.circular(8),
                                color: AppTheme.darkBackground,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time, color: AppTheme.primaryBlue),
                                  const SizedBox(width: 12),
                                  Text(
                                    _selectedTime.format(context),
                                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Duración de la reserva
                  Card(
                    color: AppTheme.surfaceColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableDurations.map((duration) {
                              final isSelected = duration == _duration;
                              return ChoiceChip(
                                label: Text(
                                  _formatDuration(duration),
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() {
                                      _duration = duration;
                                    });
                                  }
                                },
                                backgroundColor: AppTheme.darkBackground,
                                selectedColor: AppTheme.primaryGreen,
                                checkmarkColor: Colors.white,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Notas adicionales
                  Card(
                    color: AppTheme.surfaceColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Agrega notas sobre tu reserva...',
                              hintStyle: const TextStyle(color: AppTheme.textSecondary),
                              fillColor: AppTheme.darkBackground,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Botón de confirmar reserva
                  ElevatedButton(
                    onPressed: _isLoading ? null : _createReservation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      disabledBackgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.3),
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
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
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
              style: GoogleFonts.poppins(fontSize: 16, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      if (duration.inMinutes % 60 == 0) {
        return '${duration.inHours}h';
      } else {
        return '${duration.inHours}h ${duration.inMinutes % 60}m';
      }
    } else {
      return '${duration.inMinutes}m';
    }
  }
}
