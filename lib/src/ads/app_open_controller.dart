import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'admob_ids.dart';
import 'ads_eligibility.dart';
import 'ads_service.dart';

/// Loads and shows one App Open ad per process (cold start).
class AppOpenController {
  AppOpenController({
    required this.ids,
    required this.adsService,
    AdsEligibility? eligibility,
  }) : _eligibility = eligibility ?? AdsEligibility.instance;

  final AdMobIds ids;
  final AdsService adsService;
  final AdsEligibility _eligibility;

  static const _maxCacheDuration = Duration(hours: 4);
  static const defaultColdStartLoadTimeout = Duration(seconds: 8);

  AppOpenAd? _appOpenAd;
  DateTime? _loadTime;
  bool _isShowing = false;
  bool _shownThisProcess = false;
  Completer<bool>? _loadCompleter;

  bool get isAdAvailable {
    final ad = _appOpenAd;
    final loadedAt = _loadTime;
    if (ad == null || loadedAt == null) return false;
    return DateTime.now().difference(loadedAt) < _maxCacheDuration;
  }

  Future<AdResult> loadAndShowForColdStart({
    Duration loadTimeout = defaultColdStartLoadTimeout,
  }) async {
    if (!AdMobIds.isSupportedPlatform) return AdResult.unsupportedPlatform;
    if (!_eligibility.eligible) return AdResult.consentRequired;
    if (_eligibility.premiumBlocks) return AdResult.blockedByPremium;
    if (_isShowing || _shownThisProcess) return AdResult.notReady;

    final loaded = await _loadAdAndWait(timeout: loadTimeout);
    if (!loaded || !isAdAvailable) return AdResult.failed;
    final shown = await _showCachedAdAndWait();
    return shown ? AdResult.shown : AdResult.failed;
  }

  Future<bool> _loadAdAndWait({required Duration timeout}) async {
    if (isAdAvailable) return true;
    if (_loadCompleter != null) {
      try {
        return await _loadCompleter!.future.timeout(
          timeout,
          onTimeout: () => isAdAvailable,
        );
      } catch (_) {
        return isAdAvailable;
      }
    }

    await adsService.ensureInitialized();
    if (!adsService.isInitialized) return false;

    final completer = Completer<bool>();
    _loadCompleter = completer;
    try {
      await AppOpenAd.load(
        adUnitId: ids.appOpenUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _appOpenAd = ad;
            _loadTime = DateTime.now();
            _completeLoad(true);
          },
          onAdFailedToLoad: (error) {
            debugPrint('AppOpenAd failed: $error');
            _appOpenAd = null;
            _loadTime = null;
            _completeLoad(false);
          },
        ),
      );
    } catch (e, st) {
      debugPrint('AppOpenAd load threw: $e');
      debugPrintStack(stackTrace: st);
      _completeLoad(false);
      return false;
    }

    try {
      return await completer.future.timeout(
        timeout,
        onTimeout: () => isAdAvailable,
      );
    } catch (_) {
      return isAdAvailable;
    }
  }

  void _completeLoad(bool success) {
    final c = _loadCompleter;
    _loadCompleter = null;
    if (c != null && !c.isCompleted) c.complete(success);
  }

  Future<bool> _showCachedAdAndWait() async {
    if (!isAdAvailable || _isShowing) return false;
    final ad = _appOpenAd!;
    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) {
        _isShowing = true;
        _shownThisProcess = true;
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowing = false;
        ad.dispose();
        _appOpenAd = null;
        _loadTime = null;
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AppOpenAd show failed: $error');
        _isShowing = false;
        ad.dispose();
        _appOpenAd = null;
        _loadTime = null;
        if (!completer.isCompleted) completer.complete();
      },
    );
    await ad.show();
    await completer.future;
    return _shownThisProcess;
  }

  void dispose() {
    _appOpenAd?.dispose();
    _appOpenAd = null;
  }
}
