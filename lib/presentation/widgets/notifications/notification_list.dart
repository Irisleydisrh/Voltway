import 'package:flutter/material.dart';
import 'package:voltway/domain/entities/notification_model.dart';
import 'package:voltway/presentation/widgets/notifications/notification_item.dart';

class NotificationList extends StatelessWidget {
  final List<NotificationModel> notifications;
  final VoidCallback? onRefresh;
  final Function(NotificationModel)? onNotificationTap;
  final Function(NotificationModel)? onNotificationDismiss;

  const NotificationList({
    super.key,
    required this.notifications,
    this.onRefresh,
    this.onNotificationTap,
    this.onNotificationDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return _buildEmptyState(context);
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh?.call(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return NotificationItem(
            notification: notification,
            onTap: () => onNotificationTap?.call(notification),
            onDismiss: () => onNotificationDismiss?.call(notification),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: theme.disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay notificaciones',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.disabledColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Las notificaciones aparecerán aquí',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }
} 
