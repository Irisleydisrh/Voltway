import 'package:flutter/material.dart';
import 'package:voltway/presentation/widgets/notifications/notification_badge.dart';

class NotificationButton extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onTap;
  final Color? iconColor;
  final double iconSize;
  final double badgeSize;

  const NotificationButton({
    super.key,
    required this.unreadCount,
    required this.onTap,
    this.iconColor,
    this.iconSize = 24,
    this.badgeSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_outlined,
            color: iconColor,
            size: iconSize,
          ),
          onPressed: onTap,
        ),
        Positioned(
          right: 0,
          top: 0,
          child: NotificationBadge(
            count: unreadCount,
            size: badgeSize,
          ),
        ),
      ],
    );
  }
} 
