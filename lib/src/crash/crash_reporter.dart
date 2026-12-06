/// Host-facing crash API. No-op when crash consent is denied.
abstract class CrashReporter {
  bool get isEnabled;

  Future<void> recordError(
    Object exception,
    StackTrace? stack, {
    bool fatal = false,
  });

  Future<void> log(String message);
}

class NoOpCrashReporter implements CrashReporter {
  @override
  bool get isEnabled => false;

  @override
  Future<void> recordError(
    Object exception,
    StackTrace? stack, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> log(String message) async {}
}
