import 'package:flutter/foundation.dart';

/// Host-supplied AdMob unit IDs. Kit never hardcodes production app IDs.
class AdMobIds {
  const AdMobIds({
    required this.androidAppId,
    required this.iosAppId,
    required this.androidBanner,
    required this.iosBanner,
    this.androidBannerTool,
    this.iosBannerTool,
    required this.androidAppOpen,
    required this.iosAppOpen,
    this.androidInterstitial,
    this.iosInterstitial,
    this.androidRewarded,
    this.iosRewarded,
    this.useTestIdsInDebug = true,
  });

  final String androidAppId;
  final String iosAppId;
  final String androidBanner;
  final String iosBanner;
  final String? androidBannerTool;
  final String? iosBannerTool;
  final String androidAppOpen;
  final String iosAppOpen;
  final String? androidInterstitial;
  final String? iosInterstitial;
  final String? androidRewarded;
  final String? iosRewarded;
  final bool useTestIdsInDebug;

  static const googleBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const googleBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const googleAppOpenAndroid = 'ca-app-pub-3940256099942544/9257395921';
  static const googleAppOpenIos = 'ca-app-pub-3940256099942544/5575463023';
  static const googleInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const googleInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';
  static const googleRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const googleRewardedIos = 'ca-app-pub-3940256099942544/1712485313';

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool get _useTest => useTestIdsInDebug && kDebugMode;

  String get bannerUnitId {
    if (_useTest) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? googleBannerIos
          : googleBannerAndroid;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? iosBanner
        : androidBanner;
  }

  String bannerUnitIdFor({bool toolPage = false}) {
    if (_useTest || !toolPage) return bannerUnitId;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosBannerTool ?? iosBanner;
    }
    return androidBannerTool ?? androidBanner;
  }

  String get appOpenUnitId {
    if (_useTest) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? googleAppOpenIos
          : googleAppOpenAndroid;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? iosAppOpen
        : androidAppOpen;
  }

  String? get interstitialUnitId {
    if (_useTest) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? googleInterstitialIos
          : googleInterstitialAndroid;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? iosInterstitial
        : androidInterstitial;
  }

  String? get rewardedUnitId {
    if (_useTest) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? googleRewardedIos
          : googleRewardedAndroid;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? iosRewarded
        : androidRewarded;
  }
}

enum AdResult {
  shown,
  loaded,
  notReady,
  consentRequired,
  blockedByPremium,
  unsupportedPlatform,
  failed,
}
