import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// [User] — Entidad que representa a un usuario en el sistema Voltway.
/// 
/// Contiene información sobre el perfil, estado de verificación y
/// preferencias personales. Utiliza el paquete 'freezed' para inmutabilidad.
@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
    required bool emailVerified,
    required bool phoneVerified,
    required DateTime createdAt,
    required DateTime lastSignInTime,
    required Map<String, dynamic> preferences,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
