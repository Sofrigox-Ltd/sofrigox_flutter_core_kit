import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'admob_ids.dart';
import 'ads_eligibility.dart';
import 'ads_service.dart';

/// Adaptive banner. Renders empty space when ads are unavailable.
class CoreKitBannerAd extends StatefulWidget {
  const CoreKitBannerAd({
    super.key,
    required this.ids,
    required this.adsService,
    this.toolPage = false,
    this.eligibility,
  });

  final AdMobIds ids;
  final AdsService adsService;
  final bool toolPage;
  final AdsEligibility? eligibility;

  @override
  State<CoreKitBannerAd> createState() => _CoreKitBannerAdState();
}

class _CoreKitBannerAdState extends State<CoreKitBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;
  bool _loadStarted = false;
  late final AdsEligibility _eligibility;

  @override
  void initState() {
    super.initState();
    _eligibility = widget.eligibility ?? AdsEligibility.instance;
    _eligibility.addListener(_onEligibility);
  }

  void _onEligibility() {
    if (!_eligibility.eligible) {
      _disposeBanner();
      if (mounted) setState(() {});
    } else {
      _loadIfNeeded();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIfNeeded();
  }

  void _disposeBanner() {
    _banner?.dispose();
    _banner = null;
    _loaded = false;
    _loadStarted = false;
  }

  Future<void> _loadIfNeeded() async {
    if (!AdMobIds.isSupportedPlatform) return;
    if (!_eligibility.eligible) return;
    if (_banner != null || _loadStarted) return;
    _loadStarted = true;

    await widget.adsService.ensureInitialized();
    if (!mounted || !widget.adsService.isInitialized) {
      _loadStarted = false;
      return;
    }
    if (!_eligibility.eligible) {
      _loadStarted = false;
      return;
    }

    final width = MediaQuery.sizeOf(context).width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) {
      _loadStarted = false;
      return;
    }

    final banner = BannerAd(
      size: size,
      adUnitId: widget.ids.bannerUnitIdFor(toolPage: widget.toolPage),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          if (!_eligibility.eligible) {
            ad.dispose();
            setState(_disposeBanner);
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('CoreKitBannerAd failed: $error');
          ad.dispose();
          if (mounted) {
            setState(() {
              _banner = null;
              _loaded = false;
              _loadStarted = false;
            });
          }
        },
      ),
      request: const AdRequest(),
    );
    _banner = banner;
    await banner.load();
  }

  @override
  void dispose() {
    _eligibility.removeListener(_onEligibility);
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}
