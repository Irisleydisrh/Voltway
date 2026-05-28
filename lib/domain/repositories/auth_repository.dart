import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/user.dart';
import 'package:voltway/domain/failures/auth_failure.dart';

/// Interfaz que define las operaciones de autenticación disponibles en la aplicación.
///
/// Esta interfaz sigue el principio de responsabilidad única (SRP) al enfocarse
/// exclusivamente en operaciones relacionadas con la autenticación.
///
/// Implementa el patrón Repository para abstraer la fuente de datos y
/// utiliza Either para un manejo seguro de errores.
abstract class AuthRepository {
  /// Autentica un usuario usando email y contraseña.
  ///
  /// Retorna:
  /// - Right(User) si la autenticación es exitosa
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, User>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registra un nuevo usuario con email y contraseña.
  ///
  /// Retorna:
  /// - Right(User) si el registro es exitoso
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, User>> signUp(
    String email,
    String password,
    String name,
  );

  /// Cierra la sesión del usuario actual.
  ///
  /// Retorna:
  /// - Right(void) si el cierre de sesión es exitoso
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, void>> signOut();

  /// Verifica si hay un usuario con sesión activa.
  Future<bool> isUserLoggedIn();

  /// Observa los cambios en el estado de autenticación.
  Stream<User?> watchAuthState();

  /// Actualiza el perfil del usuario.
  ///
  /// Retorna:
  /// - Right(void) si la actualización es exitosa
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, void>> updateProfile({
    required String displayName,
    String? photoURL,
  });

  /// Solicita un restablecimiento de contraseña.
  ///
  /// Retorna:
  /// - Right(void) si la solicitud es exitosa
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, void>> resetPassword(String email);

  /// Actualiza las preferencias del usuario.
  ///
  /// Retorna:
  /// - Right(void) si la actualización es exitosa
  /// - Left(AuthFailure) si ocurre algún error
  Future<Either<AuthFailure, void>> updateUserPreferences(
      Map<String, dynamic> preferences);

  /// Libera los recursos utilizados por el repositorio.
  Future<void> dispose();

  Stream<User?> get authStateChanges;

  /// Retorna el usuario actual o null si no hay sesión.
  Future<User?> getCurrentUser();
}
