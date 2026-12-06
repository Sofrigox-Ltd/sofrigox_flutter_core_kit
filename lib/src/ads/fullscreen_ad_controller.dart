import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'admob_ids.dart';
import 'ads_eligibility.dart';
import 'ads_service.dart';

/// Interstitial load/show with optional preload of the next ad.
class InterstitialController {
  InterstitialController({
    required this.ids,
    required this.adsService,
    AdsEligibility? eligibility,
  }) : _eligibility = eligibility ?? AdsEligibility.instance;

  final AdMobIds ids;
  final AdsService adsService;
  final AdsEligibility _eligibility;

  InterstitialAd? _ad;
  bool _loading = false;

  Future<AdResult> load() async {
    final unitId = ids.interstitialUnitId;
    if (unitId == null) return AdResult.failed;
    if (!AdMobIds.isSupportedPlatform) return AdResult.unsupportedPlatform;
    if (!_eligibility.eligible) return AdResult.consentRequired;
    if (_eligibility.premiumBlocks) return AdResult.blockedByPremium;
    if (_ad != null) return AdResult.loaded;
    if (_loading) return AdResult.notReady;

    _loading = true;
    await adsService.ensureInitialized();
    if (!adsService.isInitialized) {
      _loading = false;
      return AdResult.failed;
    }

    final completer = Completer<AdResult>();
    await InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
          completer.complete(AdResult.loaded);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed: $error');
          _loading = false;
          completer.complete(AdResult.failed);
        },
      ),
    );
    return completer.future;
  }

  Future<AdResult> show({bool preloadNext = true}) async {
    if (!_eligibility.eligible) return AdResult.consentRequired;
    final ad = _ad;
    if (ad == null) return AdResult.notReady;

    final completer = Completer<AdResult>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _ad = null;
        if (!completer.isCompleted) completer.complete(AdResult.shown);
        if (preloadNext) load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial show failed: $error');
        ad.dispose();
        _ad = null;
        if (!completer.isCompleted) completer.complete(AdResult.failed);
      },
    );
    await ad.show();
    return completer.future;
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}

/// Rewarded load/show with optional preload.
class RewardedController {
  RewardedController({
    required this.ids,
    required this.adsService,
    AdsEligibility? eligibility,
  }) : _eligibility = eligibility ?? AdsEligibility.instance;

  final AdMobIds ids;
  final AdsService adsService;
  final AdsEligibility _eligibility;

  RewardedAd? _ad;
  bool _loading = false;

  Future<AdResult> load() async {
    final unitId = ids.rewardedUnitId;
    if (unitId == null) return AdResult.failed;
    if (!AdMobIds.isSupportedPlatform) return AdResult.unsupportedPlatform;
    if (!_eligibility.eligible) return AdResult.consentRequired;
    if (_eligibility.premiumBlocks) return AdResult.blockedByPremium;
    if (_ad != null) return AdResult.loaded;
    if (_loading) return AdResult.notReady;

    _loading = true;
    await adsService.ensureInitialized();
    if (!adsService.isInitialized) {
      _loading = false;
      return AdResult.failed;
    }

    final completer = Completer<AdResult>();
    await RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
          completer.complete(AdResult.loaded);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed: $error');
          _loading = false;
          completer.complete(AdResult.failed);
        },
      ),
    );
    return completer.future;
  }

  Future<AdResult> show({
    required void Function(RewardItem reward) onUserEarnedReward,
    bool preloadNext = true,
  }) async {
    if (!_eligibility.eligible) return AdResult.consentRequired;
    final ad = _ad;
    if (ad == null) return AdResult.notReady;

    final completer = Completer<AdResult>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _ad = null;
        if (!completer.isCompleted) completer.complete(AdResult.shown);
        if (preloadNext) load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded show failed: $error');
        ad.dispose();
        _ad = null;
        if (!completer.isCompleted) completer.complete(AdResult.failed);
      },
    );
    await ad.show(onUserEarnedReward: (ad, reward) => onUserEarnedReward(reward));
    return completer.future;
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
