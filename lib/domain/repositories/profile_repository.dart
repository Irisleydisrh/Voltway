import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/profile.dart';
import 'package:voltway/core/error/failures.dart';

abstract class ProfileRepository {
  Future<Either<Failure, Profile>> getProfile();
  Future<Either<Failure, Profile>> updateProfile(Profile profile);
  Future<Either<Failure, void>> deleteProfile(String userId);
  Future<Either<Failure, void>> updatePassword(String currentPassword, String newPassword);
  Future<Either<Failure, void>> updateNotificationSettings({
    required bool chargingNotifications,
    required bool promotions,
    required bool stationUpdates,
  });
} 
