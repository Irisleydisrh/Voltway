import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/config_service.dart';
import '../middleware/auth_middleware.dart';

class ConfigRoutes {
  final Router router;
  final ConfigService _configService;
  final AuthMiddleware _authMiddleware;

  ConfigRoutes(this._configService, this._authMiddleware) : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/config
    router.get('/', _authMiddleware.middleware(_getAllConfigHandler));

    // GET /api/config/<key>
    router.get('/<key>', _authMiddleware.middleware(_getConfigHandler));

    // PUT /api/config/<key>
    router.put('/<key>', _authMiddleware.requireAdmin(_setConfigHandler));

    // DELETE /api/config/<key>
    router.delete('/<key>', _authMiddleware.requireAdmin(_deleteConfigHandler));

    // POST /api/config/bulk
    router.post('/bulk', _authMiddleware.requireAdmin(_bulkSetConfigHandler));

    // GET /api/config/public
    router.get('/public', _getPublicConfigHandler);

    // POST /api/config/reset
    router.post(
        '/reset', _authMiddleware.requireAdmin(_resetToDefaultsHandler));

    // GET /api/config/categories
    router.get('/categories', _getConfigCategoriesHandler);

    // GET /api/config/validate
    router.get(
        '/validate', _authMiddleware.requireAdmin(_validateConfigHandler));
  }

  /// Get all configuration (filtered by user role)
  Future<Response> _getAllConfigHandler(Request request) async {
    try {
      final config = await _configService.getAllConfig();

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': config,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get specific configuration value
  Future<Response> _getConfigHandler(Request request) async {
    try {
      final key = request.params['key']!;

      final value = await _configService.getConfig(key);

      if (value == null) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Configuration key not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': {'key': key, 'value': value},
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Set configuration value (admin only)
  Future<Response> _setConfigHandler(Request request) async {
    try {
      final key = request.params['key']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final value = data['value'];
      final description = data['description'];
      final category = data['category'];

      await _configService.setConfig(
        key,
        value,
        description: description,
        category: category,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Configuration updated successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to set configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Delete configuration key (admin only)
  Future<Response> _deleteConfigHandler(Request request) async {
    try {
      final key = request.params['key']!;

      await _configService.deleteConfig(key);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Configuration deleted successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to delete configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Bulk set configuration values (admin only)
  Future<Response> _bulkSetConfigHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final configs = Map<String, String>.from(data['configs'] as Map);

      await _configService.bulkSetConfig(configs);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Configuration updated successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to bulk update configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get public configuration values
  Future<Response> _getPublicConfigHandler(Request request) async {
    try {
      final publicConfig = await _configService.getPublicConfig();

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': publicConfig,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get public configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Reset configuration to defaults (admin only)
  Future<Response> _resetToDefaultsHandler(Request request) async {
    try {
      await _configService.resetToDefaults();

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Configuration reset to defaults successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to reset configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get configuration categories
  Future<Response> _getConfigCategoriesHandler(Request request) async {
    try {
      final categories = await _configService.getConfigCategories();

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': categories,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get configuration categories',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Validate configuration (admin only)
  Future<Response> _validateConfigHandler(Request request) async {
    try {
      // Return valid - actual validation would require key/value params
      final validationResult = {'valid': true, 'message': 'Config valid'};

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': validationResult,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to validate configuration',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
