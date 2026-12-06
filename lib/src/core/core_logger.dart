import 'package:flutter/foundation.dart';

/// Thin debug logger; never throws.
abstract final class CoreLogger {
  static void d(String message, [Object? error, StackTrace? stack]) {
    if (!kDebugMode) return;
    debugPrint('[CoreKit] $message');
    if (error != null) debugPrint('[CoreKit] $error');
    if (stack != null) debugPrintStack(stackTrace: stack);
  }
}
