import 'package:get_it/get_it.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:voltway/presentation/viewmodels/auth_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voltway/data/datasources/postgres_datasource.dart';

import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/user_repository.dart';
import 'package:voltway/domain/repositories/vehicle_repository.dart';
import 'package:voltway/domain/repositories/reservation_repository.dart';
import 'package:voltway/domain/repositories/station_repository.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';
import 'package:voltway/domain/repositories/notification_repository.dart';
import 'package:voltway/data/repositories/auth_repository_impl.dart';
import 'package:voltway/data/repositories/user_repository_impl.dart';
import 'package:voltway/data/repositories/vehicle_repository_impl.dart';

import 'package:voltway/data/repositories/reservation_repository_impl.dart';
import 'package:voltway/data/repositories/station_repository_impl.dart';
import 'package:voltway/data/repositories/profile_repository_impl.dart';
import 'package:voltway/data/repositories/notification_repository_impl.dart';
import 'package:voltway/domain/usecases/profile/get_profile.dart';
import 'package:voltway/domain/usecases/profile/update_profile.dart';
import 'package:voltway/domain/services/performance_service.dart';
import 'package:voltway/domain/services/security_service.dart';
import 'package:voltway/domain/services/accessibility_service.dart';
import 'package:voltway/domain/services/monitoring_service.dart';
import 'package:voltway/domain/services/cache_service.dart';
import 'package:voltway/presentation/viewmodels/charging_history_viewmodel.dart';
import 'package:voltway/presentation/viewmodels/profile_viewmodel.dart'
    as profile_bloc;

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // PostgreSQL
  getIt.registerSingleton<PostgresDatasource>(PostgresDatasource());

  getIt.registerSingleton<FlutterLocalNotificationsPlugin>(
      FlutterLocalNotificationsPlugin());
  getIt.registerSingleton<GoogleSignIn>(GoogleSignIn());

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
    ),
  );

  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerSingleton<VehicleRepository>(
    VehicleRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
    ),
  );

  getIt.registerLazySingleton<ReservationRepository>(
    () => ReservationRepositoryImpl(datasource: getIt<PostgresDatasource>()),
  );

  getIt.registerSingleton<StationRepository>(
    StationRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
    ),
  );

  getIt.registerSingleton<ProfileRepository>(
    ProfileRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerSingleton<NotificationRepository>(
    NotificationRepositoryImpl(
      datasource: getIt<PostgresDatasource>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  // Services
  getIt.registerSingleton<PerformanceService>(PerformanceService());
  getIt.registerSingleton<SecurityService>(SecurityService());
  getIt.registerSingleton<AccessibilityService>(AccessibilityService());
  getIt.registerSingleton<MonitoringService>(MonitoringService());
  getIt.registerSingleton<CacheService>(CacheService());

  // Use Cases
  getIt.registerSingleton<GetProfile>(GetProfile(getIt<ProfileRepository>()));
  getIt.registerSingleton<UpdateProfile>(
      UpdateProfile(getIt<ProfileRepository>()));

  // Blocs
  getIt.registerSingleton<AuthViewModel>(
    AuthViewModel(authRepository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<profile_bloc.ProfileViewModel>(
    profile_bloc.ProfileViewModel(
      profileRepository: getIt<ProfileRepository>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerSingleton<ChargingHistoryViewModel>(
    ChargingHistoryViewModel(),
  );

  // Inicializar servicios
  getIt<PerformanceService>().initialize();
  getIt<SecurityService>().performSecurityCheck();
  getIt<MonitoringService>().initialize();
  getIt<CacheService>().initialize();
}

@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  /*
  @singleton
  FirebaseAuth get auth => FirebaseAuth.instance;

  @singleton
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  @singleton
  FirebaseStorage get storage => FirebaseStorage.instance;
  */

  @singleton
  GoogleSignIn get googleSignIn => GoogleSignIn();

  @singleton
  ChargingHistoryViewModel get chargingHistoryViewModel =>
      ChargingHistoryViewModel();
}
