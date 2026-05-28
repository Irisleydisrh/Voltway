import 'package:stack_trace/stack_trace.dart';

enum LogLevel { debug, info, warning, error }

class Logger {
  final String name;

  Logger(this.name);

  void debug(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.debug, message, error, stackTrace);
  }

  void info(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.info, message, error, stackTrace);
  }

  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.warning, message, error, stackTrace);
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, error, stackTrace);
  }

  void _log(
      LogLevel level, String message, Object? error, StackTrace? stackTrace) {
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.name.toUpperCase().padRight(7);
    final errorStr = error != null ? '\n  Error: $error' : '';
    final stackStr = stackTrace != null
        ? '\n  Stack: ${Trace.from(stackTrace).frames.take(5).join('\n    ')}'
        : '';

    // Use print for now - can be replaced with proper logging
    // ignore: avoid_print
    print('[$timestamp] $levelStr [$name] $message$errorStr$stackStr');
  }
}
