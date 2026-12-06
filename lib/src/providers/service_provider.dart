import '../consent/consent_purpose.dart';

/// A kit service that turns on/off based on [requires] consent purposes.
abstract class ServiceProvider {
  String get id;

  /// Purposes that must all be [ConsentStatus.granted] before [enable].
  Set<ConsentPurpose> get requires;

  /// Idempotent start. Safe to call when already enabled.
  Future<void> enable();

  /// Idempotent stop. Safe to call when already disabled.
  Future<void> disable();
}
