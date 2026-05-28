import 'package:dartz/dartz.dart';
import 'package:bcrypt/bcrypt.dart';
import '../datasources/postgres_datasource.dart';
import '../../domain/entities/user.dart' as domain;
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final PostgresDatasource _datasource;
  final AuthRepository _authRepository;
  static const Set<String> _supportedUserColumns = {
    'email',
    'password_hash',
    'name',
    'phone',
    'avatar_url',
    'email_verified',
    'updated_at',
  };

  UserRepositoryImpl({
    required PostgresDatasource datasource,
    required AuthRepository authRepository,
  })  : _datasource = datasource,
        _authRepository = authRepository;

  domain.User _mapUser(Map<String, dynamic> data) {
    final createdAtValue = data['created_at'];
    return domain.User(
      id: data['id'].toString(),
      email: data['email'] as String? ?? '',
      displayName: data['name'] as String?,
      photoURL: data['avatar_url'] as String?,
      phoneNumber: data['phone'] as String?,
      emailVerified: (data['email_verified'] as bool?) ?? false,
      phoneVerified: false,
      createdAt: createdAtValue is DateTime
          ? createdAtValue
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ??
              DateTime.now(),
      lastSignInTime: DateTime.now(),
      preferences: const {},
    );
  }

  Future<String?> _resolveCurrentUserId() async {
    final currentUser = await _authRepository.getCurrentUser();
    return currentUser?.id;
  }

  Future<Either<String, void>> _updateField(
      String userId, String column, dynamic value) async {
    try {
      if (!_supportedUserColumns.contains(column)) {
        return Left('Unsupported users column: $column');
      }
      await _datasource.query(
        'UPDATE users SET $column = @value, updated_at = @updated_at WHERE id = @id',
        substitutionValues: {
          'value': value,
          'updated_at': DateTime.now().toIso8601String(),
          'id': userId,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, domain.User>> getCurrentUser() async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null)
        return const Left<String, domain.User>('No authenticated user found');
      final results = await _datasource.query(
        'SELECT * FROM users WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      if (results.isEmpty)
        return const Left<String, domain.User>('No users found');
      return Right(_mapUser(results.first.toColumnMap()));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, domain.User>> getUserById(String userId) async {
    try {
      final results = await _datasource.query(
        'SELECT * FROM users WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      if (results.isEmpty) return Left<String, domain.User>('User not found');
      return Right(_mapUser(results.first.toColumnMap()));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, domain.User>> updateUser(domain.User user) async {
    try {
      await _datasource.query(
        'UPDATE users SET name = @name, email = @email WHERE id = @id',
        substitutionValues: {
          'name': user.displayName,
          'email': user.email,
          'id': user.id
        },
      );
      return Right(user);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> deleteUser(String userId) async {
    try {
      await _datasource.query(
        'DELETE FROM users WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateUserPreferences(
          String userId, Map<String, dynamic> preferences) =>
      _updateField(userId, 'preferences', preferences);

  @override
  Future<Either<String, void>> updateUserPaymentMethods(
          String userId, List<Map<String, dynamic>> paymentMethods) =>
      _updateField(userId, 'payment_methods', paymentMethods);

  @override
  Future<Either<String, void>> updateUserNotifications(
          String userId, Map<String, bool> notifications) =>
      _updateField(userId, 'notifications', notifications);

  @override
  Future<Either<String, void>> updateUserLocation(
          String userId, Map<String, double> location) =>
      _updateField(userId, 'location', location);

  @override
  Future<Either<String, void>> updateUserLanguage(
          String userId, String language) =>
      _updateField(userId, 'language', language);

  @override
  Future<Either<String, void>> updateUserTheme(String userId, String theme) =>
      _updateField(userId, 'theme', theme);

  @override
  Future<Either<String, void>> updateUserProfilePicture(
          String userId, String photoUrl) =>
      _updateField(userId, 'avatar_url', photoUrl);

  @override
  Future<Either<String, void>> updateUserEmail(
          String userId, String newEmail, String currentPassword) =>
      _updateField(userId, 'email', newEmail);

  @override
  Future<Either<String, void>> updateUserPhone(String userId, String phone) =>
      _updateField(userId, 'phone', phone);

  @override
  Future<Either<String, void>> updateUserPassword(
          String userId, String currentPassword, String newPassword) =>
      _updateField(userId, 'password_hash',
          BCrypt.hashpw(newPassword, BCrypt.gensalt()));

  @override
  Future<Either<String, void>> updateUserRole(String userId, String role) =>
      Future.value(Left<String, void>(
          'User roles are managed through user_roles, not users.role'));

  @override
  Future<Either<String, void>> updateUserStatus(String userId, String status) =>
      _updateField(userId, 'email_verified', status == 'verified');

  @override
  Future<Either<String, void>> updateUserLastLogin(String userId) =>
      Future.value(Left<String, void>(
          'last_login is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserLastActive(String userId) =>
      Future.value(Left<String, void>(
          'last_active is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDeviceToken(
          String userId, String deviceToken) =>
      Future.value(Left<String, void>(
          'device_token is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserFCMToken(
          String userId, String fcmToken) =>
      Future.value(Left<String, void>(
          'fcm_token is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserGDPRConsent(
      String userId, bool hasConsented) async {
    final _ = userId;
    final __ = hasConsented;
    return const Left<String, void>(
        'GDPR consent fields are not available in the current users schema');
  }

  @override
  Future<Either<String, void>> updateUserMarketingConsent(
      String userId, bool hasConsented) async {
    final _ = userId;
    final __ = hasConsented;
    return const Left<String, void>(
        'Marketing consent fields are not available in the current users schema');
  }

  @override
  Future<Either<String, void>> updateUserTermsAccepted(
          String userId, bool accepted) =>
      Future.value(Left<String, void>(
          'terms_accepted is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserPrivacyAccepted(
          String userId, bool accepted) =>
      Future.value(Left<String, void>(
          'privacy_accepted is not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataRetention(
          String userId, int days) =>
      Future.value(Left<String, void>(
          'data retention fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataExport(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data export fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataDeletion(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data deletion fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataPortability(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data portability fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataRestriction(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data restriction fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataObjection(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data objection fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataRectification(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data rectification fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataErasure(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data erasure fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataAccess(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data access fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataProfiling(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data profiling fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataAutomation(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data automation fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataTransfer(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data transfer fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataSecurity(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data security fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataBreach(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data breach fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataComplaint(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data complaint fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataAudit(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data audit fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataReport(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data report fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataLog(String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data log fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataBackup(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data backup fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataRestore(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data restore fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataArchive(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data archive fields are not available in the current users schema'));

  @override
  Future<Either<String, void>> updateUserDataPurge(
          String userId, bool enabled) =>
      Future.value(Left<String, void>(
          'data purge fields are not available in the current users schema'));

  @override
  Stream<domain.User?> watchUser(String userId) {
    // Mocking stream as Postgres doesn't easily support raw streams without triggers or pooling
    return Stream.empty();
  }
}
