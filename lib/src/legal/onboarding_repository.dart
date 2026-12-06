import 'package:shared_preferences/shared_preferences.dart';

abstract class OnboardingRepository {
  Future<bool> isComplete();
  Future<void> setComplete(bool value);
}

class PrefsOnboardingRepository implements OnboardingRepository {
  PrefsOnboardingRepository([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  static const _key = 'sofrigox.core.onboarding.complete';

  @override
  Future<bool> isComplete() async => await _prefs.getBool(_key) ?? false;

  @override
  Future<void> setComplete(bool value) => _prefs.setBool(_key, value);
}
