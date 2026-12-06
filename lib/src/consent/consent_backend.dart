/// Vendor-agnostic backend that applies analytics / crash-diagnostics consent.
///
/// Host apps can supply a custom implementation (e.g. no-op, or another SDK)
/// via [ConsentService].
abstract class ConsentBackend {
  /// Enables or disables analytics and crash/diagnostics collection.
  Future<void> applyConsent({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  });

  /// Installs or removes fatal-error hooks to match crash-diagnostics consent.
  void syncFatalErrorHandlers(bool crashDiagnosticsGranted);
}
