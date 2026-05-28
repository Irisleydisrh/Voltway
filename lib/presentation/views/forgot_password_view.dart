import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/injection_container.dart';
import 'package:voltway/presentation/views/password_reset_confirmation_view.dart';

/// [ForgotPasswordScreen] — Pantalla para recuperar la contraseña.
///
/// Permite al usuario ingresar su correo para recibir un enlace de restablecimiento.
/// Sigue el diseño premium de la app: fondo inmersivo, tarjeta glassmorphism y fuente Outfit.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _authRepository = getIt<AuthRepository>();
  bool _isLoading = false;
  int _attempts = 0;
  DateTime? _lastAttempt;
  String? _captchaText;
  String _userCaptcha = '';
  bool _showCaptcha = false;

  @override
  void initState() {
    super.initState();
    _generateCaptcha();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _generateCaptcha() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = StringBuffer();
    for (var i = 0; i < 6; i++) {
      random.write(chars[DateTime.now().microsecondsSinceEpoch % chars.length]);
    }
    setState(() {
      _captchaText = random.toString();
    });
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_showCaptcha && _userCaptcha.toUpperCase() != _captchaText) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código de verificación incorrecto'),
          backgroundColor: Colors.red,
        ),
      );
      _generateCaptcha();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_lastAttempt != null) {
        final difference = DateTime.now().difference(_lastAttempt!);
        if (difference.inMinutes < 5 && _attempts >= 3) {
          throw Exception('Demasiados intentos. Por favor, espera 5 minutos.');
        }
      }

      final result = await _authRepository.resetPassword(_emailController.text.trim());

      result.fold(
        (failure) {
          String errorMessage = failure.maybeMap(
            userDataNotFound: (_) => 'No existe una cuenta con este correo electrónico',
            invalidEmail: (_) => 'El correo electrónico no es válido',
            tooManyRequests: (_) => 'Demasiados intentos. Por favor, intenta más tarde',
            orElse: () => 'Error al enviar el correo de recuperación',
          );
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        },
        (_) async {
          setState(() {
            _attempts++;
            _lastAttempt = DateTime.now();
            if (_attempts >= 2) {
              _showCaptcha = true;
            }
          });

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PasswordResetConfirmationScreen(
                  email: _emailController.text.trim(),
                ),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().contains('Demasiados intentos') 
              ? e.toString() 
              : 'Error al enviar el correo de recuperación'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo inmersivo (mismo que login)
          Positioned.fill(
            child: Image.asset(
              'assets/images/UI/FONDO Login.png',
              fit: BoxFit.cover,
            ),
          ),
          // Overlay oscuro/degradado
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Botón Atrás
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Logo / Título
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lock_reset_rounded, color: AppTheme.primaryGreen, size: 60),
                  ),
                  const SizedBox(height: 24),
                  
                  // Tarjeta Glassmorphism
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¿Olvidaste tu contraseña?',
                            style: GoogleFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ingresa tu correo y te enviaremos instrucciones.',
                            style: GoogleFonts.outfit(fontSize: 14, color: Colors.white60),
                          ),
                          const SizedBox(height: 32),
                          
                          // Campo Email
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Correo electrónico',
                              labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
                              prefixIcon: const Icon(Icons.email_outlined, color: Colors.white60, size: 20),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.05),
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
                                borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2),
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Requerido';
                              if (!EmailValidator.validate(val)) return 'Correo inválido';
                              return null;
                            },
                          ),
                          
                          if (_showCaptcha) ...[
                            const SizedBox(height: 24),
                            // Captcha visual
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _captchaText ?? '',
                                    style: GoogleFonts.outfit(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 6,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.refresh_rounded, color: Colors.white38),
                                    onPressed: _generateCaptcha,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Campo Captcha
                            TextFormField(
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Código de seguridad',
                                labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
                                prefixIcon: const Icon(Icons.security_rounded, color: Colors.white60, size: 20),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.05),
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
                                  borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2),
                                ),
                              ),
                              onChanged: (val) => setState(() => _userCaptcha = val),
                              validator: (val) => (val == null || val.isEmpty) ? 'Requerido' : null,
                            ),
                          ],
                          
                          const SizedBox(height: 40),
                          
                          // Botón Enviar
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _resetPassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : Text(
                                      'ENVIAR INSTRUCCIONES',
                                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
