import 'package:dartz/dartz.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:voltway/core/error/failures.dart';
import '../datasources/postgres_datasource.dart';
import 'package:voltway/domain/entities/profile.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final PostgresDatasource _datasource;
  final AuthRepository _authRepository;
  
  ProfileRepositoryImpl({
    required PostgresDatasource datasource,
    required AuthRepository authRepository,
  })  : _datasource = datasource,
        _authRepository = authRepository;

  Future<String?> _resolveCurrentUserId() async {
    final currentUser = await _authRepository.getCurrentUser();
    return currentUser?.id;
  }

  @override
  Future<Either<Failure, Profile>> getProfile() async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        return const Left(AuthFailure('No authenticated user found'));
      }
      final results = await _datasource.query(
        'SELECT * FROM users WHERE id = @id LIMIT 1',
        substitutionValues: {'id': userId},
      );
      if (results.isEmpty) {
        return const Left(AuthFailure('No profile found'));
      }

      final data = results.first.toColumnMap();
      
      return Right(Profile(
        id: data['id'].toString(),
        name: (data['name'] as String?) ?? '',
        email: (data['email'] as String?) ?? '',
        phone: (data['phone'] as String?) ?? '',
        imageUrl: data['avatar_url'] as String?,
        chargingNotifications: true,
        promotions: false,
        stationUpdates: true,
      ));
    } catch (e) {
      return Left(ProfileFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Profile>> updateProfile(Profile profile) async {
    try {
      await _datasource.query(
        'UPDATE users SET name = @name, phone = @phone, avatar_url = @avatar_url, updated_at = @updated_at WHERE id = @id',
        substitutionValues: {
          'name': profile.name,
          'phone': profile.phone,
          'avatar_url': profile.imageUrl,
          'updated_at': DateTime.now().toIso8601String(),
          'id': profile.id,
        },
      );
      return Right(profile);
    } catch (e) {
      return Left(ProfileFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProfile(String userId) async {
    try {
      await _datasource.query(
        'DELETE FROM users WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      return const Right(null);
    } catch (e) {
      return Left(ProfileFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        return const Left(AuthFailure('No authenticated user found'));
      }
      final results = await _datasource.query(
        'SELECT password_hash FROM users WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      if (results.isEmpty) {
        return const Left(AuthFailure('No profile found'));
      }
      final storedHash =
          results.first.toColumnMap()['password_hash'] as String? ?? '';
      if (!BCrypt.checkpw(currentPassword, storedHash)) {
        return const Left(ProfileFailure('Current password is incorrect'));
      }
      await _datasource.query(
        'UPDATE users SET password_hash = @newPassword, updated_at = @updated_at WHERE id = @id',
        substitutionValues: {
          'newPassword': BCrypt.hashpw(newPassword, BCrypt.gensalt()),
          'updated_at': DateTime.now().toIso8601String(),
          'id': userId,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(ProfileFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateNotificationSettings({
    required bool chargingNotifications,
    required bool promotions,
    required bool stationUpdates,
  }) async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        return const Left(AuthFailure('No authenticated user found'));
      }
      // The current schema does not persist per-user notification toggles yet.
      // We return success so settings can work without writing to invalid columns.
      if (!chargingNotifications && !promotions && !stationUpdates) {
        return const Right(null);
      }
      return const Right(null);
    } catch (e) {
      return Left(ProfileFailure(e.toString()));
    }
  }
}
