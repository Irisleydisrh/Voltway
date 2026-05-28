part of 'auth_viewmodel.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error, passwordChanged }

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(User user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(AuthFailure failure) = _Error;

  const AuthState._();

  AuthStatus get status {
    return map(
      initial: (_) => AuthStatus.initial,
      loading: (_) => AuthStatus.loading,
      authenticated: (_) => AuthStatus.authenticated,
      unauthenticated: (_) => AuthStatus.unauthenticated,
      error: (_) => AuthStatus.error,
    );
  }

  String? get errorMessage => maybeMap(
    error: (state) => state.failure.toString(),
    orElse: () => null,
  );
}
