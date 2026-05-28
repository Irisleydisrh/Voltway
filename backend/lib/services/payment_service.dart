import '../core/database/database_connection.dart';
import '../models/payment.dart';

class PaymentService {
  final DatabaseConnection _db;

  PaymentService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Get all payment methods for a user
  Future<List<PaymentMethod>> getPaymentMethods(String userId) async {
    final result = await _db.query('''
      SELECT id, user_id, provider, external_id, last4, brand, 
             expiry_month, expiry_year, is_default, is_active, created_at, updated_at
      FROM payment_methods
      WHERE user_id = @user_id AND is_active = true
      ORDER BY is_default DESC, created_at DESC
    ''', substitutionValues: {'user_id': userId});

    return result
        .map((row) => PaymentMethod(
              id: row[0].toString(),
              userId: row[1].toString(),
              provider: row[2].toString(),
              externalId: row[3]?.toString(),
              last4: row[4]?.toString(),
              brand: row[5]?.toString(),
              expiryMonth: row[6] as int?,
              expiryYear: row[7] as int?,
              isDefault: row[8] as bool? ?? false,
              isActive: row[9] as bool? ?? true,
              createdAt: row[10] as DateTime? ?? DateTime.now(),
              updatedAt: row[11] as DateTime? ?? DateTime.now(),
            ))
        .toList();
  }

