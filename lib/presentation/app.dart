import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/core/localization/app_localizations.dart';
import 'package:voltway/presentation/viewmodels/auth_viewmodel.dart';
import 'package:voltway/presentation/viewmodels/language_viewmodel.dart';
import 'package:voltway/presentation/views/welcome_view.dart';
import 'package:voltway/presentation/views/dashboard_view.dart';
import 'package:voltway/presentation/viewmodels/theme_viewmodel.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/presentation/views/settings_view.dart';
import 'package:voltway/presentation/views/profile_view.dart';
import 'package:voltway/presentation/views/profile_edit_view.dart';
import 'package:voltway/presentation/views/vehicle_view.dart';
import 'package:voltway/presentation/views/payment_methods_view.dart';
import 'package:voltway/presentation/views/charging_history_view.dart';
import 'package:voltway/presentation/views/faq_view.dart';
import 'package:voltway/presentation/views/help_support_view.dart';
import 'package:voltway/presentation/views/login_view.dart';

/// [App] — Widget raíz de la aplicación Voltway.
///
/// Configura:
/// - [MultiBlocProvider] con AuthViewModel, ThemeBloc y LanguageViewModel
/// - Delegados de localización para los 7 idiomas soportados
/// - Routing (rutas nombradas y deep links)
/// - Tema claro/oscuro
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Gestión de autenticación (login, logout, registro)
        BlocProvider<AuthViewModel>(
          create: (context) =>
              getIt<AuthViewModel>()..add(const AuthEvent.checkRequested()),
        ),
        // Gestión del tema claro/oscuro
        BlocProvider<ThemeBloc>(
          create: (context) => ThemeBloc()..add(const LoadTheme()),
        ),
        // Gestión del idioma seleccionado (persiste en SharedPreferences)
        BlocProvider<LanguageViewModel>(
          create: (context) => getIt<LanguageViewModel>(),
        ),
      ],
      // Escuchar cambios de tema para reconstruir MaterialApp
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          // Escuchar cambios de idioma para reconstruir MaterialApp con el nuevo locale
          return BlocBuilder<LanguageViewModel, Locale>(
            builder: (context, locale) {
              return MaterialApp(
                title: 'Voltway',
                debugShowCheckedModeBanner: false,

                // ── Localización ──────────────────────────────────────────
                /// Locale activo (se actualiza automáticamente desde LanguageViewModel)
                locale: locale,

                /// Delegados para activar las traducciones en Material, Cupertino e intl
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],

                /// Idiomas que la app soporta
                supportedLocales: const [
                  Locale('es'), // Español
                  Locale('en'), // Inglés
                  Locale('fr'), // Francés
                  Locale('it'), // Italiano
                  Locale('pt'), // Portugués
                  Locale('zh'), // Chino
                  Locale('ko'), // Coreano
                ],

                // ── Temas ────────────────────────────────────────────────
                // Voltway usa un sistema de temas dinámico que soporta Claro, Oscuro y Sistema.
                theme: AppTheme.getTheme(themeState.themeMode),
                darkTheme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: AppTheme.primaryGreen,
                    brightness: Brightness.dark,
                    surface: AppTheme.darkBackground,
                  ),
                  scaffoldBackgroundColor: AppTheme.darkBackground,
                  useMaterial3: true,
                  // Se estandariza el uso de la fuente 'Outfit' para un look premium
                  textTheme:
                      GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
                ),

                // ── Pantalla inicial basada en estado de autenticación ───
                home: BlocBuilder<AuthViewModel, AuthState>(
                  builder: (context, state) {
                    return state.when(
                      initial: () => const WelcomeView(),
                      loading: () => const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      ),
                      authenticated: (_) => const DashboardScreen(),
                      unauthenticated: () => const WelcomeView(),
                      error: (_) => const WelcomeView(),
                    );
                  },
                ),

                // ── Rutas nombradas ──────────────────────────────────────
                onGenerateRoute: (settings) {
                  switch (settings.name) {
                    case '/perfil':
                      return MaterialPageRoute(
                          builder: (_) => const ProfileScreen());
                    case '/perfil/editar':
                      return MaterialPageRoute(
                          builder: (_) => const ProfileEditScreen());
                    case '/perfil/vehiculos':
                      return MaterialPageRoute(
                          builder: (_) => const VehicleScreen());
                    case '/perfil/metodos-pago':
                      return MaterialPageRoute(
                          builder: (_) => const PaymentMethodsScreen());
                    case '/perfil/historial':
                    case '/historial':
                      return MaterialPageRoute(
                          builder: (_) => const ChargingHistoryScreen());
                    case '/perfil/faq':
                      return MaterialPageRoute(
                          builder: (_) => const FAQScreen());
                    case '/perfil/soporte':
                      return MaterialPageRoute(
                          builder: (_) => const HelpSupportScreen());
                    case '/ajustes':
                      return MaterialPageRoute(
                          builder: (_) => const SettingsScreen());
                    case '/login':
                      return MaterialPageRoute(builder: (_) => const LoginView());
                    case '/':
                      return MaterialPageRoute(
                        builder: (_) => BlocBuilder<AuthViewModel, AuthState>(
                          builder: (context, state) {
                            return state.maybeWhen(
                              authenticated: (_) => const DashboardScreen(),
                              orElse: () => const WelcomeView(),
                            );
                          },
                        ),
                      );
                    default:
                      return MaterialPageRoute(
                          builder: (_) => const WelcomeView());
                  }
                },
                routes: {
                  '/': (context) => BlocBuilder<AuthViewModel, AuthState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            authenticated: (_) => const DashboardScreen(),
                            orElse: () => const WelcomeView(),
                          );
                        },
                      ),
                  '/login': (context) => const LoginView(),
                  '/perfil': (context) => const ProfileScreen(),
                  '/perfil/editar': (context) => const ProfileEditScreen(),
                  '/perfil/vehiculos': (context) => const VehicleScreen(),
                  '/perfil/metodos-pago': (context) =>
                      const PaymentMethodsScreen(),
                  '/historial': (context) => const ChargingHistoryScreen(),
                  '/perfil/historial': (context) =>
                      const ChargingHistoryScreen(),
                  '/perfil/faq': (context) => const FAQScreen(),
                  '/perfil/soporte': (context) => const HelpSupportScreen(),
                  '/ajustes': (context) => const SettingsScreen(),
                },
              );
            },
          );
        },
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voltway'),
        centerTitle: true,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Bienvenido a Voltway',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'La aplicación de gestión de estaciones de carga\npara vehículos eléctricos',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
