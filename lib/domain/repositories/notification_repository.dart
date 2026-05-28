import 'package:voltway/domain/entities/notification_model.dart';
import 'package:dartz/dartz.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String notificationId);
  Future<void> sendNotification(NotificationModel notification);
  Future<Either<String, void>> updateFCMToken(String token);
  Future<Either<String, void>> updateNotificationPreferences(
      String userId, Map<String, bool> preferences);
  Future<Either<String, Map<String, bool>>> getNotificationPreferences(
      String userId);
  Future<Either<String, void>> enablePushNotifications(String userId);
  Future<Either<String, void>> disablePushNotifications(String userId);
  Future<Either<String, void>> enableEmailNotifications(String userId);
  Future<Either<String, void>> disableEmailNotifications(String userId);
  Future<Either<String, void>> enableSMSNotifications(String userId);
  Future<Either<String, void>> disableSMSNotifications(String userId);
}