  /// Add a new payment method
  Future<PaymentMethod> addPaymentMethod({
    required String userId,
    required String provider,
    String? externalId,
    String? lastFour,
    String? brand,
    int? expiryMonth,
    int? expiryYear,
    bool isDefault = false,
    Map<String, dynamic>? metadata,
  }) async {
    // Si es default, quitar default de otros métodos
    if (isDefault) {
      await _db.query('''
        UPDATE payment_methods SET is_default = false WHERE user_id = @user_id
      ''', substitutionValues: {'user_id': userId});
    }

    final methodId = 'pm_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO payment_methods (
        id, user_id, provider, external_id, last4, brand, 
        expiry_month, expiry_year, is_default, is_active, created_at, updated_at
      ) VALUES (
        @id, @user_id, @provider, @external_id, @last4, @brand,
        @expiry_month, @expiry_year, @is_default, true, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': methodId,
      'user_id': userId,
      'provider': provider,
      'external_id': externalId,
      'last4': lastFour,
      'brand': brand,
      'expiry_month': expiryMonth,
      'expiry_year': expiryYear,
      'is_default': isDefault,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    return PaymentMethod(
      id: methodId,
      userId: userId,
      provider: provider,
      externalId: externalId,
      last4: lastFour,
      brand: brand,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      isDefault: isDefault,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Charge a payment - Process a payment charge
  Future<Map<String, dynamic>> chargePayment({
    required String userId,
    required String paymentMethodId,
    required double amount,
    required String currency,
    String? sessionId,
    String? reservationId,
    String? description,
  }) async {
    try {
      // Usar el método processPayment existente
      final payment = await processPayment(
        userId: userId,
        paymentMethodId: paymentMethodId,
        amount: amount,
        currency: currency,
        sessionId: sessionId,
        reservationId: reservationId,
        description: description,
      );

      return {
        'success': true,
        'paymentId': payment.id,
        'status': payment.status,
        'amount': payment.amount,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Refund a payment
  Future<Map<String, dynamic>> refundPayment({
    required String paymentId,
    double? amount,
    String? reason,
  }) async {
    // Obtener el pago original
    final paymentResult = await _db.query(
      'SELECT * FROM payments WHERE id = @id',
      substitutionValues: {'id': paymentId},
    );

    if (paymentResult.isEmpty) {
      return {'success': false, 'error': 'Payment not found'};
    }

    final row = paymentResult.first;
    final originalAmount = row[4] as double;
    final refundAmount = amount ?? originalAmount;

    // Crear registro de reembolso
    final refundId = 'refund_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO payments (
        id, user_id, session_id, reservation_id, payment_method_id,
        amount, currency, status, payment_provider, external_payment_id,
        description, created_at, updated_at
      ) VALUES (
        @id, @user_id, @session_id, @reservation_id, @payment_method_id,
        @amount, @currency, @status, @payment_provider, @external_payment_id,
        @description, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': refundId,
      'user_id': row[1],
      'session_id': row[2],
      'reservation_id': row[3],
      'payment_method_id': row[4],
      'amount': -refundAmount, // Negativo para indicar reembolso
      'currency': row[5],
      'status': 'refunded',
      'payment_provider': row[7],
      'external_payment_id': 'refund_${row[8]}',
      'description': 'Refund for payment $paymentId. Reason: $reason',
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    return {
      'success': true,
      'refundId': refundId,
      'amount': refundAmount,
      'status': 'refunded',
    };
  }

  /// Get payment by ID
  Future<Payment?> getPaymentById(String paymentId) async {
    final result = await _db.query(
      'SELECT * FROM payments WHERE id = @id',
      substitutionValues: {'id': paymentId},
    );

    if (result.isEmpty) return null;

    final row = result.first;
    return Payment(
      id: row[0].toString(),
      userId: row[1].toString(),
      sessionId: row[2]?.toString(),
      reservationId: row[3]?.toString(),
      paymentMethodId: row[4]?.toString(),
      amount: row[5] as double,
      currency: row[6].toString(),
      status: row[7].toString(),
      paymentProvider: row[8]?.toString(),
      externalPaymentId: row[9]?.toString(),
      description: row[10]?.toString(),
      failureReason: row[11]?.toString(),
      processedAt: row[12] as DateTime? ?? DateTime.now(),
      createdAt: row[13] as DateTime? ?? DateTime.now(),
      updatedAt: row[14] as DateTime? ?? DateTime.now(),
    );
  }

  /// Update payment status
  Future<void> updatePaymentStatus(String paymentId, String status) async {
    await _db.query('''
      UPDATE payments SET status = @status, updated_at = @updated_at 
      WHERE id = @id
    ''', substitutionValues: {
      'id': paymentId,
      'status': status,
      'updated_at': DateTime.now(),
    });
  }

  /// Handle Stripe webhook
  Future<void> handleStripeWebhook(Map<String, dynamic> payload) async {
    final eventType = payload['type'] as String?;
    final data = payload['data']?['object'] as Map<String, dynamic>?;

    if (data == null) return;

    final paymentIntentId = data['id'] as String?;

    if (eventType == 'payment_intent.succeeded') {
      await _db.query('''
        UPDATE payments SET status = 'completed', processed_at = @processed_at
        WHERE external_payment_id = @external_id
      ''', substitutionValues: {
        'external_id': paymentIntentId,
        'processed_at': DateTime.now(),
      });
    } else if (eventType == 'payment_intent.payment_failed') {
      await _db.query('''
        UPDATE payments SET status = 'failed', failure_reason = @reason
        WHERE external_payment_id = @external_id
      ''', substitutionValues: {
        'external_id': paymentIntentId,
        'reason': data['last_payment_error']?['message'] ?? 'Payment failed',
      });
    }
  }

  /// Handle PayPal webhook
  Future<void> handlePayPalWebhook(Map<String, dynamic> payload) async {
    final eventType = payload['event_type'] as String?;
    final resource = payload['resource'] as Map<String, dynamic>?;

    if (resource == null) return;

    if (eventType == 'PAYMENT.CAPTURE.COMPLETED') {
      final id = resource['id'] as String?;
      await _db.query('''
        UPDATE payments SET status = 'completed', processed_at = @processed_at
        WHERE external_payment_id = @external_id
      ''', substitutionValues: {
        'external_id': id,
        'processed_at': DateTime.now(),
      });
    }
  }

  /// Handle local payment webhook (EnZona, TransferMovil)
  Future<void> handleLocalPaymentWebhook(Map<String, dynamic> payload) async {
    final status = payload['status'] as String?;
    final transactionId = payload['transaction_id'] as String?;

    if (status == 'success' && transactionId != null) {
      await _db.query('''
        UPDATE payments SET status = 'completed', processed_at = @processed_at
        WHERE external_payment_id = @external_id
      ''', substitutionValues: {
        'external_id': transactionId,
        'processed_at': DateTime.now(),
      });
    } else if (status == 'failed') {
      await _db.query('''
        UPDATE payments SET status = 'failed', failure_reason = @reason
        WHERE external_payment_id = @external_id
      ''', substitutionValues: {
        'external_id': transactionId,
        'reason': payload['error'] ?? 'Payment failed',
      });
    }
  }

  /// Get payment statistics
  Future<Map<String, dynamic>> getPaymentStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start =
        startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final result = await _db.query('''
      SELECT
        COUNT(*) as total,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'failed' THEN 1 END) as failed,
        COUNT(CASE WHEN status = 'refunded' THEN 1 END) as refunded,
        COALESCE(SUM(CASE WHEN status = 'completed' THEN amount ELSE 0 END), 0) as total_amount,
        COALESCE(AVG(CASE WHEN status = 'completed' THEN amount END), 0) as avg_amount
      FROM payments
      WHERE created_at >= @start AND created_at <= @end
    ''', substitutionValues: {'start': start, 'end': end});

    if (result.isEmpty || result.first.isEmpty) {
      return {
        'total': 0,
        'completed': 0,
        'pending': 0,
        'failed': 0,
        'refunded': 0,
        'totalAmount': 0.0,
        'avgAmount': 0.0,
      };
    }

    final row = result.first;
    return {
      'total': row[0] as int? ?? 0,
      'completed': row[1] as int? ?? 0,
      'pending': row[2] as int? ?? 0,
      'failed': row[3] as int? ?? 0,
      'refunded': row[4] as int? ?? 0,
      'totalAmount': (row[5] as num?)?.toDouble() ?? 0.0,
      'avgAmount': (row[6] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Delete a payment method
  Future<void> deletePaymentMethod(
      String paymentMethodId, String userId) async {
    await _db.query('''
      UPDATE payment_methods SET is_active = false, updated_at = @updated_at
      WHERE id = @id AND user_id = @user_id
    ''', substitutionValues: {
      'id': paymentMethodId,
      'user_id': userId,
      'updated_at': DateTime.now(),
    });
  }

  /// Set default payment method
  Future<void> setDefaultPaymentMethod(
      String paymentMethodId, String userId) async {
    // Quitar default de todos
    await _db.query('''
      UPDATE payment_methods SET is_default = false WHERE user_id = @user_id
    ''', substitutionValues: {'user_id': userId});

    // Establecer nuevo default
    await _db.query('''
      UPDATE payment_methods SET is_default = true, updated_at = @updated_at
      WHERE id = @id AND user_id = @user_id
    ''', substitutionValues: {
      'id': paymentMethodId,
      'user_id': userId,
      'updated_at': DateTime.now(),
    });
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Process a payment
  Future<Payment> processPayment({
    required String userId,
    required String paymentMethodId,
    required double amount,
    required String currency,
    String? sessionId,
    String? reservationId,
    String? description,
  }) async {
    final paymentId = 'payment_${DateTime.now().millisecondsSinceEpoch}';

    // Get payment method details
    final paymentMethodResult = await _db.query('''
      SELECT provider, external_id FROM payment_methods
      WHERE id = @id AND user_id = @user_id AND is_active = true
    ''', substitutionValues: {
      'id': paymentMethodId,
      'user_id': userId,
    });

    if (paymentMethodResult.isEmpty) {
      throw Exception('Payment method not found or inactive');
    }

    final paymentMethodRow = paymentMethodResult.first;
    final provider = paymentMethodRow[0] as String;
    final externalId = paymentMethodRow[1] as String?;

    // Process payment based on provider
    final paymentResult = await _processPaymentWithProvider(
      provider: provider,
      externalId: externalId,
      amount: amount,
      currency: currency,
      description: description,
    );

    if (!paymentResult['success']) {
      throw Exception(paymentResult['error'] ?? 'Payment processing failed');
    }

    final externalPaymentId = paymentResult['external_payment_id'];
    final status = paymentResult['status'] ?? 'completed';

    // Create payment record
    await _db.query('''
      INSERT INTO payments (
        id, user_id, session_id, reservation_id, payment_method_id,
        amount, currency, status, payment_provider, external_payment_id,
        description, processed_at, created_at, updated_at
      ) VALUES (
        @id, @user_id, @session_id, @reservation_id, @payment_method_id,
        @amount, @currency, @status, @payment_provider, @external_payment_id,
        @description, @processed_at, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': paymentId,
      'user_id': userId,
      'session_id': sessionId,
      'reservation_id': reservationId,
      'payment_method_id': paymentMethodId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'payment_provider': provider,
      'external_payment_id': externalPaymentId,
      'description': description,
      'processed_at': status == 'completed' ? DateTime.now() : null,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    // Update user balance if payment completed
    if (status == 'completed') {
      await _updateUserBalance(userId, -amount);
    }

    final payment = await getPaymentById(paymentId);
    if (payment == null) {
      throw Exception('Failed to create payment record');
    }

    return payment;
  }

  /// Get payments for a user
  Future<List<Payment>> getUserPayments(
    String userId, {
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT id, user_id, session_id, reservation_id, payment_method_id,
             amount, currency, status, payment_provider, external_payment_id,
             description, failure_reason, processed_at, created_at, updated_at
      FROM payments WHERE user_id = @user_id
      ORDER BY created_at DESC
    ''';

    final substitutionValues = <String, dynamic>{'user_id': userId};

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
    final payments = <Payment>[];

    for (final row in result) {
      final payment = Payment(
        id: row[0] as String,
        userId: row[1] as String,
        sessionId: row[2] as String?,
        reservationId: row[3] as String?,
        paymentMethodId: row[4] as String?,
        amount: (row[5] as num).toDouble(),
        currency: row[6] as String,
        status: row[7] as String,
        paymentProvider: row[8] as String?,
        externalPaymentId: row[9] as String?,
        description: row[10] as String?,
        failureReason: row[11] as String?,
        processedAt: row[12] as DateTime?,
        createdAt: row[13] as DateTime,
        updatedAt: row[14] as DateTime,
      );
      payments.add(payment);
    }

    return payments;
  }

  /// Get payment methods for a user
  Future<List<PaymentMethod>> getUserPaymentMethods(String userId) async {
    final result = await _db.query('''
      SELECT id, user_id, provider, external_id, last4, brand,
             expiry_month, expiry_year, is_default, is_active, created_at, updated_at
      FROM payment_methods
      WHERE user_id = @user_id AND is_active = true
      ORDER BY is_default DESC, created_at DESC
    ''', substitutionValues: {'user_id': userId});

    final methods = <PaymentMethod>[];
    for (final row in result) {
      final method = PaymentMethod(
        id: row[0] as String,
        userId: row[1] as String,
        provider: row[2] as String,
        externalId: row[3] as String?,
        last4: row[4] as String?,
        brand: row[5] as String?,
        expiryMonth: row[6] as int?,
        expiryYear: row[7] as int?,
        isDefault: row[8] as bool? ?? false,
        isActive: row[9] as bool? ?? true,
        createdAt: row[10] as DateTime? ?? DateTime.now(),
        updatedAt: row[11] as DateTime? ?? DateTime.now(),
      );
      methods.add(method);
    }
    return methods;
  }

  /// Remove payment method
  Future<void> removePaymentMethod(String userId, String methodId) async {
    await _db.query(
      'UPDATE payment_methods SET is_active = false, updated_at = @updated_at WHERE id = @id AND user_id = @user_id',
      substitutionValues: {
        'id': methodId,
        'user_id': userId,
        'updated_at': DateTime.now(),
      },
    );
  }

  /// Process refund
  Future<Payment> processRefund({
    required String paymentId,
    required double amount,
    String? reason,
  }) async {
    final payment = await getPaymentById(paymentId);
    if (payment == null) {
      throw Exception('Payment not found');
    }

    if (payment.status != 'completed') {
      throw Exception('Can only refund completed payments');
    }

    if (amount > payment.amount) {
      throw Exception('Refund amount cannot exceed payment amount');
    }

    // Process refund with payment provider
    final refundResult = await _processRefundWithProvider(
      payment.paymentProvider!,
      payment.externalPaymentId!,
      amount,
    );

    if (!refundResult['success']) {
      throw Exception(refundResult['error'] ?? 'Refund processing failed');
    }

    final refundId = 'refund_${DateTime.now().millisecondsSinceEpoch}';

    // Create refund payment record
    await _db.query('''
      INSERT INTO payments (
        id, user_id, session_id, reservation_id, payment_method_id,
        amount, currency, status, payment_provider, external_payment_id,
        description, processed_at, created_at, updated_at
      ) VALUES (
        @id, @user_id, @session_id, @reservation_id, @payment_method_id,
        @amount, @currency, @status, @payment_provider, @external_payment_id,
        @description, @processed_at, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': refundId,
      'user_id': payment.userId,
      'session_id': payment.sessionId,
      'reservation_id': payment.reservationId,
      'payment_method_id': payment.paymentMethodId,
      'amount': -amount, // Negative amount for refund
      'currency': payment.currency,
      'status': 'refunded',
      'payment_provider': payment.paymentProvider,
      'external_payment_id': refundResult['external_refund_id'],
      'description': 'Refund: ${reason ?? "No reason provided"}',
      'processed_at': DateTime.now(),
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    // Update user balance
    await _updateUserBalance(payment.userId, amount);

    final refundPayment = await getPaymentById(refundId);
    if (refundPayment == null) {
      throw Exception('Failed to create refund record');
    }

    return refundPayment;
  }

  /// Get user balance
  Future<double> getUserBalance(String userId) async {
    final result = await _db.query(
      'SELECT balance FROM users WHERE id = @id',
      substitutionValues: {'id': userId},
    );

    if (result.isEmpty) {
      throw Exception('User not found');
    }

    return (result.first[0] as num?)?.toDouble() ?? 0.0;
  }

  /// Add balance to user account
  Future<void> addBalance(
      String userId, double amount, String paymentMethodId) async {
    // Process payment first
    final payment = await processPayment(
      userId: userId,
      paymentMethodId: paymentMethodId,
      amount: amount,
      currency: 'CUP',
      description: 'Balance top-up',
    );

    if (payment.status == 'completed') {
      await _updateUserBalance(userId, amount);
    }
  }

  Future<void> _updateUserBalance(String userId, double amount) async {
    await _db.query(
      'UPDATE users SET balance = balance + @amount, updated_at = @updated_at WHERE id = @id',
      substitutionValues: {
        'id': userId,
        'amount': amount,
        'updated_at': DateTime.now(),
      },
    );
  }

  Future<Map<String, dynamic>> _processPaymentWithProvider({
    required String provider,
    String? externalId,
    required double amount,
    required String currency,
    String? description,
  }) async {
    // This would integrate with actual payment providers
    // For now, simulate successful payment
    switch (provider) {
      case 'stripe':
        // Integrate with Stripe API
        return {
          'success': true,
          'external_payment_id':
              'stripe_pi_${DateTime.now().millisecondsSinceEpoch}',
          'status': 'completed',
        };
      case 'paypal':
        // Integrate with PayPal API
        return {
          'success': true,
          'external_payment_id':
              'paypal_${DateTime.now().millisecondsSinceEpoch}',
          'status': 'completed',
        };
      case 'enzona':
        // Integrate with EnZona API
        return {
          'success': true,
          'external_payment_id':
              'enzona_${DateTime.now().millisecondsSinceEpoch}',
          'status': 'completed',
        };
      case 'transfermovil':
        // Integrate with Transfermóvil API
        return {
          'success': true,
          'external_payment_id':
              'transfermovil_${DateTime.now().millisecondsSinceEpoch}',
          'status': 'completed',
        };
      default:
        return {
          'success': false,
          'error': 'Unsupported payment provider',
        };
    }
  }

  Future<Map<String, dynamic>> _processRefundWithProvider(
    String provider,
    String externalPaymentId,
    double amount,
  ) async {
    // This would integrate with payment providers for refunds
    // For now, simulate successful refund
    return {
      'success': true,
      'external_refund_id':
          '${provider}_refund_${DateTime.now().millisecondsSinceEpoch}',
    };
  }
}
