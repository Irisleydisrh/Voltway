import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/notification_service.dart';
import '../middleware/auth_middleware.dart';

class NotificationRoutes {
  final Router router;
  final NotificationService _notificationService;
  final AuthMiddleware _authMiddleware;

  NotificationRoutes(this._notificationService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/notifications
    router.get('/', _authMiddleware.middleware(_getUserNotificationsHandler));

    // GET /api/notifications/<id>
    router.get(
        '/<id>', _authMiddleware.middleware(_getNotificationByIdHandler));

    // PUT /api/notifications/<id>/read
    router.put('/<id>/read', _authMiddleware.middleware(_markAsReadHandler));

    // PUT /api/notifications/read-all
    router.put('/read-all', _authMiddleware.middleware(_markAllAsReadHandler));

    // DELETE /api/notifications/<id>
    router.delete(
        '/<id>', _authMiddleware.middleware(_deleteNotificationHandler));

    // GET /api/notifications/unread-count
    router.get(
        '/unread-count', _authMiddleware.middleware(_getUnreadCountHandler));

    // POST /api/notifications/send
    router.post(
        '/send', _authMiddleware.requireAdmin(_sendNotificationHandler));

    // GET /api/notifications/types
    router.get('/types', _getNotificationTypesHandler);

    // PUT /api/notifications/preferences
    router.put(
        '/preferences', _authMiddleware.middleware(_updatePreferencesHandler));

    // GET /api/notifications/preferences
    router.get(
        '/preferences', _authMiddleware.middleware(_getPreferencesHandler));

    // POST /api/notifications/test
    router.post(
        '/test', _authMiddleware.requireAdmin(_testNotificationHandler));
  }

  /// Get user's notifications
  Future<Response> _getUserNotificationsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final unread = queryParams['unread'] != null
          ? queryParams['unread'] == 'true'
          : null;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final notifications = await _notificationService.getUserNotifications(
        userId,
        onlyUnread: unread,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': notifications.map((n) => n.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': notifications.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get notifications',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get notification by ID
  Future<Response> _getNotificationByIdHandler(Request request) async {
    try {
      final notificationId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final notification =
          await _notificationService.getNotificationById(notificationId);

      if (notification == null || notification.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Notification not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': notification.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get notification',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Mark notification as read
  Future<Response> _markAsReadHandler(Request request) async {
    try {
      final notificationId = request.params['id']!;
      // userId checked by auth middleware

      await _notificationService.markAsRead(notificationId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Notification marked as read',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to mark notification as read',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Mark all notifications as read
  Future<Response> _markAllAsReadHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      await _notificationService.markAllAsRead(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'All notifications marked as read',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to mark notifications as read',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Delete notification
  Future<Response> _deleteNotificationHandler(Request request) async {
    try {
      final notificationId = request.params['id']!;

      await _notificationService.deleteNotification(notificationId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Notification deleted successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to delete notification',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get unread notification count
  Future<Response> _getUnreadCountHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final count = await _notificationService.getUnreadCount(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': {
            'unread_count': count,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get unread count',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Send notification (admin only)
  Future<Response> _sendNotificationHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      // Use the correct sendNotification with named params
      await _notificationService.sendNotification(
        userId: data['userId'] as String? ?? '',
        title: data['title'] as String? ?? '',
        message: data['message'] as String? ?? '',
        type: data['type'] as String? ?? 'info',
        data: data['data'] != null
            ? Map<String, dynamic>.from(data['data'])
            : null,
        channels: data['channels'] != null
            ? List<String>.from(data['channels'])
            : null,
        priority: data['priority'] as String?,
        scheduledFor: data['scheduledFor'] != null
            ? DateTime.parse(data['scheduledFor'] as String)
            : null,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Notification sent successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to send notification',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get available notification types
  Future<Response> _getNotificationTypesHandler(Request request) async {
    try {
      final types = await _notificationService.getNotificationTypes();

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': types,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get notification types',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update notification preferences
  Future<Response> _updatePreferencesHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final preferences = <String, bool>{
        'email': data['emailEnabled'] as bool? ?? true,
        'push': data['pushEnabled'] as bool? ?? true,
        'sms': data['smsEnabled'] as bool? ?? true,
      };

      await _notificationService.updateNotificationPreferences(
        userId,
        preferences,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Notification preferences updated successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update notification preferences',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get notification preferences
  Future<Response> _getPreferencesHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final preferences =
          await _notificationService.getNotificationPreferences(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': preferences,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get notification preferences',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Test notification sending (admin only)
  Future<Response> _testNotificationHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final userId = data['userId'] as String;

      await _notificationService.testNotification(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Test notification sent',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Test notification failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
