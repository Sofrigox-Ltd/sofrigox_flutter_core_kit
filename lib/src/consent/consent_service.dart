import 'consent_backend.dart';
import 'firebase_consent_backend.dart';

/// Facade that applies user consent via a pluggable [ConsentBackend].
///
/// Defaults to [FirebaseConsentBackend]; pass another backend for non-Firebase
/// hosts.
class ConsentService {
  ConsentService({ConsentBackend? backend})
      : _backend = backend ?? FirebaseConsentBackend();

  final ConsentBackend _backend;

  /// Enables or disables analytics and crash/diagnostics collection.
  Future<void> applyConsent({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  }) {
    return _backend.applyConsent(
      analyticsGranted: analyticsGranted,
      crashDiagnosticsGranted: crashDiagnosticsGranted,
    );
  }

  /// Installs or removes fatal-error hooks after [applyConsent] when needed.
  void installCrashHandlersIfGranted(bool crashDiagnosticsGranted) {
    _backend.syncFatalErrorHandlers(crashDiagnosticsGranted);
  }
}

/// Default singleton using [FirebaseConsentBackend].
final consentService = ConsentService();
