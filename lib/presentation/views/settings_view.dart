import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/presentation/shared/widgets/loading_overlay.dart';
import 'package:voltway/presentation/viewmodels/theme_viewmodel.dart';
import 'package:voltway/presentation/viewmodels/language_viewmodel.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';

/// [SettingsScreen] — Pantalla de configuración avanzada de Voltway.
///
/// Implementa un diseño oscuro unificado con efectos glassmorphism.
/// Permite gestionar notificaciones, idiomas, temas y seguridad de la cuenta.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Carga la configuración actual del perfil del usuario.
  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final profileResult = await getIt<ProfileRepository>().getProfile();
      profileResult.fold(
        (failure) => null,
        (profile) {
          setState(() {
            _notificationsEnabled = profile.chargingNotifications;
          });
        },
      );
    } catch (e) {
      _showError('Error al cargar la configuración');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Guarda los cambios en la configuración de notificaciones.
  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    try {
      await getIt<ProfileRepository>().updateNotificationSettings(
        chargingNotifications: _notificationsEnabled,
        promotions: false,
        stationUpdates: true,
      );
    } catch (e) {
      _showError('Error al guardar la configuración');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _signOut() async {
    try {
      await getIt<AuthRepository>().signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      _showError('Error al cerrar sesión');
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Eliminar Cuenta', 
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text('¿Confirmas que deseas eliminar tu cuenta permanentemente?',
            style: GoogleFonts.outfit(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: GoogleFonts.outfit(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text('Eliminar', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final profileResult = await getIt<ProfileRepository>().getProfile();
      await profileResult.fold(
        (failure) async => _showError('No se encontró el perfil'),
        (profile) async {
          await getIt<ProfileRepository>().deleteProfile(profile.id);
          await getIt<AuthRepository>().signOut();
          if (mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
          }
        },
      );
    } catch (e) {
      _showError('Error crítico al eliminar la cuenta');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeBloc()..add(const LoadTheme()),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return Stack(
            children: [
              Scaffold(
                backgroundColor: AppTheme.darkBackground,
                appBar: AppBar(
                  backgroundColor: AppTheme.darkBackground,
                  elevation: 0,
                  centerTitle: true,
                  title: Text(
                    'Ajustes',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  iconTheme: const IconThemeData(color: Colors.white),
                ),
                body: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _buildSectionHeader('Preferencia de usuario'),
                    
                    // Notificaciones
                    _buildNotificationToggle(),
                    
                    const SizedBox(height: 16),
                    _buildSectionHeader('Personalización'),
                    
                    // Selector de Idioma
                    _buildLanguageSelector(),
                    
                    // Tema
                    _buildThemeSelector(context, themeState),
                    
                    const SizedBox(height: 16),
                    _buildSectionHeader('Legal y Soporte'),
                    
                    // Enlaces de soporte
                    _buildSupportLinks(),
                    
                    const SizedBox(height: 16),
                    _buildSectionHeader('Cuenta y Privacidad'),
                    
                    // Acciones de cuenta
                    _buildAccountActions(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              if (_isLoading) const LoadingOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white38,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNotificationToggle() {
    return _buildSettingItem(
      child: SwitchListTile(
        title: Text('Notificaciones Push', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15)),
        subtitle: Text('Estado de carga y actualizaciones', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
        activeThumbColor: AppTheme.primaryGreen,
        value: _notificationsEnabled,
        onChanged: (val) {
          setState(() => _notificationsEnabled = val);
          _saveSettings();
        },
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return _buildSettingItem(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language_rounded, color: AppTheme.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text('Idioma de la Aplicación', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          BlocBuilder<LanguageViewModel, Locale>(
            builder: (context, currentLocale) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LanguageViewModel.supportedLanguages.map((lang) {
                  final isSelected = lang['code'] == currentLocale.languageCode;
                  return GestureDetector(
                    onTap: () => context.read<LanguageViewModel>().changeLanguage(lang['code']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryGreen : Colors.white.withValues(alpha: 0.08),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(lang['flag']!, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(lang['name']!, style: GoogleFonts.outfit(fontSize: 12, color: isSelected ? AppTheme.primaryGreen : Colors.white70)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context, ThemeState themeState) {
    return _buildSettingItem(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.dark_mode_rounded, color: AppTheme.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text('Tema Visual', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<AppThemeMode>(
                value: themeState.themeMode,
                dropdownColor: AppTheme.surfaceColor,
                isExpanded: true,
                items: [
                  _buildThemeOption(AppThemeMode.light, 'Modo Claro', Icons.light_mode_outlined),
                  _buildThemeOption(AppThemeMode.dark, 'Modo Oscuro', Icons.dark_mode_outlined),
                  _buildThemeOption(AppThemeMode.system, 'Sistema', Icons.settings_suggest_outlined),
                ],
                onChanged: (val) {
                  if (val != null) context.read<ThemeBloc>().add(ChangeTheme(val));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  DropdownMenuItem<AppThemeMode> _buildThemeOption(AppThemeMode mode, String label, IconData icon) {
    return DropdownMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.white70),
          const SizedBox(width: 10),
          Text(label, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSupportLinks() {
    return _buildSettingItem(
      child: Column(
        children: [
          _buildLinkTile(Icons.help_center_outlined, 'Centro de Ayuda', 'https://phase.com/help'),
          _divider(),
          _buildLinkTile(Icons.privacy_tip_outlined, 'Política de Privacidad', 'https://phase.com/privacy'),
          _divider(),
          _buildLinkTile(Icons.gavel_outlined, 'Términos de Servicio', 'https://phase.com/terms'),
        ],
      ),
    );
  }

  Widget _buildAccountActions() {
    return _buildSettingItem(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.white70),
            title: Text('Cerrar Sesión', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 15)),
            onTap: _signOut,
          ),
          _divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
            title: Text('Eliminar Cuenta', style: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold)),
            onTap: _deleteAccount,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({required Widget child, EdgeInsets? padding}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
    );
  }

  Widget _buildLinkTile(IconData icon, String title, String url) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryGreen, size: 20),
      title: Text(title, style: GoogleFonts.outfit(color: Colors.white, fontSize: 14)),
      trailing: const Icon(Icons.open_in_new_rounded, color: Colors.white12, size: 16),
      onTap: () => launchUrl(Uri.parse(url)),
    );
  }

  Widget _divider() => Divider(height: 1, color: Colors.white.withValues(alpha: 0.05), indent: 16, endIndent: 16);
}
