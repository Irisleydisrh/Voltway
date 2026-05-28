import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/notification_model.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/notification_repository.dart';
import '../datasources/postgres_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final PostgresDatasource _datasource;
  final AuthRepository _authRepository;

  NotificationRepositoryImpl({
    required PostgresDatasource datasource,
    required AuthRepository authRepository,
  })  : _datasource = datasource,
        _authRepository = authRepository;

  Future<String?> _resolveCurrentUserId() async {
    final currentUser = await _authRepository.getCurrentUser();
    return currentUser?.id;
  }

  NotificationType _mapType(String? type) {
    switch (type) {
      case 'charging_complete':
        return NotificationType.chargingComplete;
      case 'charging_started':
        return NotificationType.chargingStarted;
      case 'charging_error':
      case 'error':
        return NotificationType.chargingError;
      case 'payment_success':
      case 'success':
        return NotificationType.paymentSuccess;
      case 'payment_failed':
        return NotificationType.paymentFailed;
      case 'station_status':
        return NotificationType.stationStatus;
      case 'reservation_reminder':
        return NotificationType.reservationReminder;
      default:
        return NotificationType.system;
    }
  }

  String _mapTypeToDb(NotificationType type) {
    switch (type) {
      case NotificationType.chargingComplete:
        return 'charging_complete';
      case NotificationType.chargingStarted:
        return 'charging_started';
      case NotificationType.chargingError:
        return 'charging_error';
      case NotificationType.paymentSuccess:
        return 'payment_success';
      case NotificationType.paymentFailed:
        return 'payment_failed';
      case NotificationType.stationStatus:
        return 'station_status';
      case NotificationType.reservationReminder:
        return 'reservation_reminder';
      case NotificationType.system:
        return 'info';
    }
  }

  NotificationPriority _mapPriority(String? type) {
    switch (type) {
      case 'error':
      case 'charging_error':
      case 'payment_failed':
        return NotificationPriority.high;
      case 'warning':
      case 'reservation_reminder':
      case 'station_status':
        return NotificationPriority.medium;
      default:
        return NotificationPriority.low;
    }
  }

  NotificationModel _mapNotification(Map<String, dynamic> data) {
    final createdAtValue = data['created_at'];
    return NotificationModel(
      id: data['id'].toString(),
      userId: data['user_id'].toString(),
      title: data['title'] as String? ?? '',
      body: data['message'] as String? ?? '',
      type: _mapType(data['type'] as String?),
      priority: _mapPriority(data['type'] as String?),
      createdAt: createdAtValue is DateTime
          ? createdAtValue
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ??
              DateTime.now(),
      isRead: (data['is_read'] as bool?) ?? false,
      data: data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : null,
      actionUrl: null,
    );
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final userId = await _resolveCurrentUserId();
    if (userId == null) return [];

    final results = await _datasource.query(
      '''
      SELECT id, user_id, title, message, type, is_read, data, created_at
      FROM notifications
      WHERE user_id = @user_id
      ORDER BY created_at DESC
      ''',
      substitutionValues: {'user_id': userId},
    );

    return results.map((row) => _mapNotification(row.toColumnMap())).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _datasource.query(
      '''
      UPDATE notifications
      SET is_read = TRUE, read_at = CURRENT_TIMESTAMP
      WHERE id = @id
      ''',
      substitutionValues: {'id': notificationId},
    );
  }

  @override
  Future<void> markAllAsRead() async {
    final userId = await _resolveCurrentUserId();
    if (userId == null) return;

    await _datasource.query(
      '''
      UPDATE notifications
      SET is_read = TRUE, read_at = CURRENT_TIMESTAMP
      WHERE user_id = @user_id AND is_read = FALSE
      ''',
      substitutionValues: {'user_id': userId},
    );
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _datasource.query(
      'DELETE FROM notifications WHERE id = @id',
      substitutionValues: {'id': notificationId},
    );
  }

  @override
  Future<void> sendNotification(NotificationModel notification) async {
    await _datasource.query(
      '''
      INSERT INTO notifications (user_id, title, message, type, is_read, data)
      VALUES (@user_id, @title, @message, @type, @is_read, @data)
      ''',
      substitutionValues: {
        'user_id': notification.userId,
        'title': notification.title,
        'message': notification.body,
        'type': _mapTypeToDb(notification.type),
        'is_read': notification.isRead,
        'data': notification.data,
      },
    );
  }

  @override
  Future<Either<String, void>> updateFCMToken(String token) async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        return const Left('No authenticated user found');
      }
      final _ = token;
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateNotificationPreferences(
    String userId,
    Map<String, bool> preferences,
  ) async {
    try {
      final _ = userId;
      final __ = preferences;
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Map<String, bool>>> getNotificationPreferences(
      String userId) async {
    try {
      final _ = userId;
      return const Right({});
    } catch (e) {
      return Left(e.toString());
    }
  }

  Future<Either<String, void>> _updatePreference(
      String userId, String key, bool value) async {
    try {
      final _ = userId;
      final __ = key;
      final ___ = value;
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> enablePushNotifications(String userId) =>
      _updatePreference(userId, 'push', true);

  @override
  Future<Either<String, void>> disablePushNotifications(String userId) =>
      _updatePreference(userId, 'push', false);

  @override
  Future<Either<String, void>> enableEmailNotifications(String userId) =>
      _updatePreference(userId, 'email', true);

  @override
  Future<Either<String, void>> disableEmailNotifications(String userId) =>
      _updatePreference(userId, 'email', false);

  @override
  Future<Either<String, void>> enableSMSNotifications(String userId) =>
      _updatePreference(userId, 'sms', true);

  @override
  Future<Either<String, void>> disableSMSNotifications(String userId) =>
      _updatePreference(userId, 'sms', false);
}
