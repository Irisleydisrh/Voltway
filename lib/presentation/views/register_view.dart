import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/presentation/viewmodels/auth_viewmodel.dart';
import 'package:email_validator/email_validator.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  double _passwordStrength = 0;
  String _passwordStrengthText = '';
  Color _passwordStrengthColor = Colors.red;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_acceptedTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debe aceptar los términos y condiciones')),
        );
        return;
      }
      context.read<AuthViewModel>().add(
        AuthEvent.signUpRequested(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        ),
      );
    }
  }

  void _updatePasswordStrength(String password) {
    int strength = 0;
    String text = '';
    Color color = Colors.red;

    if (password.length >= 8) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[a-z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;

    switch (strength) {
      case 0:
        text = 'Muy débil';
        color = Colors.red;
        break;
      case 1:
      case 2:
        text = 'Débil';
        color = Colors.orange;
        break;
      case 3:
        text = 'Media';
        color = Colors.yellow;
        break;
      case 4:
        text = 'Fuerte';
        color = Colors.lightGreen;
        break;
      case 5:
        text = 'Muy fuerte';
        color = Colors.green;
        break;
    }

    setState(() {
      _passwordStrength = strength / 5;
      _passwordStrengthText = text;
      _passwordStrengthColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return BlocListener<AuthViewModel, AuthState>(
      listener: (context, state) {
        state.whenOrNull(
          authenticated: (user) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          error: (failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Error al crear cuenta'),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          },
        );
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/UI/FONDO Registrarse.png',
                fit: BoxFit.cover,
              ),
            ),
            // Black overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.4),
                      Colors.black.withValues(alpha: 0.9),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      // Logo
                      Container(
                        height: 60,
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/images/UI/voltway_logo.png',
                          height: 44,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.electric_bolt_rounded, color: theme.primaryColor, size: 28),
                              const SizedBox(width: 8),
                              Text('Voltway', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      // Formulario de registro
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Crea tu cuenta',
                                style: GoogleFonts.outfit(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Únete a la red de carga más grande',
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: Colors.white60,
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Nombre y apellidos
                              _buildTextField(
                                controller: _nameController,
                                label: 'Nombre completo',
                                icon: Icons.person_outline,
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Requerido';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              // Correo electrónico
                              _buildTextField(
                                controller: _emailController,
                                label: 'Correo electrónico',
                                icon: Icons.email_outlined,
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Requerido';
                                  if (!EmailValidator.validate(value)) return 'Correo inválido';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              // Teléfono
                              _buildTextField(
                                controller: _phoneController,
                                label: 'Teléfono',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Requerido';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              // Contraseña
                              _buildTextField(
                                controller: _passwordController,
                                label: 'Contraseña',
                                icon: Icons.lock_outline,
                                isPassword: true,
                                onChanged: _updatePasswordStrength,
                                validator: (val) => (val == null || val.length < 6) ? 'Mínimo 6 caracteres' : null,
                              ),
                              const SizedBox(height: 8),
                              // Indicador de fortaleza
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: _passwordStrength,
                                      backgroundColor: Colors.white10,
                                      valueColor: AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
                                      minHeight: 4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Seguridad: $_passwordStrengthText',
                                    style: TextStyle(
                                      color: _passwordStrengthColor.withValues(alpha: 0.8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              // Acepto los términos y condiciones
                              Theme(
                                data: theme.copyWith(unselectedWidgetColor: Colors.white30),
                                child: CheckboxListTile(
                                  title: Text(
                                    'Acepto los términos y condiciones',
                                    style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
                                  ),
                                  value: _acceptedTerms,
                                  onChanged: (value) => setState(() => _acceptedTerms = value ?? false),
                                  controlAffinity: ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: theme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Botón de registro
                              BlocBuilder<AuthViewModel, AuthState>(
                                builder: (context, state) {
                                  final isLoading = state.status == AuthStatus.loading;
                                  return SizedBox(
                                    width: double.infinity,
                                    height: 58,
                                    child: ElevatedButton(
                                      onPressed: isLoading ? null : _handleRegister,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF69B136), // Voltway Green
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: isLoading
                                          ? const SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                            )
                                          : Text(
                                              'CREAR CUENTA',
                                              style: GoogleFonts.outfit(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 24),
                              // Link para iniciar sesión
                              Center(
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Text.rich(
                                    TextSpan(
                                      text: '¿Ya tienes una cuenta? ',
                                      style: const TextStyle(color: Colors.white60),
                                      children: [
                                        TextSpan(
                                          text: 'Inicia sesión',
                                          style: TextStyle(
                                            color: theme.primaryColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      obscureText: isPassword && (controller == _passwordController ? _obscurePassword : _obscureConfirmPassword),
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white60, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        floatingLabelStyle: TextStyle(color: theme.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(
            controller == _passwordController
                ? (_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined)
                : (_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            color: Colors.white60,
            size: 20,
          ),
          onPressed: () {
            setState(() {
              if (controller == _passwordController) {
                _obscurePassword = !_obscurePassword;
              } else {
                _obscureConfirmPassword = !_obscureConfirmPassword;
              }
            });
          },
        ) : null,
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
