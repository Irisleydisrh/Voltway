import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [LanguageViewModel] — Cubit que gestiona el idioma seleccionado por el usuario.
///
/// Persiste la preferencia de idioma en [SharedPreferences] para que se mantenga
/// incluso después de cerrar la aplicación. Notifica a [MaterialApp] cuando el
/// locale cambia para que toda la interfaz se actualice automáticamente.
class LanguageViewModel extends Cubit<Locale> {
  /// Clave usada para guardar el código de idioma en SharedPreferences.
  static const String _languageKey = 'selected_language';

  /// Idioma por defecto si no hay ninguno guardado.
  static const Locale _defaultLocale = Locale('es');

  LanguageViewModel() : super(_defaultLocale) {
    _loadSavedLanguage();
  }

  /// Lista de idiomas soportados por la aplicación.
  ///
  /// Cada entrada contiene:
  /// - [code]: código de idioma ISO 639-1
  /// - [name]: nombre nativo del idioma
  /// - [flag]: emoji de la bandera representativa
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
    {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
    {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
    {'code': 'it', 'name': 'Italiano', 'flag': '🇮🇹'},
    {'code': 'pt', 'name': 'Português', 'flag': '🇧🇷'},
    {'code': 'zh', 'name': '中文', 'flag': '🇨🇳'},
    {'code': 'ko', 'name': '한국어', 'flag': '🇰🇷'},
  ];

  /// Carga el idioma guardado en SharedPreferences al iniciar la app.
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_languageKey);
      if (savedCode != null) {
        emit(Locale(savedCode));
      }
    } catch (_) {
      // Si falla, se usa el idioma por defecto (español)
    }
  }

  /// Cambia el idioma activo de la aplicación y lo persiste.
  ///
  /// [languageCode] debe ser un código ISO 639-1 válido de [supportedLanguages].
  Future<void> changeLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, languageCode);
      emit(Locale(languageCode));
    } catch (_) {
      // En caso de error al guardar, igual se cambia el idioma en memoria
      emit(Locale(languageCode));
    }
  }

  /// Devuelve el código del idioma actualmente seleccionado.
  String get currentLanguageCode => state.languageCode;

  /// Devuelve los datos del idioma actual desde [supportedLanguages].
  Map<String, String>? get currentLanguageData {
    try {
      return supportedLanguages.firstWhere(
        (lang) => lang['code'] == state.languageCode,
      );
    } catch (_) {
      return supportedLanguages.first;
    }
  }
}
