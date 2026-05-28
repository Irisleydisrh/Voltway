import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import '../core/database/database_connection.dart';
import '../models/user.dart';

class AuthService {
  final DatabaseConnection _db;

  AuthService(this._db);

  String get _jwtSecret =>
      Platform.environment['JWT_SECRET'] ?? 'voltway-dev-secret';

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  bool _verifyPassword(String password, String hash) {
    return _hashPassword(password) == hash;
  }

  String _generateToken(String userId, String email) {
    final jwt = JWT({
      'userId': userId,
      'email': email,
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'exp': DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch ~/
          1000,
    });

    return jwt.sign(SecretKey(_jwtSecret));
  }

  String _generatePasswordResetToken(String userId) {
    final jwt = JWT({
      'userId': userId,
      'type': 'password_reset',
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'exp': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
          1000,
    });

    return jwt.sign(SecretKey(_jwtSecret));
  }

  String _generateEmailVerificationToken(String userId) {
    final jwt = JWT({
      'userId': userId,
      'type': 'email_verification',
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'exp': DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch ~/
          1000,
    });

    return jwt.sign(SecretKey(_jwtSecret));
  }

  User _mapUser(List<dynamic> row) {
    return User(
      id: row[0].toString(),
      email: row[1] as String,
      name: row[2] as String?,
      phone: row[3] as String?,
      avatarUrl: row[4] as String?,
      isActive: row[5] as bool,
      emailVerified: row[6] as bool,
      createdAt: row[7] as DateTime,
      updatedAt: row[8] as DateTime,
      passwordHash: row.length > 9 ? row[9] as String? : null,
    );
  }

