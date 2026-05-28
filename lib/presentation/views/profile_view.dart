import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voltway/presentation/viewmodels/auth_viewmodel.dart';
import 'package:voltway/presentation/viewmodels/profile_viewmodel.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/core/constants/app_theme.dart';

/// [ProfileScreen] — Pantalla de perfil del usuario.
///
/// Muestra la información del usuario (nombre, correo, foto) y el menú
/// de navegación hacia vehículos, historial, métodos de pago, ajustes, etc.
/// Usa el mismo sistema de diseño oscuro premium que el login/registro:
/// glassmorphism, fuente Outfit, colores Voltway verde/azul sobre fondo oscuro.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _editProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Editar Perfil',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(
                  _nameController, 'Nombre', Icons.person_outline),
              const SizedBox(height: 16),
              _buildDialogField(
                  _emailController, 'Correo electrónico', Icons.email_outlined),
              const SizedBox(height: 16),
              _buildDialogField(
                  _phoneController, 'Teléfono', Icons.phone_outlined,
                  type: TextInputType.phone),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar',
                style: GoogleFonts.outfit(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState?.validate() ?? false) {
                context.read<ProfileViewModel>().add(
                      UpdateProfile(
                        name: _nameController.text,
                        email: _emailController.text,
                        phone: _phoneController.text,
                      ),
                    );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Guardar',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// Campo de texto oscuro para los diálogos del perfil.
  Widget _buildDialogField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? type,
  }) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white60, size: 18),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.warning_rounded, color: Colors.red, size: 24),
            const SizedBox(width: 8),
            Text('Eliminar Cuenta',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold, color: Colors.red)),
          ],
        ),
        content: Text(
          '¿Estás seguro? Esta acción eliminará permanentemente todos tus datos, historial y vehículos.',
          style: GoogleFonts.outfit(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar',
                style: GoogleFonts.outfit(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ProfileViewModel>().add(const DeleteAccount());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Eliminar',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Cerrar Sesión',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text('¿Estás seguro de que deseas cerrar sesión?',
            style: GoogleFonts.outfit(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar',
                style: GoogleFonts.outfit(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context
                  .read<AuthViewModel>()
                  .add(const AuthEvent.signOutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Cerrar Sesión',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        context.read<ProfileViewModel>().add(UpdateProfileImage(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error al seleccionar imagen: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProfileViewModel>()..add(const LoadProfile()),
      child: BlocConsumer<ProfileViewModel, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded) {
            _nameController.text = state.profile.name;
            _emailController.text = state.profile.email;
            _phoneController.text = state.profile.phone;
          } else if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Perfil actualizado correctamente'),
                  backgroundColor: Colors.green),
            );
            context.read<ProfileViewModel>().add(const LoadProfile());
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.red),
            );
          } else if (state is ProfileDeleted) {
            Navigator.of(context)
                .pushNamedAndRemoveUntil('/', (route) => false);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                // ── Encabezado del perfil ─────────────────────────────
                _buildProfileHeader(state),
                const SizedBox(height: 24),

                // ── Sección: Mi Cuenta ────────────────────────────────
                _buildSectionLabel('Mi Cuenta'),
                const SizedBox(height: 8),
                _buildMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Editar perfil',
                    onTap: _editProfile),
                _buildMenuItem(
                    icon: Icons.directions_car_rounded,
                    title: 'Mis vehículos',
                    onTap: () =>
                        Navigator.pushNamed(context, '/perfil/vehiculos')),
                _buildMenuItem(
                    icon: Icons.payment_rounded,
                    title: 'Métodos de pago',
                    onTap: () =>
                        Navigator.pushNamed(context, '/perfil/metodos-pago')),
                _buildMenuItem(
                    icon: Icons.history_rounded,
                    title: 'Historial de cargas',
                    onTap: () =>
                        Navigator.pushNamed(context, '/perfil/historial')),

                const SizedBox(height: 16),
                // ── Sección: Soporte ──────────────────────────────────
                _buildSectionLabel('Soporte'),
                const SizedBox(height: 8),
                _buildMenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Preguntas frecuentes',
                    onTap: () => Navigator.pushNamed(context, '/perfil/faq')),
                _buildMenuItem(
                    icon: Icons.support_agent_rounded,
                    title: 'Soporte técnico',
                    onTap: () =>
                        Navigator.pushNamed(context, '/perfil/soporte')),
                _buildMenuItem(
                    icon: Icons.settings_rounded,
                    title: 'Ajustes',
                    onTap: () => Navigator.pushNamed(context, '/ajustes')),

                const SizedBox(height: 16),
                // ── Sección: Sesión ───────────────────────────────────
                _buildSectionLabel('Sesión'),
                const SizedBox(height: 8),
                _buildMenuItem(
                    icon: Icons.logout_rounded,
                    title: 'Cerrar sesión',
                    onTap: () => _showLogoutDialog(context),
                    isDestructive: true),
                _buildMenuItem(
                    icon: Icons.delete_forever_rounded,
                    title: 'Eliminar cuenta',
                    onTap: () => _showDeleteAccountDialog(context),
                    isDestructive: true),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Etiqueta de sección en mayúsculas y color tenue.
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white38,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  /// Tarjeta glassmorphism con avatar, nombre y correo del usuario.
  Widget _buildProfileHeader(ProfileState state) {
    String name = 'Usuario';
    String email = 'usuario@ejemplo.com';
    String? imageUrl;
    final bool isLoading = state is ProfileLoading;

    if (state is ProfileLoaded) {
      name = state.profile.name;
      email = state.profile.email;
      imageUrl = state.profile.imageUrl;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: isLoading ? null : _pickImage,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
                  backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                      ? NetworkImage(imageUrl)
                      : null,
                  child: (imageUrl == null || imageUrl.isEmpty)
                      ? const Icon(Icons.person_rounded,
                          size: 36, color: AppTheme.primaryGreen)
                      : null,
                ),
                if (isLoading)
                  const Positioned.fill(
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppTheme.primaryGreen),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: AppTheme.primaryGreen, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_rounded,
                        color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Datos del usuario
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Text(email,
                    style: GoogleFonts.outfit(
                        fontSize: 13, color: Colors.white60)),
              ],
            ),
          ),
          IconButton(
            onPressed: _editProfile,
            icon: const Icon(Icons.edit_outlined,
                color: AppTheme.primaryGreen, size: 20),
          ),
        ],
      ),
    );
  }

  /// Ítem de menú con ícono, texto y flecha, con estilo glassmorphism.
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red.shade300 : Colors.white;
    final iconColor =
        isDestructive ? Colors.red.shade300 : AppTheme.primaryGreen;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDestructive
              ? Colors.red.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.outfit(
            color: color,
            fontSize: 15,
            fontWeight: isDestructive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing:
            Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      ),
    );
  }
}
