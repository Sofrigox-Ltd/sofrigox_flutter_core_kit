/// Host-facing analytics API. Calls are no-op when collection is disabled.
abstract class AnalyticsService {
  bool get isEnabled;

  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> setUserId(String? userId);
}

/// In-memory no-op used before consent and after revoke.
class NoOpAnalyticsService implements AnalyticsService {
  @override
  bool get isEnabled => false;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}

  @override
  Future<void> setUserId(String? userId) async {}
}
