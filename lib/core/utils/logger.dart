import 'package:flutter/foundation.dart';

/// Simple logger utility for the app
class AppLogger {
  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[DEBUG] $message');
      if (error != null) {
        print('[DEBUG ERROR] $error');
      }
      if (stackTrace != null) {
        print('[DEBUG STACK] $stackTrace');
      }
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      print('[INFO] $message');
    }
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    print('[WARNING] $message');
    if (error != null) {
      print('[WARNING ERROR] $error');
    }
    if (stackTrace != null) {
      print('[WARNING STACK] $stackTrace');
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    print('[ERROR] $message');
    if (error != null) {
      print('[ERROR DETAILS] $error');
    }
    if (stackTrace != null) {
      print('[ERROR STACK] $stackTrace');
    }
  }
}
