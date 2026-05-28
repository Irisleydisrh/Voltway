import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/auth_service.dart';
import '../middleware/auth_middleware.dart';

class AuthRoutes {
  final Router router;
  final AuthService _authService;
  final AuthMiddleware _authMiddleware;

  AuthRoutes(this._authService, this._authMiddleware) : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // POST /api/auth/register
    router.post('/register', _registerHandler);

    // POST /api/auth/login
    router.post('/login', _loginHandler);

    // POST /api/auth/refresh
    router.post('/refresh', _refreshTokenHandler);

    // POST /api/auth/logout
    router.post('/logout', _authMiddleware.middleware(_logoutHandler));

    // POST /api/auth/forgot-password
    router.post('/forgot-password', _forgotPasswordHandler);

    // POST /api/auth/reset-password
    router.post('/reset-password', _resetPasswordHandler);

    // GET /api/auth/me
    router.get('/me', _authMiddleware.middleware(_getCurrentUserHandler));

    // PUT /api/auth/me
    router.put('/me', _authMiddleware.middleware(_updateProfileHandler));

    // PUT /api/auth/change-password
    router.put(
        '/change-password', _authMiddleware.middleware(_changePasswordHandler));

    // POST /api/auth/verify-email
    router.post('/verify-email', _verifyEmailHandler);

    // POST /api/auth/resend-verification
    router.post('/resend-verification',
        _authMiddleware.middleware(_resendVerificationHandler));
  }

  /// Register new user
  Future<Response> _registerHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final user = await _authService.register(
        email: data['email'],
        password: data['password'],
        firstName: data['firstName'],
        lastName: data['lastName'],
        phone: data['phone'],
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'User registered successfully',
          'user': user.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Registration failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Login user
  Future<Response> _loginHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final authResult = await _authService.login(
        email: data['email'],
        password: data['password'],
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Login successful',
          'data': authResult,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        401,
        body: jsonEncode({
          'success': false,
          'error': 'Login failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Refresh access token
  Future<Response> _refreshTokenHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final refreshToken = data['refreshToken'];

      final newTokens = await _authService.refreshToken(refreshToken);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Token refreshed successfully',
          'data': newTokens,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        401,
        body: jsonEncode({
          'success': false,
          'error': 'Token refresh failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Logout user
  Future<Response> _logoutHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final refreshToken = data['refreshToken'];

      await _authService.logout(userId, refreshToken);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Logout successful',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Logout failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Forgot password
  Future<Response> _forgotPasswordHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final email = data['email'];

      await _authService.forgotPassword(email);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Password reset email sent',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to send password reset email',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Reset password
  Future<Response> _resetPasswordHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final token = data['token'];
      final newPassword = data['newPassword'];

      await _authService.resetPassword(token, newPassword);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Password reset successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Password reset failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get current user profile
  Future<Response> _getCurrentUserHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final user = await _authService.getUserById(userId);

      if (user == null) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'User not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': user.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get user profile',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update user profile
  Future<Response> _updateProfileHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final updatedUser = await _authService.updateProfile(
        userId: userId,
        firstName: data['firstName'],
        lastName: data['lastName'],
        phone: data['phone'],
        avatar: data['avatar'],
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Profile updated successfully',
          'data': updatedUser.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Profile update failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Change password
  Future<Response> _changePasswordHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      await _authService.changePassword(
        userId: userId,
        currentPassword: data['currentPassword'],
        newPassword: data['newPassword'],
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Password changed successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Password change failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Verify email
  Future<Response> _verifyEmailHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final token = data['token'];

      await _authService.verifyEmail(token);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Email verified successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Email verification failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Resend verification email
  Future<Response> _resendVerificationHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      await _authService.resendVerificationEmail(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Verification email sent',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to send verification email',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
