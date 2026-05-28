import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/failures/auth_failure.dart';
import 'package:voltway/domain/entities/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_viewmodel.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

/// [AuthViewModel] — Gestor de estado para la autenticación de usuarios.
/// 
/// Coordina eventos de inicio de sesión, registro, cierre de sesión y 
/// recuperación de contraseña, comunicándose con el [AuthRepository].
class AuthViewModel extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.initial()) {
    on<AuthEvent>((event, emit) async {
      await event.when(
        checkRequested: () => _onAuthCheckRequested(emit),
        signInRequested: (email, password) => _onSignInRequested(email, password, emit),
        signOutRequested: () => _onSignOutRequested(emit),
        signUpRequested: (email, password, name) => _onSignUpRequested(email, password, name, emit),
        passwordResetRequested: (email) => _onPasswordResetRequested(email, emit),
        passwordChangeRequested: (email, token, newPassword) => _onPasswordChangeRequested(email, token, newPassword, emit),
      );
    });
  }

  Future<void> _onAuthCheckRequested(Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    if (await _authRepository.isUserLoggedIn()) {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthState.authenticated(user));
      } else {
        emit(const AuthState.unauthenticated());
      }
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onSignInRequested(
    String email,
    String password,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    emit(result.fold(
      (failure) => AuthState.error(failure),
      (user) => AuthState.authenticated(user),
    ));
  }

  Future<void> _onSignOutRequested(Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await _authRepository.signOut();
    emit(result.fold(
      (failure) => AuthState.error(failure),
      (_) => const AuthState.unauthenticated(),
    ));
  }

  Future<void> _onSignUpRequested(
    String email,
    String password,
    String name,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _authRepository.signUp(email, password, name);
    emit(result.fold(
      (failure) => AuthState.error(failure),
      (user) => AuthState.authenticated(user),
    ));
  }

  Future<void> _onPasswordResetRequested(
    String email,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _authRepository.resetPassword(email);
    emit(result.fold(
      (failure) => AuthState.error(failure),
      (_) => const AuthState.unauthenticated(),
    ));
  }

  Future<void> _onPasswordChangeRequested(
    String email,
    String token,
    String newPassword,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _authRepository.resetPassword(email);
    emit(result.fold(
      (failure) => AuthState.error(failure),
      (_) => const AuthState.unauthenticated(),
    ));
  }
}
