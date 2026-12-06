import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../consent/consent_purpose.dart';
import '../providers/service_provider.dart';
import 'admob_ids.dart';
import 'ads_eligibility.dart';

/// Initializes Mobile Ads only when consent + eligibility allow it.
class AdsService implements ServiceProvider {
  AdsService({
    AdsEligibility? eligibility,
    bool Function()? isSupported,
  })  : _eligibility = eligibility ?? AdsEligibility.instance,
        _isSupported = isSupported ?? (() => AdMobIds.isSupportedPlatform);

  final AdsEligibility _eligibility;
  final bool Function() _isSupported;
  bool _initialized = false;

  bool get isInitialized => _initialized;
  bool get canRequestAds => _eligibility.eligible;

  @override
  String get id => 'ads';

  @override
  Set<ConsentPurpose> get requires => {ConsentPurpose.adsBasic};

  @override
  Future<void> enable() async {
    _eligibility.setUmpAllows(true);
    await ensureInitialized();
  }

  @override
  Future<void> disable() async {
    _eligibility.setUmpAllows(false);
  }

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    if (!_isSupported()) return;
    if (!_eligibility.eligible && !_eligibility.umpAllows) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (e, st) {
      debugPrint('AdsService init failed: $e');
      debugPrintStack(stackTrace: st);
    }
  }

  void setPremiumBlocks(bool blocks) => _eligibility.setPremiumBlocks(blocks);
}
