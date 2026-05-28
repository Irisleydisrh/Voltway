import 'dart:async';
import 'package:flutter/material.dart';
import 'package:voltway/core/constants/app_constants.dart';

/// Servicio que maneja el estado y expiración de la sesión del usuario.
class SessionService extends ChangeNotifier {
  Timer? _sessionTimer;
  bool _isSessionExpired = false;

  /// Indica si la sesión ha expirado.
  bool get isSessionExpired => _isSessionExpired;

  /// Inicia o reinicia el temporizador de sesión.
  void resetSessionTimer() {
    _sessionTimer?.cancel();
    _isSessionExpired = false;
    
    _sessionTimer = Timer(
      const Duration(minutes: AppConstants.sessionTimeoutMinutes),
      () {
        _isSessionExpired = true;
        notifyListeners();
      },
    );
  }

  /// Cancela el temporizador de sesión.
  void cancelSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  @override
  void dispose() {
    cancelSessionTimer();
    super.dispose();
  }
} 
