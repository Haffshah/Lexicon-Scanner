import 'package:flutter/foundation.dart';

/// Severity level for log entries.
enum LogLevel { verbose, debug, info, warning, error }

/// Lightweight logger. In release mode, only warnings and errors are printed.
class AppLogger {
  AppLogger._();

  static const String _tag = 'ContactScanner';

  static void v(String message, {String? tag}) =>
      _log(LogLevel.verbose, message, tag: tag);

  static void d(String message, {String? tag}) =>
      _log(LogLevel.debug, message, tag: tag);

  static void i(String message, {String? tag}) =>
      _log(LogLevel.info, message, tag: tag);

  static void w(String message, {String? tag}) =>
      _log(LogLevel.warning, message, tag: tag);

  static void e(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag);
    if (error != null) _log(LogLevel.error, 'Error: $error', tag: tag);
    if (stackTrace != null && !kReleaseMode) {
      debugPrint('StackTrace:\n$stackTrace');
    }
  }

  static void _log(LogLevel level, String message, {String? tag}) {
    if (kReleaseMode && level.index < LogLevel.warning.index) return;

    final label = tag ?? _tag;
    final emoji = _emoji(level);
    final line  = '$emoji [$label] $message';

    if (kReleaseMode) {
      // ignore: avoid_print
      print(line);
    } else {
      debugPrint(line, wrapWidth: 800);
    }
  }

  static String _emoji(LogLevel level) {
    switch (level) {
      case LogLevel.verbose: return '🔍';
      case LogLevel.debug:   return '🐛';
      case LogLevel.info:    return 'ℹ️';
      case LogLevel.warning: return '⚠️';
      case LogLevel.error:   return '❌';
    }
  }
}
