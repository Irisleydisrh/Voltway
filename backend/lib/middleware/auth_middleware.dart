import 'package:shelf/shelf.dart';
import 'dart:convert';
import '../services/auth_service.dart';

class AuthMiddleware {
  final AuthService _authService;

  AuthMiddleware(this._authService);

  /// Middleware function for authentication
  Middleware get middleware => (Handler innerHandler) {
        return (Request request) async {
          // Skip authentication for certain routes
          if (_isPublicRoute(request)) {
            return innerHandler(request);
          }

          // Check for authorization header
          final authHeader = request.headers['authorization'];
          if (authHeader == null || !authHeader.startsWith('Bearer ')) {
            return _unauthorizedResponse('Missing or invalid authorization header');
          }

          // Extract token
          final token = authHeader.substring(7); // Remove 'Bearer ' prefix

          try {
            // Verify token
            final userId = await _authService.verifyToken(token);
            if (userId == null) {
              return _unauthorizedResponse('Invalid or expired token');
            }

            // Get user details
            final user = await _authService.getUserById(userId);
            if (user == null) {
              return _unauthorizedResponse('User not found');
            }

            // Add user to request context
            final updatedRequest = request.change(context: {
              ...request.context,
              'user': user,
              'userId': userId,
            });

            return innerHandler(updatedRequest);
          } catch (e) {
            return _unauthorizedResponse('Authentication failed: ${e.toString()}');
          }
        };
      };

  /// Check if route is public (doesn't require authentication)
  bool _isPublicRoute(Request request) {
    final path = request.url.path;
    final method = request.method;

    // Public routes that don't require authentication
    final publicRoutes = [
      // Health check
      'health',

      // Authentication routes
      'auth/login',
      'auth/register',
      'auth/refresh',
      'auth/forgot-password',
      'auth/reset-password',

      // WebSocket endpoint
      'ws',
    ];

    // Check exact matches in publicRoutes
    if (publicRoutes.contains(path)) {
      return true;
    }

    // Special case for GET stations routes (read-only)
    if (method == 'GET') {
      if (path == 'stations' ||
          path == 'stations/search' ||
          path == 'stations/nearby') {
        return true;
      }
    }

    // Check exact matches
    if (publicRoutes.contains(path)) {
      return true;
    }

    // Check pattern matches
    for (final route in publicRoutes) {
      if (route.endsWith('*') && path.startsWith(route.substring(0, route.length - 1))) {
        return true;
      }
    }

    return false;
  }

  /// Create unauthorized response
  Response _unauthorizedResponse(String message) {
    return Response(
      401,
      body: jsonEncode({
        'error': 'Unauthorized',
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
      }),
      headers: {'content-type': 'application/json'},
    );
  }

  /// Optional authentication middleware (doesn't fail if no token)
  Middleware get optionalAuth => (Handler innerHandler) {
        return (Request request) async {
          final authHeader = request.headers['authorization'];

          if (authHeader != null && authHeader.startsWith('Bearer ')) {
            final token = authHeader.substring(7);

            try {
              final userId = await _authService.verifyToken(token);
              if (userId != null) {
                final user = await _authService.getUserById(userId);
                if (user != null) {
                  final updatedRequest = request.change(context: {
                    ...request.context,
                    'user': user,
                    'userId': userId,
                  });
                  return innerHandler(updatedRequest);
                }
              }
            } catch (e) {
              // Ignore auth errors for optional auth
            }
          }

          return innerHandler(request);
        };
      };

  /// Admin-only middleware
  Middleware get requireAdmin => (Handler innerHandler) {
        return (Request request) async {
          final user = request.context['user'];
          if (user == null) {
            return _unauthorizedResponse('Authentication required');
          }

          // TODO: Check if user has admin role
          // For now, assume all authenticated users are admins
          // In production, implement proper role checking

          return innerHandler(request);
        };
      };

  /// Station owner middleware
  Middleware get requireStationOwner => (Handler innerHandler) {
        return (Request request) async {
          final user = request.context['user'];
          if (user == null) {
            return _unauthorizedResponse('Authentication required');
          }

          // TODO: Check if user owns the station
          // This would require extracting station ID from URL parameters

          return innerHandler(request);
        };
      };
}