  Future<User> register({
    required String email,
    required String password,
    required String? firstName,
    required String? lastName,
    String? phone,
  }) async {
    final existingUserResult = await _db.query(
      'SELECT id FROM users WHERE email = @email',
      substitutionValues: {'email': email},
    );

    if (existingUserResult.isNotEmpty) {
      throw Exception('User with this email already exists');
    }

    final name = [firstName, lastName]
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(' ')
        .trim();

    final result = await _db.query(
      '''
      INSERT INTO users (email, password_hash, name, phone, is_active, email_verified, created_at, updated_at)
      VALUES (@email, @password_hash, @name, @phone, TRUE, FALSE, @created_at, @updated_at)
      RETURNING id, email, name, phone, avatar_url, is_active, email_verified, created_at, updated_at
      ''',
      substitutionValues: {
        'email': email,
        'password_hash': _hashPassword(password),
        'name': name.isEmpty ? null : name,
        'phone': phone,
        'created_at': DateTime.now(),
        'updated_at': DateTime.now(),
      },
    );

    return _mapUser(result.first);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await _db.query(
      '''
      SELECT id, email, name, phone, avatar_url, is_active, email_verified, created_at, updated_at, password_hash
      FROM users
      WHERE email = @email
      ''',
      substitutionValues: {'email': email},
    );

    if (result.isEmpty) {
      throw Exception('Invalid email or password');
    }

    final user = _mapUser(result.first);
    final storedHash = user.passwordHash ?? '';

    if (!_verifyPassword(password, storedHash)) {
      throw Exception('Invalid email or password');
    }

    if (!user.isActive) {
      throw Exception('Account is deactivated');
    }

    final token = _generateToken(user.id, user.email);

    return {
      'user': user.toJson(),
      'token': token,
      'refreshToken': token,
      'expiresAt': DateTime.now().add(const Duration(hours: 24)).toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    try {
      final decoded = JWT.verify(refreshToken, SecretKey(_jwtSecret));
      final userId = decoded.payload['userId'] as String;
      final user = await getUserById(userId);
      if (user == null || !user.isActive) {
        throw Exception('Invalid refresh token');
      }

      final token = _generateToken(user.id, user.email);
      return {
        'token': token,
        'refreshToken': token,
        'expiresAt': DateTime.now().add(const Duration(hours: 24)).toIso8601String(),
      };
    } catch (e) {
      throw Exception('Invalid refresh token');
    }
  }

  Future<void> logout(String userId, [String? refreshToken]) async {
    final _ = userId;
    final __ = refreshToken;
  }

  Future<String?> verifyToken(String token) async {
    try {
      final decoded = JWT.verify(token, SecretKey(_jwtSecret));
      final userId = decoded.payload['userId'] as String;
      final user = await getUserById(userId);
      if (user == null || !user.isActive) {
        return null;
      }
      return userId;
    } catch (e) {
      return null;
    }
  }

  Future<User?> getUserById(String userId) async {
    final result = await _db.query(
      '''
      SELECT id, email, name, phone, avatar_url, is_active, email_verified, created_at, updated_at
      FROM users
      WHERE id = @id
      ''',
      substitutionValues: {'id': userId},
    );

    if (result.isEmpty) {
      return null;
    }

    return _mapUser(result.first);
  }

  Future<User> updateProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? phone,
    String? avatar,
  }) async {
    final currentUser = await getUserById(userId);
    if (currentUser == null) {
      throw Exception('User not found');
    }

    final providedName = [firstName, lastName]
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(' ')
        .trim();

    final nextName = providedName.isEmpty ? currentUser.name : providedName;

    final result = await _db.query(
      '''
      UPDATE users
      SET name = @name, phone = @phone, avatar_url = @avatar_url, updated_at = @updated_at
      WHERE id = @id
      RETURNING id, email, name, phone, avatar_url, is_active, email_verified, created_at, updated_at
      ''',
      substitutionValues: {
        'id': userId,
        'name': nextName,
        'phone': phone ?? currentUser.phone,
        'avatar_url': avatar ?? currentUser.avatarUrl,
        'updated_at': DateTime.now(),
      },
    );

    return _mapUser(result.first);
  }

  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _db.query(
      'SELECT password_hash FROM users WHERE id = @id',
      substitutionValues: {'id': userId},
    );

    if (result.isEmpty) {
      throw Exception('User not found');
    }

    final hashedPassword = result.first[0] as String;

    if (!_verifyPassword(currentPassword, hashedPassword)) {
      throw Exception('Invalid current password');
    }

    await _db.query(
      '''
      UPDATE users
      SET password_hash = @password_hash, updated_at = @updated_at
      WHERE id = @id
      ''',
      substitutionValues: {
        'id': userId,
        'password_hash': _hashPassword(newPassword),
        'updated_at': DateTime.now(),
      },
    );
  }

  Future<void> forgotPassword(String email) => requestPasswordReset(email);

  Future<void> requestPasswordReset(String email) async {
    final result = await _db.query(
      'SELECT id FROM users WHERE email = @email AND is_active = TRUE',
      substitutionValues: {'email': email},
    );

    if (result.isEmpty) {
      return;
    }

    final userId = result.first[0].toString();
    final resetToken = _generatePasswordResetToken(userId);
    print('Password reset token for $email: $resetToken');
  }

  Future<void> resetPassword(String token, String newPassword) async {
    try {
      final decoded = JWT.verify(token, SecretKey(_jwtSecret));
      if (decoded.payload['type'] != 'password_reset') {
        throw Exception('Invalid reset token');
      }

      final userId = decoded.payload['userId'] as String;
      await _db.query(
        '''
        UPDATE users
        SET password_hash = @password_hash, updated_at = @updated_at
        WHERE id = @id
        ''',
        substitutionValues: {
          'id': userId,
          'password_hash': _hashPassword(newPassword),
          'updated_at': DateTime.now(),
        },
      );
    } catch (e) {
      throw Exception('Invalid or expired reset token');
    }
  }

  Future<void> verifyEmail(String token) async {
    try {
      final decoded = JWT.verify(token, SecretKey(_jwtSecret));
      if (decoded.payload['type'] != 'email_verification') {
        throw Exception('Invalid email verification token');
      }

      final userId = decoded.payload['userId'] as String;
      await _db.query(
        '''
        UPDATE users
        SET email_verified = TRUE, updated_at = @updated_at
        WHERE id = @id
        ''',
        substitutionValues: {
          'id': userId,
          'updated_at': DateTime.now(),
        },
      );
    } catch (e) {
      throw Exception('Invalid email verification token');
    }
  }

  Future<void> resendVerificationEmail(String userId) async {
    final user = await getUserById(userId);
    if (user == null) {
      throw Exception('User not found');
    }

    final verificationToken = _generateEmailVerificationToken(userId);
    print('Email verification token for ${user.email}: $verificationToken');
  }
}
