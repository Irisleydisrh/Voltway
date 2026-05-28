import 'dart:collection';
import 'dart:io';
import 'package:shelf/shelf.dart';

class RateLimitMiddleware {
  final Map<String, Queue<DateTime>> _requestHistory = {};
  final int _maxRequests;
  final Duration _window;

  RateLimitMiddleware({
    int maxRequests = 100,
    Duration window = const Duration(minutes: 15),
  })  : _maxRequests = maxRequests,
        _window = window;

  Middleware get middleware => (Handler innerHandler) {
        return (Request request) async {
          final clientId = _getClientIdentifier(request);

          // Clean old requests
          _cleanOldRequests(clientId);

          // Check if rate limit exceeded
          if (_isRateLimitExceeded(clientId)) {
            return Response(
              429,
              body: {
                'error': 'Too Many Requests',
                'message': 'Rate limit exceeded. Please try again later.',
                'retry_after': _window.inSeconds,
                'timestamp': DateTime.now().toIso8601String(),
              },
              headers: {
                'content-type': 'application/json',
                'retry-after': _window.inSeconds.toString(),
              },
            );
          }

          // Record request
          _recordRequest(clientId);

          // Add rate limit headers to response
          final response = await innerHandler(request);
          return _addRateLimitHeaders(response, clientId);
        };
      };

  /// Get client identifier (IP address or user ID)
  String _getClientIdentifier(Request request) {
    // Try to get user ID from context (authenticated requests)
    final userId = request.context['userId'] as String?;
    if (userId != null) {
      return 'user:$userId';
    }

    // Fall back to IP address
    final forwardedFor = request.headers['x-forwarded-for'];
    if (forwardedFor != null && forwardedFor.isNotEmpty) {
      return 'ip:${forwardedFor.split(',').first.trim()}';
    }

    final remoteAddress = request.headers['x-real-ip'];
    if (remoteAddress != null) {
      return 'ip:$remoteAddress';
    }

    // Last resort: use connection info
    final connectionInfo = request.context['shelf.io.connection_info'] as HttpConnectionInfo?;
    return 'ip:${connectionInfo?.remoteAddress.address ?? 'unknown'}';
  }

  /// Clean old requests outside the time window
  void _cleanOldRequests(String clientId) {
    final history = _requestHistory[clientId];
    if (history == null) return;

    final cutoff = DateTime.now().subtract(_window);
    while (history.isNotEmpty && history.first.isBefore(cutoff)) {
      history.removeFirst();
    }

    // Remove empty queues
    if (history.isEmpty) {
      _requestHistory.remove(clientId);
    }
  }

  /// Check if rate limit is exceeded
  bool _isRateLimitExceeded(String clientId) {
    final history = _requestHistory[clientId];
    return history != null && history.length >= _maxRequests;
  }

  /// Record a request
  void _recordRequest(String clientId) {
    _requestHistory.putIfAbsent(clientId, () => Queue<DateTime>());
    _requestHistory[clientId]!.add(DateTime.now());
  }

  /// Add rate limit headers to response
  Response _addRateLimitHeaders(Response response, String clientId) {
    final history = _requestHistory[clientId];
    final remaining = _maxRequests - (history?.length ?? 0);
    final resetTime = history != null && history.isNotEmpty
        ? history.first.add(_window)
        : DateTime.now().add(_window);

    return response.change(headers: {
      ...response.headers,
      'x-ratelimit-limit': _maxRequests.toString(),
      'x-ratelimit-remaining': remaining.toString(),
      'x-ratelimit-reset': resetTime.millisecondsSinceEpoch.toString(),
    });
  }

  /// Get current rate limit status for a client
  Map<String, dynamic> getRateLimitStatus(String clientId) {
    _cleanOldRequests(clientId);
    final history = _requestHistory[clientId];
    final requestCount = history?.length ?? 0;
    final remaining = _maxRequests - requestCount;

    return {
      'client_id': clientId,
      'request_count': requestCount,
      'remaining': remaining,
      'limit': _maxRequests,
      'window_seconds': _window.inSeconds,
      'is_exceeded': requestCount >= _maxRequests,
    };
  }

  /// Clear all rate limit data (useful for testing)
  void clear() {
    _requestHistory.clear();
  }

  /// Get all current rate limit statuses
  Map<String, Map<String, dynamic>> getAllStatuses() {
    final result = <String, Map<String, dynamic>>{};

    for (final clientId in _requestHistory.keys.toList()) {
      _cleanOldRequests(clientId);
      if (_requestHistory.containsKey(clientId)) {
        result[clientId] = getRateLimitStatus(clientId);
      }
    }

    return result;
  }
}
