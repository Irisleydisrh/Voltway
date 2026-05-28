import 'package:flutter/material.dart';
import 'package:voltway/domain/entities/notification_model.dart';

class NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const NotificationItem({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: theme.colorScheme.error,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIcon(context),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            _formatDateTime(notification.createdAt),
                            style: theme.textTheme.bodySmall,
                          ),
                          if (!notification.isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final color = _getNotificationColor(context);
    
    IconData icon;
    switch (notification.type) {
      case NotificationType.chargingComplete:
        icon = Icons.check_circle;
        break;
      case NotificationType.chargingStarted:
        icon = Icons.electric_car;
        break;
      case NotificationType.chargingError:
        icon = Icons.error;
        break;
      case NotificationType.paymentSuccess:
        icon = Icons.payment;
        break;
      case NotificationType.paymentFailed:
        icon = Icons.payment;
        break;
      case NotificationType.stationStatus:
        icon = Icons.power;
        break;
      case NotificationType.reservationReminder:
        icon = Icons.calendar_today;
        break;
      case NotificationType.system:
        icon = Icons.info;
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

  Color _getNotificationColor(BuildContext context) {
    final theme = Theme.of(context);
    
    switch (notification.type) {
      case NotificationType.chargingComplete:
        return Colors.green;
      case NotificationType.chargingStarted:
        return theme.primaryColor;
      case NotificationType.chargingError:
        return theme.colorScheme.error;
      case NotificationType.paymentSuccess:
        return Colors.green;
      case NotificationType.paymentFailed:
        return theme.colorScheme.error;
      case NotificationType.stationStatus:
        return Colors.blue;
      case NotificationType.reservationReminder:
        return Colors.orange;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Ahora';
    }
  }
} 
