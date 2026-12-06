import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'consent_purpose.dart';
import 'consent_state.dart';

/// Persists [ConsentState] under the `sofrigox.core.` key prefix.
abstract class ConsentRepository {
  Future<ConsentState> load();
  Future<void> save(ConsentState state);
}

class PrefsConsentRepository implements ConsentRepository {
  PrefsConsentRepository([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _prefix = 'sofrigox.core.';
  static const _purposesKey = '${_prefix}consent.purposes';
  static const _canRequestAdsKey = '${_prefix}consent.canRequestAds';
  static const _answeredKey = '${_prefix}consent.privacyAnswered';
  static const _umpKey = '${_prefix}ads.umpFlowCompleted';

  @override
  Future<ConsentState> load() async {
    final raw = await _prefs.getString(_purposesKey);
    final purposes = <ConsentPurpose, ConsentStatus>{
      for (final p in ConsentPurpose.values) p: ConsentStatus.unknown,
    };
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in map.entries) {
          final purpose = ConsentPurpose.values.asNameMap()[e.key];
          final status = ConsentStatus.values.asNameMap()[e.value as String?];
          if (purpose != null && status != null) {
            purposes[purpose] = status;
          }
        }
      } catch (_) {
        // Corrupt JSON → treat as unanswered.
      }
    }
    return ConsentState(
      purposes: Map.unmodifiable(purposes),
      canRequestAds: await _prefs.getBool(_canRequestAdsKey) ?? false,
      privacyChoicesAnswered: await _prefs.getBool(_answeredKey) ?? false,
      umpFlowCompleted: await _prefs.getBool(_umpKey) ?? false,
    );
  }

  @override
  Future<void> save(ConsentState state) async {
    final encoded = {
      for (final e in state.purposes.entries) e.key.name: e.value.name,
    };
    await _prefs.setString(_purposesKey, jsonEncode(encoded));
    await _prefs.setBool(_canRequestAdsKey, state.canRequestAds);
    await _prefs.setBool(_answeredKey, state.privacyChoicesAnswered);
    await _prefs.setBool(_umpKey, state.umpFlowCompleted);
  }
}
