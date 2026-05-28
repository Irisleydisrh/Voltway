part of 'auth_viewmodel.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.checkRequested() = _CheckRequested;
  const factory AuthEvent.signInRequested(String email, String password) = _SignInRequested;
  const factory AuthEvent.signOutRequested() = SignOutRequested;
  const factory AuthEvent.signUpRequested(String email, String password, String name) = _SignUpRequested;
  const factory AuthEvent.passwordResetRequested(String email) = _PasswordResetRequested;
  const factory AuthEvent.passwordChangeRequested(String email, String token, String newPassword) = _PasswordChangeRequested;
}
