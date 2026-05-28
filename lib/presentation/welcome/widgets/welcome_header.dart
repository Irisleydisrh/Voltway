import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        // Logo
        Image.asset(
          'assets/phase-icon.png',
          height: 120,
        ),
        const SizedBox(height: 40),
        // Título
        Text(
          'Bienvenido a Phase',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        // Subtítulo
        Text(
          'Tu compañero en la electromovilidad',
          style: GoogleFonts.poppins(
            fontSize: 18,
            color: Colors.white.withValues(alpha: 0.8),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}
