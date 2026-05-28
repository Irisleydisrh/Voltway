import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/payment_service.dart';
import '../middleware/auth_middleware.dart';

class PaymentRoutes {
  final Router router;
  final PaymentService _paymentService;
  final AuthMiddleware _authMiddleware;

  PaymentRoutes(this._paymentService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/payments/methods
    router.get(
        '/methods', _authMiddleware.middleware(_getPaymentMethodsHandler));

    // POST /api/payments/methods
    router.post(
        '/methods', _authMiddleware.middleware(_addPaymentMethodHandler));

    // DELETE /api/payments/methods/<id>
    router.delete('/methods/<id>',
        _authMiddleware.middleware(_removePaymentMethodHandler));

    // POST /api/payments/methods/<id>/default
    router.post('/methods/<id>/default',
        _authMiddleware.middleware(_setDefaultPaymentMethodHandler));

    // POST /api/payments/charge
    router.post('/charge', _authMiddleware.middleware(_chargePaymentHandler));

    // POST /api/payments/refund
    router.post('/refund', _authMiddleware.requireAdmin(_refundPaymentHandler));

    // GET /api/payments/<id>
    router.get('/<id>', _authMiddleware.middleware(_getPaymentByIdHandler));

    // GET /api/payments
    router.get('/', _authMiddleware.middleware(_getUserPaymentsHandler));

    // POST /api/payments/webhook/stripe
    router.post('/webhook/stripe', _stripeWebhookHandler);

    // POST /api/payments/webhook/paypal
    router.post('/webhook/paypal', _paypalWebhookHandler);

    // POST /api/payments/webhook/local
    router.post('/webhook/local', _localPaymentWebhookHandler);

    // GET /api/payments/stats
    router.get('/stats', _authMiddleware.requireAdmin(_getPaymentStatsHandler));
  }

  /// Get user's payment methods
  Future<Response> _getPaymentMethodsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;

      final methods = await _paymentService.getPaymentMethods(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': methods.map((m) => m.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get payment methods',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Add payment method
  Future<Response> _addPaymentMethodHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final providerStr = data['provider'] as String? ?? 'stripe';
      final method = await _paymentService.addPaymentMethod(
        userId: userId,
        provider: providerStr,
        externalId: data['token'] as String?,
        lastFour: data['lastFour'] as String?,
        brand: data['brand'] as String?,
        expiryMonth: data['expiryMonth'] as int?,
        expiryYear: data['expiryYear'] as int?,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Payment method added successfully',
          'data': method.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to add payment method',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Remove payment method
  Future<Response> _removePaymentMethodHandler(Request request) async {
    try {
      final methodId = request.params['id']!;
      final userId = request.context['userId'] as String;

      await _paymentService.removePaymentMethod(methodId, userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Payment method removed successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to remove payment method',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Set default payment method
  Future<Response> _setDefaultPaymentMethodHandler(Request request) async {
    try {
      final methodId = request.params['id']!;
      final userId = request.context['userId'] as String;

      await _paymentService.setDefaultPaymentMethod(methodId, userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Default payment method updated successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to set default payment method',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Charge payment
  Future<Response> _chargePaymentHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final payment = await _paymentService.chargePayment(
        userId: userId,
        amount: (data['amount'] as num).toDouble(),
        currency: data['currency'] as String? ?? 'CUP',
        description: data['description'] as String?,
        paymentMethodId: data['paymentMethodId'] as String,
        sessionId: data['sessionId'] as String?,
        reservationId: data['reservationId'] as String?,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Payment charged successfully',
          'data': payment,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Payment failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Refund payment
  Future<Response> _refundPaymentHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final refund = await _paymentService.refundPayment(
        paymentId: data['paymentId'] as String,
        amount: (data['amount'] as num?)?.toDouble(),
        reason: data['reason'] as String?,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Refund processed successfully',
          'data': refund,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Refund failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get payment by ID
  Future<Response> _getPaymentByIdHandler(Request request) async {
    try {
      final paymentId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final payment = await _paymentService.getPaymentById(paymentId);

      if (payment == null || payment.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Payment not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': payment.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get payment',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get user's payments
  Future<Response> _getUserPaymentsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final payments = await _paymentService.getUserPayments(
        userId,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': payments.map((p) => p.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': payments.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get payments',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Stripe webhook handler
  Future<Response> _stripeWebhookHandler(Request request) async {
    try {
      final body = await request.readAsString();
      final signature = request.headers['stripe-signature'];

      // Parse body as JSON map
      final payload = jsonDecode(body) as Map<String, dynamic>;
      payload['signature'] = signature;

      await _paymentService.handleStripeWebhook(payload);

      return Response.ok(
        jsonEncode({'success': true}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Webhook processing failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// PayPal webhook handler
  Future<Response> _paypalWebhookHandler(Request request) async {
    try {
      final body = await request.readAsString();

      // Parse body as JSON map
      final payload = jsonDecode(body) as Map<String, dynamic>;

      await _paymentService.handlePayPalWebhook(payload);

      return Response.ok(
        jsonEncode({'success': true}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Webhook processing failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Local payment webhook handler
  Future<Response> _localPaymentWebhookHandler(Request request) async {
    try {
      final body = await request.readAsString();

      // Parse body as JSON map
      final payload = jsonDecode(body) as Map<String, dynamic>;

      await _paymentService.handleLocalPaymentWebhook(payload);

      return Response.ok(
        jsonEncode({'success': true}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Webhook processing failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get payment statistics (admin only)
  Future<Response> _getPaymentStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _paymentService.getPaymentStats(
        startDate: startDate,
        endDate: endDate,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stats,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get payment statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}
