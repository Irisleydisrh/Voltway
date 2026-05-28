import 'dart:io';
import 'package:shelf/shelf.dart';

class LoggingMiddleware {
  Middleware get middleware => (Handler innerHandler) {
        return (Request request) async {
          final startTime = DateTime.now();
          final method = request.method;
          final path = request.requestedUri.path;
          final query = request.requestedUri.query;
          final fullPath = query.isNotEmpty ? '$path?$query' : path;
          final clientIp = _getClientIp(request);
          final userAgent = request.headers['user-agent'] ?? 'Unknown';

          // Log incoming request
          _logRequest(method, fullPath, clientIp, userAgent);

          try {
            // Process request
            final response = await innerHandler(request);
            final duration = DateTime.now().difference(startTime);

            // Log response
            _logResponse(
              method,
              fullPath,
              response.statusCode,
              duration,
              clientIp,
            );

            return response;
          } catch (e, stackTrace) {
            final duration = DateTime.now().difference(startTime);

            // Log error
            _logError(method, fullPath, e, stackTrace, duration, clientIp);

            // Re-throw to let error handler deal with it
            rethrow;
          }
        };
      };

  /// Get client IP address
  String _getClientIp(Request request) {
    final forwardedFor = request.headers['x-forwarded-for'];
    if (forwardedFor != null && forwardedFor.isNotEmpty) {
      return forwardedFor.split(',').first.trim();
    }

    final realIp = request.headers['x-real-ip'];
    if (realIp != null) {
      return realIp;
    }

    final connectionInfo = request.context['shelf.io.connection_info'] as HttpConnectionInfo?;
    return connectionInfo?.remoteAddress.address ?? 'unknown';
  }

  /// Log incoming request
  void _logRequest(
      String method, String path, String clientIp, String userAgent) {
    final timestamp = DateTime.now().toIso8601String();
    print(
        '[$timestamp] $method $path - IP: $clientIp - User-Agent: $userAgent');
  }

  /// Log response
  void _logResponse(String method, String path, int statusCode,
      Duration duration, String clientIp) {
    final timestamp = DateTime.now().toIso8601String();
    final durationMs = duration.inMilliseconds;
    final statusEmoji = _getStatusEmoji(statusCode);

    print(
        '[$timestamp] $statusEmoji $method $path - $statusCode - ${durationMs}ms - IP: $clientIp');
  }

  /// Log error
  void _logError(String method, String path, Object error,
      StackTrace stackTrace, Duration duration, String clientIp) {
    final timestamp = DateTime.now().toIso8601String();
    final durationMs = duration.inMilliseconds;

    print(
        '[$timestamp] ❌ $method $path - ERROR - ${durationMs}ms - IP: $clientIp');
    print('Error: $error');
    print('Stack trace: $stackTrace');
  }

  /// Get emoji for HTTP status code
  String _getStatusEmoji(int statusCode) {
    if (statusCode >= 200 && statusCode < 300) {
      return '✅';
    } else if (statusCode >= 300 && statusCode < 400) {
      return '➡️';
    } else if (statusCode >= 400 && statusCode < 500) {
      return '⚠️';
    } else if (statusCode >= 500) {
      return '❌';
    } else {
      return '❓';
    }
  }

  /// Detailed logging middleware for debugging
  Middleware get detailedLogging => (Handler innerHandler) {
        return (Request request) async {
          final startTime = DateTime.now();

          // Log request details
          print('\n${'=' * 80}');
          print('REQUEST DETAILS');
          print('=' * 80);
          print('Method: ${request.method}');
          print('URL: ${request.requestedUri}');
          print('Headers:');
          request.headers.forEach((key, value) {
            print('  $key: $value');
          });
          print('Context keys: ${request.context.keys.toList()}');

          // Log request body for POST/PUT/PATCH
          if (['POST', 'PUT', 'PATCH'].contains(request.method)) {
            try {
              final body = await request.readAsString();
              if (body.isNotEmpty) {
                print(
                    'Body: ${body.length > 500 ? '${body.substring(0, 500)}...' : body}');
              }
            } catch (e) {
              print('Could not read body: $e');
            }
          }

          try {
            final response = await innerHandler(request);
            final duration = DateTime.now().difference(startTime);

            // Log response details
            print('\nRESPONSE DETAILS');
            print('-' * 40);
            print('Status: ${response.statusCode}');
            print('Duration: ${duration.inMilliseconds}ms');
            print('Headers:');
            response.headers.forEach((key, value) {
              print('  $key: $value');
            });

            // Log response body for debugging (be careful with large responses)
            if (response.contentLength != null &&
                response.contentLength! < 1000) {
              try {
                final body = await response.readAsString();
                if (body.isNotEmpty) {
                  print('Body: $body');
                }
              } catch (e) {
                print('Could not read response body: $e');
              }
            }

            print('=' * 80 + '\n');
            return response;
          } catch (e, stackTrace) {
            final duration = DateTime.now().difference(startTime);
            print('\nERROR DETAILS');
            print('-' * 40);
            print('Duration: ${duration.inMilliseconds}ms');
            print('Error: $e');
            print('Stack trace: $stackTrace');
            print('=' * 80 + '\n');
            rethrow;
          }
        };
      };

  /// Performance logging middleware
  Middleware get performanceLogging => (Handler innerHandler) {
        return (Request request) async {
          final startTime = DateTime.now();
          final method = request.method;
          final path = request.requestedUri.path;

          try {
            final response = await innerHandler(request);
            final duration = DateTime.now().difference(startTime);

            // Log slow requests (>500ms)
            if (duration.inMilliseconds > 500) {
              final timestamp = DateTime.now().toIso8601String();
              print(
                  '[$timestamp] 🐌 SLOW REQUEST: $method $path - ${duration.inMilliseconds}ms');
            }

            return response;
          } catch (e) {
            final duration = DateTime.now().difference(startTime);
            final timestamp = DateTime.now().toIso8601String();
            print(
                '[$timestamp] 💥 FAILED REQUEST: $method $path - ${duration.inMilliseconds}ms - Error: $e');
            rethrow;
          }
        };
      };
}
