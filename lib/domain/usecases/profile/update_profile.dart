import 'package:dartz/dartz.dart';
import 'package:voltway/core/error/failures.dart';
import 'package:voltway/domain/entities/profile.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';

class UpdateProfile {
  final ProfileRepository repository;

  UpdateProfile(this.repository);

  Future<Either<Failure, Profile>> call(Profile profile) async {
    return await repository.updateProfile(profile);
  }
} 
