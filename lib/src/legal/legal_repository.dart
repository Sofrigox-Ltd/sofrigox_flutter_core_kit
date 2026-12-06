import 'package:shared_preferences/shared_preferences.dart';

/// Stores accepted document versions under `sofrigox.core.legal.*`.
abstract class LegalRepository {
  Future<String?> acceptedVersion(String docId);
  Future<void> accept(String docId, String version);
  Future<bool> needsConsent(String docId, String currentVersion);
}

class PrefsLegalRepository implements LegalRepository {
  PrefsLegalRepository([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  static const _p = 'sofrigox.core.legal.';

  @override
  Future<String?> acceptedVersion(String id) =>
      _prefs.getString('$_p$id.version');

  @override
  Future<void> accept(String id, String version) async {
    await _prefs.setString('$_p$id.version', version);
    await _prefs.setString(
      '$_p$id.acceptedAt',
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  @override
  Future<bool> needsConsent(String id, String current) async =>
      await acceptedVersion(id) != current;
}
