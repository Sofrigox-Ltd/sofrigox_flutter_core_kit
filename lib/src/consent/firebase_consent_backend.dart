import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';

import 'consent_backend.dart';

/// [ConsentBackend] that drives Firebase Analytics, Crashlytics, and Performance.
class FirebaseConsentBackend implements ConsentBackend {
  FirebaseConsentBackend();

  FlutterExceptionHandler? _previousFlutterOnError;
  ErrorCallback? _previousPlatformOnError;
  bool _handlersInstalled = false;

  /// Enables or disables Analytics and Crashlytics/Performance independently.
  ///
  /// Safe to call when Firebase is unavailable — errors are swallowed.
  @override
  Future<void> applyConsent({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  }) async {
    try {
      final analytics = FirebaseAnalytics.instance;
      await analytics.setAnalyticsCollectionEnabled(analyticsGranted);
      await analytics.setConsent(
        analyticsStorageConsentGranted: analyticsGranted,
        adStorageConsentGranted: false,
        adUserDataConsentGranted: false,
        adPersonalizationSignalsConsentGranted: false,
      );

      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(crashDiagnosticsGranted);

      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        await FirebasePerformance.instance
            .setPerformanceCollectionEnabled(crashDiagnosticsGranted);
      }
    } catch (e, stack) {
      debugPrint('Firebase consent apply skipped: $e');
      debugPrintStack(stackTrace: stack);
    }

    syncFatalErrorHandlers(crashDiagnosticsGranted);
  }

  /// Installs or removes Crashlytics fatal-error hooks to match consent.
  @override
  void syncFatalErrorHandlers(bool crashDiagnosticsGranted) {
    try {
      if (crashDiagnosticsGranted) {
        if (_handlersInstalled) return;
        _previousFlutterOnError = FlutterError.onError;
        _previousPlatformOnError = PlatformDispatcher.instance.onError;
        FlutterError.onError = (errorDetails) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        };
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
        _handlersInstalled = true;
      } else if (_handlersInstalled) {
        FlutterError.onError =
            _previousFlutterOnError ?? FlutterError.presentError;
        PlatformDispatcher.instance.onError = _previousPlatformOnError;
        _previousFlutterOnError = null;
        _previousPlatformOnError = null;
        _handlersInstalled = false;
      }
    } catch (e, stack) {
      debugPrint('Crashlytics handlers sync skipped: $e');
      debugPrintStack(stackTrace: stack);
    }
  }
}
