import 'package:dartz/dartz.dart';
import '../entities/user.dart' as domain;
import 'package:voltway/domain/failures/auth_failure.dart';
import 'package:voltway/data/repositories/auth_repository_impl.dart';
import 'package:voltway/domain/factories/user_factory.dart';

abstract class AuthCommand {
  Future<Either<AuthFailure, domain.User>> execute();
}

class SignInWithEmailCommand implements AuthCommand {
  final AuthRepositoryImpl _repository;
  final String email;
  final String password;

  SignInWithEmailCommand(this._repository, this.email, this.password);

  @override
  Future<Either<AuthFailure, domain.User>> execute() {
    return _repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}


class SignOutCommand implements AuthCommand {
  final AuthRepositoryImpl _repository;

  SignOutCommand(this._repository);

  @override
  Future<Either<AuthFailure, domain.User>> execute() async {
    await _repository.signOut();
    return Right(UserFactory.createEmpty());
  }
}
