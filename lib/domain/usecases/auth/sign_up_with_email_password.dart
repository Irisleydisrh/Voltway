import 'package:dartz/dartz.dart';

import 'package:voltway/domain/repositories/auth_repository.dart';
import '../../../domain/entities/user.dart' as domain;
import 'package:voltway/domain/failures/auth_failure.dart';

class SignUpWithEmailPassword {
  final AuthRepository _repository;

  SignUpWithEmailPassword(this._repository);

  Future<Either<AuthFailure, domain.User>> call({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return _repository.signUp(
      email,
      password,
      name,
    );
  }
} 
