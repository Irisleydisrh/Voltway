import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:voltway/presentation/viewmodels/charging_history_viewmodel.dart';
import 'package:voltway/presentation/viewmodels/charging_history/charging_history_event.dart';
import 'package:voltway/presentation/viewmodels/charging_history/charging_history_state.dart';
import 'package:voltway/injection_container.dart';

class ChargingHistoryScreen extends StatefulWidget {
  const ChargingHistoryScreen({super.key});

  @override
  State<ChargingHistoryScreen> createState() => _ChargingHistoryScreenState();
}

class _ChargingHistoryScreenState extends State<ChargingHistoryScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final dateFormat = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ChargingHistoryViewModel>()..add(LoadChargingHistory()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Historial de Cargas',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.blue.shade900,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_startDate != null && _endDate != null)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.blue.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filtro: ${dateFormat.format(_startDate!)} - ${dateFormat.format(_endDate!)}',
                      style: GoogleFonts.poppins(
                        color: Colors.blue.shade900,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                        context.read<ChargingHistoryViewModel>().add(LoadChargingHistory());
                      },
                      color: Colors.blue.shade900,
                    ),
                  ],
                ),
              ),
            Expanded(
              child: BlocBuilder<ChargingHistoryViewModel, ChargingHistoryState>(
                builder: (context, state) {
                  if (state is ChargingHistoryLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is ChargingHistoryLoaded) {
                    if (state.sessions.isEmpty) {
                      return Center(
                        child: Text(
                          'No hay historial de cargas',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: state.sessions.length,
                      itemBuilder: (context, index) {
                        final session = state.sessions[index];
                        final duration = session.endTime != null
                            ? session.endTime!.difference(session.startTime)
                            : Duration.zero;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: ListTile(
                            title: Text(
                              session.stationName,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                Text(
                                  'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(session.startTime)}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  'Duración: ${duration.inHours}h ${duration.inMinutes % 60}m',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  'Energía: ${session.energyDelivered.toStringAsFixed(2)} kWh',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  'Costo: \$${session.cost.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _getStatusColor(session.status),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _getStatusText(session.status),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }

                  if (state is ChargingHistoryError) {
                    return Center(
                      child: Text(
                        'Error: ${state.message}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.red,
                        ),
                      ),
                    );
                  }

                  return const Center(
                    child: Text('Estado no manejado'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilterDialog(BuildContext context) async {
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Filtrar por fecha',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Fecha inicial',
                  style: GoogleFonts.poppins(),
                ),
                subtitle: Text(
                  tempStartDate != null 
                    ? dateFormat.format(tempStartDate!)
                    : 'No seleccionada',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () async {
                  final DateTime now = DateTime.now();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(2020),
                    lastDate: now,
                  );
                  if (date != null) {
                    tempStartDate = date;
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pop();
                    _showFilterDialog(context);
                  }
                },
              ),
              ListTile(
                title: Text(
                  'Fecha final',
                  style: GoogleFonts.poppins(),
                ),
                subtitle: Text(
                  tempEndDate != null 
                    ? dateFormat.format(tempEndDate!)
                    : 'No seleccionada',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () async {
                  final DateTime now = DateTime.now();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: tempStartDate ?? DateTime(2020),
                    lastDate: now,
                  );
                  if (date != null) {
                    tempEndDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pop();
                    _showFilterDialog(context);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(),
              ),
            ),
            TextButton(
              onPressed: () {
                if (tempStartDate != null && tempEndDate != null) {
                  setState(() {
                    _startDate = tempStartDate;
                    _endDate = tempEndDate;
                  });
                  context.read<ChargingHistoryViewModel>().add(
                    FilterChargingHistory(
                      startDate: tempStartDate!,
                      endDate: tempEndDate!,
                    ),
                  );
                }
                Navigator.of(context).pop();
              },
              child: Text(
                'Aplicar',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(ChargingSessionStatus status) {
    switch (status) {
      case ChargingSessionStatus.completed:
        return Colors.green;
      case ChargingSessionStatus.inProgress:
        return Colors.blue;
      case ChargingSessionStatus.failed:
        return Colors.red;
      case ChargingSessionStatus.cancelled:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(ChargingSessionStatus status) {
    switch (status) {
      case ChargingSessionStatus.completed:
        return 'Completado';
      case ChargingSessionStatus.inProgress:
        return 'En progreso';
      case ChargingSessionStatus.failed:
        return 'Fallido';
      case ChargingSessionStatus.cancelled:
        return 'Cancelado';
      default:
        return 'Desconocido';
    }
  }
} 
