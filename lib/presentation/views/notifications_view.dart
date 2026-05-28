import 'package:flutter/material.dart';
import 'package:voltway/domain/entities/notification_model.dart';
import 'package:voltway/presentation/widgets/notifications/notification_list.dart';

class NotificationsScreen extends StatelessWidget {
  final List<NotificationModel> notifications;
  final VoidCallback? onRefresh;
  final Function(NotificationModel)? onNotificationTap;
  final Function(NotificationModel)? onNotificationDismiss;

  const NotificationsScreen({
    super.key,
    required this.notifications,
    this.onRefresh,
    this.onNotificationTap,
    this.onNotificationDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: () {
                // TODO: Implementar marcar todas como leídas
              },
            ),
        ],
      ),
      body: NotificationList(
        notifications: notifications,
        onRefresh: onRefresh,
        onNotificationTap: onNotificationTap,
        onNotificationDismiss: onNotificationDismiss,
      ),
    );
  }
} 
