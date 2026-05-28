import 'package:dartz/dartz.dart';

import 'package:voltway/domain/repositories/auth_repository.dart';
import '../../../domain/entities/user.dart' as domain;
import 'package:voltway/domain/failures/auth_failure.dart';

class SignInWithEmailPassword {
  final AuthRepository _repository;

  SignInWithEmailPassword(this._repository);

  Future<Either<AuthFailure, domain.User>> call(String email, String password) async {
    return _repository.signInWithEmailAndPassword(email: email, password: password);
  }
} 
