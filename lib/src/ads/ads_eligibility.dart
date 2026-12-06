import 'package:flutter/foundation.dart';

import 'admob_ids.dart';

/// Process-lifetime gate for whether ads may load/show.
class AdsEligibility extends ChangeNotifier {
  AdsEligibility._();
  static final AdsEligibility instance = AdsEligibility._();

  bool _umpAllows = false;
  bool _premiumBlocks = false;

  bool get umpAllows => _umpAllows;
  bool get premiumBlocks => _premiumBlocks;

  bool get eligible =>
      AdMobIds.isSupportedPlatform && _umpAllows && !_premiumBlocks;

  void setUmpAllows(bool value) {
    if (_umpAllows == value) return;
    _umpAllows = value;
    notifyListeners();
  }

  void setPremiumBlocks(bool value) {
    if (_premiumBlocks == value) return;
    _premiumBlocks = value;
    notifyListeners();
  }

  @override
  // ignore: must_call_super
  void dispose() {
    // Keep singleton alive across ProviderScope teardowns.
  }
}
