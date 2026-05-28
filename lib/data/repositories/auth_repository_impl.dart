import 'dart:async';
import 'dart:convert';
import 'package:bcrypt/bcrypt.dart';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voltway/domain/entities/user.dart' as domain;
import 'package:voltway/domain/failures/auth_failure.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import '../datasources/postgres_datasource.dart';

/// [AuthRepositoryImpl] — Implementación del repositorio de autenticación.
///
/// Usa [PostgresDatasource] para autenticar usuarios contra la tabla `users`
/// de la base de datos.
///
/// Implementa el contrato definido en [AuthRepository].
/// Emite eventos de cambio de estado a través de [_authController].
class AuthRepositoryImpl implements AuthRepository {
  static const String _currentUserKey = 'auth_current_user';

  final PostgresDatasource _datasource;
  final StreamController<domain.User?> _authController =
      StreamController<domain.User?>.broadcast();
  domain.User? _currentUser;
  bool _sessionLoaded = false;

  AuthRepositoryImpl({
    required PostgresDatasource datasource,
    // TODO: Add supabase and googleSignIn parameters if needed
  }) : _datasource = datasource;

  domain.User _mapUser(Map<String, dynamic> data) {
    final createdAtValue = data['created_at'];
    return domain.User(
      id: data['id'].toString(),
      email: data['email'] as String,
      displayName: data['name'] as String?,
      photoURL: data['avatar_url'] as String?,
      phoneNumber: data['phone'] as String?,
      emailVerified: (data['email_verified'] as bool?) ?? false,
      phoneVerified: false,
      createdAt: createdAtValue is DateTime
          ? createdAtValue
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ??
              DateTime.now(),
      lastSignInTime: DateTime.now(),
      preferences: const {},
    );
  }

  Future<void> _persistCurrentUser(domain.User? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user == null) {
      await prefs.remove(_currentUserKey);
      return;
    }
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  Map<String, dynamic>? _decodeStoredUser(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureSessionLoaded() async {
    if (_sessionLoaded) return;
    _sessionLoaded = true;

    final prefs = await SharedPreferences.getInstance();
    final rawUser = prefs.getString(_currentUserKey);
    if (rawUser == null || rawUser.isEmpty) return;

    final decoded = _decodeStoredUser(rawUser);
    if (decoded == null) {
      await prefs.remove(_currentUserKey);
      return;
    }

    _currentUser = domain.User.fromJson(decoded);
  }

  /// Consulta SQL directa a la base de datos para autenticar al usuario.
  /// Devuelve [AuthFailure.invalidCredentials] si no hay coincidencia.
  @override
  Future<Either<AuthFailure, domain.User>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final results = await _datasource.query(
        'SELECT * FROM users WHERE email = @email',
        substitutionValues: {'email': email},
      );

      if (results.isEmpty) {
        return Left(AuthFailure.invalidCredentials());
      }

      final data = results.first.toColumnMap();
      final storedHash = data['password_hash'] as String;

      // Verify password against stored hash
      if (!BCrypt.checkpw(password, storedHash)) {
        return Left(AuthFailure.invalidCredentials());
      }
      final user = _mapUser(data);

      _currentUser = user;
      await _persistCurrentUser(user);
      _authController.add(user);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure.serverError(e.toString()));
    }
  }

  /// Registra un nuevo usuario en la base de datos.
  /// Devuelve el [domain.User] creado en caso de éxito.
  @override
  Future<Either<AuthFailure, domain.User>> signUp(
    String email,
    String password,
    String name,
  ) async {
    try {
      // Hash the password before storing
      final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

      final results = await _datasource.query(
        '''
        INSERT INTO users (email, password_hash, name)
        VALUES (@email, @password_hash, @name)
        RETURNING *
        ''',
        substitutionValues: {
          'email': email,
          'password_hash': hashedPassword,
          'name': name,
        },
      );

      final data = results.first.toColumnMap();
      final user = _mapUser(data);

      _currentUser = user;
      await _persistCurrentUser(user);
      _authController.add(user);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> signOut() async {
    _currentUser = null;
    await _persistCurrentUser(null);
    _authController.add(null);
    return const Right(null);
  }

  @override
  Future<bool> isUserLoggedIn() async {
    await _ensureSessionLoaded();
    return _currentUser != null;
  }

  @override
  Stream<domain.User?> watchAuthState() {
    return _authController.stream;
  }

  @override
  Stream<domain.User?> get authStateChanges => watchAuthState();

  @override
  Future<Either<AuthFailure, void>> updateProfile({
    required String displayName,
    String? photoURL,
  }) async {
    if (_currentUser == null) {
      return Left(AuthFailure.serverError('No user signed in'));
    }
    try {
      await _datasource.query(
        'UPDATE users SET name = @name, avatar_url = @avatar WHERE id = @id',
        substitutionValues: {
          'name': displayName,
          'avatar': photoURL,
          'id': _currentUser!.id,
        },
      );
      _currentUser = _currentUser!.copyWith(
        displayName: displayName,
        photoURL: photoURL,
      );
      await _persistCurrentUser(_currentUser);
      _authController.add(_currentUser);
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> resetPassword(String email) async {
    return const Right(null);
  }

  @override
  Future<Either<AuthFailure, void>> updateUserPreferences(
      Map<String, dynamic> preferences) async {
    return const Right(null);
  }

  @override
  Future<domain.User?> getCurrentUser() async {
    await _ensureSessionLoaded();
    return _currentUser;
  }

  @override
  Future<void> dispose() async {
    await _authController.close();
  }
}
