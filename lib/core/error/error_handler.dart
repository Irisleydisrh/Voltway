import 'package:flutter/material.dart';
import 'package:voltway/core/utils/logger.dart';
import 'package:voltway/domain/failures/reservation_failures.dart';

class ErrorHandler {
  static String getErrorMessage(Exception error) {
    if (error is ReservationFailure) {
      return error.when(
        unauthorized: () => 'Por favor, inicia sesión para continuar',
        stationNotAvailable: () =>
            'La estación no está disponible en este momento',
        minimumTimeNotMet: () => 'El tiempo mínimo de reserva es de 30 minutos',
        outsideOperatingHours: () =>
            'La estación no está operativa en este horario',
        timeSlotConflict: () => 'El horario seleccionado no está disponible',
        serverError: (message) => message,
      );
    } else {
      return 'Ha ocurrido un error. Por favor, intenta de nuevo';
    }
  }

  static void showErrorSnackBar(BuildContext context, Exception error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(getErrorMessage(error)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  static Future<void> logError(Object error, StackTrace stackTrace) async {
    // TODO: Implementar logging a un servicio de monitoreo
    AppLogger.error('Unhandled exception occurred', error, stackTrace);
  }
}
