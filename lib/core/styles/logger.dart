import 'package:logger/logger.dart';

/// Global app logger instance.
///
/// Use the appropriate level so filtering is easy:
///
/// ```dart
/// import 'package:myfutureapp/core/styles/logger.dart';
///
/// appLogger.d('Debug: response = $data');   // verbose/debug info
/// appLogger.i('User logged in');             // key lifecycle events
/// appLogger.w('Token expiring soon');        // non-fatal warnings
/// appLogger.e('API call failed', error: e, stackTrace: st);  // errors
/// ```
final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 2, // number of stack-trace lines shown for debug
    errorMethodCount: 8, // more lines for errors
    lineLength: 100,
    colors: true,
    printEmojis: true,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
  ),
  level: Level.trace, // show all levels during development
);
