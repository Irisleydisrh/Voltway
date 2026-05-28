import 'package:dartz/dartz.dart';
import 'package:voltway/core/error/failures.dart';
import 'package:voltway/domain/entities/profile.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';

class GetProfile {
  final ProfileRepository repository;

  GetProfile(this.repository);

  Future<Either<Failure, Profile>> call() async {
    return await repository.getProfile();
  }
} 
