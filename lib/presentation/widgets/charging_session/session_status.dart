import 'package:flutter/material.dart';
import 'package:voltway/domain/entities/charging_session_model.dart';
import 'package:voltway/presentation/widgets/custom_button.dart';

class SessionStatus extends StatelessWidget {
  final ChargingSession session;
  final VoidCallback? onStop;
  final VoidCallback? onExtend;

  const SessionStatus({
    super.key,
    required this.session,
    this.onStop,
    this.onExtend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatusIcon(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getStatusText(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: _getStatusColor(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (session.energyDelivered != null)
                        Text(
                          '${session.energyDelivered!.toStringAsFixed(2)} kWh',
                          style: theme.textTheme.bodyLarge,
                        ),
                    ],
                  ),
                ),
                if (session.cost != null)
                  Text(
                    '\$${session.cost!.toStringAsFixed(2)}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.primaryColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Inicio: ${_formatDateTime(session.startTime)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (session.endTime != null)
                  Expanded(
                    child: Text(
                      'Fin: ${_formatDateTime(session.endTime!)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
            if (session.status == ChargingSessionStatus.inProgress) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Detener',
                      onPressed: onStop ?? () {},
                      type: ButtonType.outline,
                      icon: Icons.stop,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomButton(
                      text: 'Extender',
                      onPressed: onExtend ?? () {},
                      type: ButtonType.secondary,
                      icon: Icons.add,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context) {
    final color = _getStatusColor(context);
    
    IconData icon;
    switch (session.status) {
      case ChargingSessionStatus.scheduled:
        icon = Icons.schedule;
        break;
      case ChargingSessionStatus.inProgress:
        icon = Icons.electric_car;
        break;
      case ChargingSessionStatus.completed:
        icon = Icons.check_circle;
        break;
      case ChargingSessionStatus.cancelled:
        icon = Icons.cancel;
        break;
      case ChargingSessionStatus.failed:
        icon = Icons.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: 24,
      ),
    );
  }

  String _getStatusText() {
    switch (session.status) {
      case ChargingSessionStatus.scheduled:
        return 'Programada';
      case ChargingSessionStatus.inProgress:
        return 'En Progreso';
      case ChargingSessionStatus.completed:
        return 'Completada';
      case ChargingSessionStatus.cancelled:
        return 'Cancelada';
      case ChargingSessionStatus.failed:
        return 'Fallida';
    }
  }

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);
    
    switch (session.status) {
      case ChargingSessionStatus.scheduled:
        return Colors.blue;
      case ChargingSessionStatus.inProgress:
        return Colors.green;
      case ChargingSessionStatus.completed:
        return theme.primaryColor;
      case ChargingSessionStatus.cancelled:
        return Colors.grey;
      case ChargingSessionStatus.failed:
        return theme.colorScheme.error;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
} 
