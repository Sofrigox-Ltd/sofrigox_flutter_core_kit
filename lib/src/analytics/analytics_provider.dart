import '../consent/consent_backend.dart';
import '../consent/consent_purpose.dart';
import '../consent/consent_service.dart';
import '../providers/service_provider.dart';
import 'analytics_service.dart';
import 'firebase_analytics_service.dart';

/// Enables/disables analytics collection via [ConsentService].
class AnalyticsConsentProvider implements ServiceProvider {
  AnalyticsConsentProvider({
    required ConsentService consentService,
    required this.analytics,
    bool Function()? crashGranted,
  })  : _consent = consentService,
        _crashGranted = crashGranted ?? (() => false);

  final ConsentService _consent;
  final AnalyticsService analytics;
  final bool Function() _crashGranted;

  @override
  String get id => 'analytics';

  @override
  Set<ConsentPurpose> get requires => {ConsentPurpose.analytics};

  @override
  Future<void> enable() async {
    if (analytics is FirebaseAnalyticsService) {
      (analytics as FirebaseAnalyticsService).setEnabled(true);
    }
    await _consent.applyConsent(
      analyticsGranted: true,
      crashDiagnosticsGranted: _crashGranted(),
    );
  }

  @override
  Future<void> disable() async {
    if (analytics is FirebaseAnalyticsService) {
      (analytics as FirebaseAnalyticsService).setEnabled(false);
    }
    await _consent.applyConsent(
      analyticsGranted: false,
      crashDiagnosticsGranted: _crashGranted(),
    );
  }
}

/// Crash/diagnostics collection provider (pairs with [ConsentBackend]).
class CrashConsentProvider implements ServiceProvider {
  CrashConsentProvider({
    required ConsentService consentService,
    bool Function()? analyticsGranted,
  })  : _consent = consentService,
        _analyticsGranted = analyticsGranted ?? (() => false);

  final ConsentService _consent;
  final bool Function() _analyticsGranted;

  @override
  String get id => 'crash';

  @override
  Set<ConsentPurpose> get requires => {ConsentPurpose.crashReporting};

  @override
  Future<void> enable() => _consent.applyConsent(
        analyticsGranted: _analyticsGranted(),
        crashDiagnosticsGranted: true,
      );

  @override
  Future<void> disable() => _consent.applyConsent(
        analyticsGranted: _analyticsGranted(),
        crashDiagnosticsGranted: false,
      );
}
