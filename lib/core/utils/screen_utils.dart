import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Utilidad para validar requisitos de pantalla
class ScreenUtils {
  /// Tamaño mínimo de pantalla requerido (6 pulgadas)
  static const double MIN_SCREEN_SIZE_INCHES = 6.0;

  /// Densidad de píxeles promedio (puede variar según dispositivo)
  static const double AVERAGE_PPI = 160.0;

  /// Verifica si el dispositivo cumple con el tamaño mínimo de pantalla
  static bool hasMinimumScreenSize(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenDiagonal = _calculateScreenDiagonal(screenSize);
    final double screenSizeInches = screenDiagonal / AVERAGE_PPI;

    return screenSizeInches >= MIN_SCREEN_SIZE_INCHES;
  }

  /// Calcula la diagonal de la pantalla en píxeles
  static double _calculateScreenDiagonal(Size screenSize) {
    return math
        .sqrt(math.pow(screenSize.width, 2) + math.pow(screenSize.height, 2));
  }

  /// Muestra advertencia si la pantalla es muy pequeña
  static void showScreenSizeWarning(BuildContext context) {
    if (!hasMinimumScreenSize(context)) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Advertencia'),
          content: const Text(
            'Esta aplicación está optimizada para dispositivos con pantalla de 6 pulgadas o superior. '
            'Algunas funciones podrían no visualizarse correctamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    }
  }
}
