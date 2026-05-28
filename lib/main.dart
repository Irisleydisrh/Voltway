import 'package:flutter/material.dart';
import 'package:voltway/presentation/app.dart';
import 'package:voltway/injection_container.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:voltway/core/error/error_handler.dart';
import 'package:voltway/data/migrations/database_migration.dart';

/// Punto de entrada principal de la aplicación Voltway.
/// Realiza la inicialización de widgets, variables de entorno,
/// migraciones de base de datos y el contenedor de inyección de dependencias.
void main() async {
  // Asegura que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar manejador global de errores
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    ErrorHandler.logError(
        details.exception, details.stack ?? StackTrace.current);
  };

  // Intenta cargar las variables de configuración desde el archivo .env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint(
        'No se encontró el archivo .env, usando valores predeterminados');
  }

  // Inicializar base de datos y ejecutar migraciones automáticamente
  // Esto asegura que las tablas se creen si no existen, o se recreen si fueron borradas
  try {
    await DatabaseMigration().initialize();
    debugPrint('✓ Base de datos migrada correctamente');
  } catch (e) {
    debugPrint('⚠ Error en migración de base de datos: $e');
    // Continuamos aunque haya error en la migración
    // La app funcionará con datos en memoria si no hay BD
  }

  // Configura el sistema de inyección de dependencias (GetIt) para toda la app
  await configureDependencies();

  // Inicia la aplicación cargando el widget raíz App
  runApp(const App());
}
