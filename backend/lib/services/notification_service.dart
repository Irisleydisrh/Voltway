import '../core/database/database_connection.dart';
import '../models/notification.dart';

class NotificationService {
  final DatabaseConnection _db;

  NotificationService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Send notification - crea y optionally envía push notification
  Future<Notification> sendNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
    List<String>? channels,
    String? priority,
    DateTime? scheduledFor,
  }) async {
    // Crear la notificación en la base de datos
    final notification = await createNotification(
      userId: userId,
      type: NotificationType.fromString(type),
      title: title,
      message: message,
      data: data,
    );

    // Aquí se integraría con Firebase/FCM para enviar push
    // Por ahora solo guardamos en la DB

    return notification;
  }

  /// Get notification by ID
  Future<Notification?> getNotificationById(String notificationId) async {
    final result = await _db.query('''
      SELECT id, user_id, type, title, message, data, is_read, created_at, read_at
      FROM notifications WHERE id = @id
    ''', substitutionValues: {'id': notificationId});

    if (result.isEmpty) return null;

    final row = result.first;
    return Notification(
      id: row[0] as String,
      userId: row[1] as String,
      type: NotificationType.fromString(row[2] as String),
      title: row[3] as String,
      message: row[4] as String,
      data: row[5] as Map<String, dynamic>?,
      isRead: row[6] as bool,
      createdAt: row[7] as DateTime,
      readAt: row[8] as DateTime?,
    );
  }

  /// Get unread count for a user
  Future<int> getUnreadCount(String userId) async {
    final result = await _db.query('''
      SELECT COUNT(*) FROM notifications WHERE user_id = @user_id AND is_read = false
    ''', substitutionValues: {'user_id': userId});

    return result.first[0] as int? ?? 0;
  }

  /// Get notification types available
  Future<List<Map<String, dynamic>>> getNotificationTypes() async {
    return [
      {
        'type': 'info',
        'name': 'Information',
        'description': 'General information'
      },
      {'type': 'warning', 'name': 'Warning', 'description': 'Warning messages'},
      {'type': 'error', 'name': 'Error', 'description': 'Error notifications'},
      {'type': 'success', 'name': 'Success', 'description': 'Success messages'},
      {
        'type': 'reservation_reminder',
        'name': 'Reservation Reminder',
        'description': 'Upcoming reservation alerts'
      },
      {
        'type': 'payment_success',
        'name': 'Payment Success',
        'description': 'Successful payment notifications'
      },
      {
        'type': 'charging_complete',
        'name': 'Charging Complete',
        'description': 'When charging session finishes'
      },
      {
        'type': 'station_available',
        'name': 'Station Available',
        'description': 'When a station becomes available'
      },
    ];
  }

  /// Update notification preferences for a user
  Future<void> updateNotificationPreferences(
      String userId, Map<String, bool> preferences) async {
    // Guardar preferencias del usuario para notificaciones
    await _db.query('''
      INSERT INTO user_notification_preferences (user_id, notification_type, enabled)
      VALUES (@user_id, @type, @enabled)
      ON CONFLICT (user_id, notification_type) DO UPDATE SET enabled = EXCLUDED.enabled
    ''', substitutionValues: {
      'user_id': userId,
      'type': 'general',
      'enabled': preferences['enabled'] ?? true,
    });
  }

  /// Get notification preferences for a user
  Future<Map<String, bool>> getNotificationPreferences(String userId) async {
    final result = await _db.query('''
      SELECT notification_type, enabled FROM user_notification_preferences WHERE user_id = @user_id
    ''', substitutionValues: {'user_id': userId});

    final preferences = <String, bool>{};
    for (final row in result) {
      preferences[row[0] as String] = row[1] as bool;
    }

    // Default preferences
    return {
      'reservation_reminder': preferences['reservation_reminder'] ?? true,
      'payment_success': preferences['payment_success'] ?? true,
      'charging_complete': preferences['charging_complete'] ?? true,
      'station_available': preferences['station_available'] ?? true,
      'promotions': preferences['promotions'] ?? false,
    };
  }

  /// Test notification - send a test notification
  Future<Notification> testNotification(String userId) async {
    return await sendNotification(
      userId: userId,
      title: 'Test Notification',
      message: 'This is a test notification from Voltway',
      type: 'info',
    );
  }

  /// Mark notification as read - wrapper para el método existente
  Future<void> markAsRead(String notificationId) async {
    await _db.query('''
      UPDATE notifications SET is_read = true, read_at = @read_at WHERE id = @id
    ''', substitutionValues: {
      'id': notificationId,
      'read_at': DateTime.now(),
    });
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    await _db.query(
      'DELETE FROM notifications WHERE id = @id',
      substitutionValues: {'id': notificationId},
    );
  }

  /// Delete all notifications for a user
  Future<void> deleteAllNotifications(String userId) async {
    await _db.query(
      'DELETE FROM notifications WHERE user_id = @user_id',
      substitutionValues: {'user_id': userId},
    );
  }

  /// Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    await _db.query('''
      UPDATE notifications SET is_read = true, read_at = @read_at 
      WHERE user_id = @user_id AND is_read = false
    ''', substitutionValues: {
      'user_id': userId,
      'read_at': DateTime.now(),
    });
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Create a new notification
  Future<Notification> createNotification({
    required String userId,
    required NotificationType type,
    required String title,
    required String message,
    Map<String, dynamic>? data,
  }) async {
    final notificationId =
        'notification_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO notifications (
        id, user_id, type, title, message, data, is_read, created_at
      ) VALUES (
        @id, @user_id, @type, @title, @message, @data, @is_read, @created_at
      )
    ''', substitutionValues: {
      'id': notificationId,
      'user_id': userId,
      'type': type.value,
      'title': title,
      'message': message,
      'data': data,
      'is_read': false,
      'created_at': DateTime.now(),
    });

    return Notification(
      id: notificationId,
      userId: userId,
      type: type,
      title: title,
      message: message,
      data: data,
      isRead: false,
      createdAt: DateTime.now(),
    );
  }

  /// Get notifications for a user
  Future<List<Notification>> getUserNotifications(
    String userId, {
    bool? onlyUnread,
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT id, user_id, type, title, message, data, is_read, created_at, read_at
      FROM notifications WHERE user_id = @user_id
    ''';

    final substitutionValues = <String, dynamic>{'user_id': userId};

    if (onlyUnread == true) {
      query += ' AND is_read = false';
    }

    query += ' ORDER BY created_at DESC';

    if (limit != null) {
      query += ' LIMIT @limit';
      substitutionValues['limit'] = limit;
    }

    if (offset != null) {
      query += ' OFFSET @offset';
      substitutionValues['offset'] = offset;
    }

    final result =
        await _db.query(query, substitutionValues: substitutionValues);
    final notifications = <Notification>[];

    for (final row in result) {
      final notification = Notification(
        id: row[0] as String,
        userId: row[1] as String,
        type: NotificationType.fromString(row[2] as String),
        title: row[3] as String,
        message: row[4] as String,
        data: row[5] as Map<String, dynamic>?,
        isRead: row[6] as bool,
        createdAt: row[7] as DateTime,
        readAt: row[8] as DateTime?,
      );
      notifications.add(notification);
    }

    return notifications;
  }
}
