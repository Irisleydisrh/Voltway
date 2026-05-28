import 'package:json_annotation/json_annotation.dart';

part 'payment.g.dart';

@JsonSerializable()
class PaymentMethod {
  final String id;
  final String userId;
  final String provider;
  final String? externalId;
  final String? last4;
  final String? brand;
  final int? expiryMonth;
  final int? expiryYear;
  final bool isDefault;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  PaymentMethod({
    required this.id,
    required this.userId,
    required this.provider,
    this.externalId,
    this.last4,
    this.brand,
    this.expiryMonth,
    this.expiryYear,
    this.isDefault = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentMethodToJson(this);

  bool get isExpired {
    if (expiryYear == null || expiryMonth == null) return false;
    final now = DateTime.now();
    final expiryDate = DateTime(expiryYear!, expiryMonth!);
    return expiryDate.isBefore(DateTime(now.year, now.month));
  }

  String get maskedNumber {
    if (last4 == null) return '****';
    return '**** **** **** $last4';
  }
}

@JsonSerializable()
class Payment {
  final String id;
  final String userId;
  final String? sessionId;
  final String? reservationId;
  final String? paymentMethodId;
  final double amount;
  final String currency;
  final String status;
  final String? paymentProvider;
  final String? externalPaymentId;
  final String? description;
  final String? failureReason;
  final DateTime? processedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Payment({
    required this.id,
    required this.userId,
    this.sessionId,
    this.reservationId,
    this.paymentMethodId,
    required this.amount,
    required this.currency,
    required this.status,
    this.paymentProvider,
    this.externalPaymentId,
    this.description,
    this.failureReason,
    this.processedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentToJson(this);

  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isRefunded => status == 'refunded';
}

@JsonSerializable()
class CreatePaymentRequest {
  final String? sessionId;
  final String? reservationId;
  final String paymentMethodId;
  final double amount;
  final String currency;
  final String? description;

  CreatePaymentRequest({
    this.sessionId,
    this.reservationId,
    required this.paymentMethodId,
    required this.amount,
    this.currency = 'CUP',
    this.description,
  });

  factory CreatePaymentRequest.fromJson(Map<String, dynamic> json) =>
      _$CreatePaymentRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreatePaymentRequestToJson(this);
}

@JsonSerializable()
class PaymentIntent {
  final String id;
  final String clientSecret;
  final double amount;
  final String currency;
  final String status;
  final Map<String, dynamic>? metadata;

  PaymentIntent({
    required this.id,
    required this.clientSecret,
    required this.amount,
    required this.currency,
    required this.status,
    this.metadata,
  });

  factory PaymentIntent.fromJson(Map<String, dynamic> json) =>
      _$PaymentIntentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentIntentToJson(this);
}

enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  refunded;

  String get value {
    switch (this) {
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.processing:
        return 'processing';
      case PaymentStatus.completed:
        return 'completed';
      case PaymentStatus.failed:
        return 'failed';
      case PaymentStatus.refunded:
        return 'refunded';
    }
  }

  static PaymentStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return PaymentStatus.pending;
      case 'processing':
        return PaymentStatus.processing;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        throw ArgumentError('Invalid payment status: $value');
    }
  }
}

enum PaymentProvider {
  stripe,
  paypal,
  googlePay,
  applePay,
  enzona,
  transfermovil;

  String get value {
    switch (this) {
      case PaymentProvider.stripe:
        return 'stripe';
      case PaymentProvider.paypal:
        return 'paypal';
      case PaymentProvider.googlePay:
        return 'google_pay';
      case PaymentProvider.applePay:
        return 'apple_pay';
      case PaymentProvider.enzona:
        return 'enzona';
      case PaymentProvider.transfermovil:
        return 'transfermovil';
    }
  }

  static PaymentProvider fromString(String value) {
    switch (value) {
      case 'stripe':
        return PaymentProvider.stripe;
      case 'paypal':
        return PaymentProvider.paypal;
      case 'google_pay':
        return PaymentProvider.googlePay;
      case 'apple_pay':
        return PaymentProvider.applePay;
      case 'enzona':
        return PaymentProvider.enzona;
      case 'transfermovil':
        return PaymentProvider.transfermovil;
      default:
        throw ArgumentError('Invalid payment provider: $value');
    }
  }
}
