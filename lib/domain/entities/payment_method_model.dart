import 'package:equatable/equatable.dart';

enum PaymentMethodType {
  creditCard,
  debitCard,
  bankAccount
}

class PaymentMethod extends Equatable {
  final String id;
  final String userId;
  final PaymentMethodType type;
  final String lastFourDigits;
  final String brand;
  final bool isDefault;
  final DateTime expiryDate;
  final Map<String, dynamic>? metadata;

  const PaymentMethod({
    required this.id,
    required this.userId,
    required this.type,
    required this.lastFourDigits,
    required this.brand,
    required this.isDefault,
    required this.expiryDate,
    this.metadata,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: PaymentMethodType.values.firstWhere(
        (e) => e.toString() == 'PaymentMethodType.${json['type']}',
      ),
      lastFourDigits: json['lastFourDigits'] as String,
      brand: json['brand'] as String,
      isDefault: json['isDefault'] as bool,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'lastFourDigits': lastFourDigits,
      'brand': brand,
      'isDefault': isDefault,
      'expiryDate': expiryDate.toIso8601String(),
      'metadata': metadata,
    };
  }

  PaymentMethod copyWith({
    String? id,
    String? userId,
    PaymentMethodType? type,
    String? lastFourDigits,
    String? brand,
    bool? isDefault,
    DateTime? expiryDate,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
      brand: brand ?? this.brand,
      isDefault: isDefault ?? this.isDefault,
      expiryDate: expiryDate ?? this.expiryDate,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        lastFourDigits,
        brand,
        isDefault,
        expiryDate,
        metadata,
      ];
} 
