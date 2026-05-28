import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String? name;
  final String? photoUrl;
  final List<String> vehicles;
  final List<String> savedPaymentMethods;
  final Map<String, dynamic> preferences;
  final DateTime createdAt;
  final DateTime lastLogin;

  const UserModel({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    this.vehicles = const [],
    this.savedPaymentMethods = const [],
    this.preferences = const {},
    required this.createdAt,
    required this.lastLogin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      photoUrl: json['photoUrl'] as String?,
      vehicles: List<String>.from((json['vehicles'] as List<dynamic>?) ?? []),
      savedPaymentMethods: List<String>.from((json['savedPaymentMethods'] as List<dynamic>?) ?? []),
      preferences: Map<String, dynamic>.from((json['preferences'] as Map<String, dynamic>?) ?? {}),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLogin: DateTime.parse(json['lastLogin'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'vehicles': vehicles,
      'savedPaymentMethods': savedPaymentMethods,
      'preferences': preferences,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    List<String>? vehicles,
    List<String>? savedPaymentMethods,
    Map<String, dynamic>? preferences,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      vehicles: vehicles ?? this.vehicles,
      savedPaymentMethods: savedPaymentMethods ?? this.savedPaymentMethods,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        photoUrl,
        vehicles,
        savedPaymentMethods,
        preferences,
        createdAt,
        lastLogin,
      ];
} 
